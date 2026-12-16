(() => {
    const searchForm = document.getElementById('room-search');
    const canBook = searchForm.dataset.canBook === 'true';
    const dateInput = document.getElementById('booking-date');
    const message = document.getElementById('search-message');
    const allRooms = document.getElementById('all-rooms');
    const results = document.getElementById('available-rooms');
    const panel = document.getElementById('booking-panel');
    const bookForm = document.getElementById('book-room-form');
    const slotGrid = document.getElementById('booking-slots');
    const bookMessage = document.getElementById('booking-message');
    let selectedSlot = null;
    let renderedSlots = [];
    let requestVersion = 0;

    const localDate = value =>
        `${value.getFullYear()}-${String(value.getMonth() + 1).padStart(2, '0')}-${String(value.getDate()).padStart(2, '0')}`;
    const systemToday = () => localDate(new Date());
    dateInput.value = systemToday();
    dateInput.min = systemToday();

    const localTime = iso => {
        const value = new Date(iso);
        return `${String(value.getHours()).padStart(2, '0')}:${String(value.getMinutes()).padStart(2, '0')}`;
    };
    const slotLabel = slot => `${localTime(slot.startAt)} – ${localTime(slot.endAt)}`;
    const showError = value => { bookMessage.textContent = value; bookMessage.hidden = false; };
    const clearSelection = () => {
        panel.hidden = true;
        selectedSlot = null;
        renderedSlots = [];
        slotGrid.replaceChildren();
        bookMessage.hidden = true;
        document.getElementById('booking-start').value = '';
        document.getElementById('booking-end').value = '';
    };

    searchForm.addEventListener('input', () => {
        requestVersion++;
        clearSelection();
        results.replaceChildren();
        results.hidden = true;
        allRooms.hidden = false;
        document.getElementById('room-list-title').textContent = 'Tất cả phòng';
        message.textContent = '';
    });

    function addText(parent, tag, value, className) {
        const element = document.createElement(tag);
        element.textContent = value;
        if (className) element.className = className;
        parent.appendChild(element);
        return element;
    }

    async function fetchAvailable(withFilters) {
        const today = systemToday();
        dateInput.min = today;
        if (!dateInput.value || dateInput.value < today)
            throw new Error('Vui lòng chọn ngày đặt chưa qua.');
        const params = new URLSearchParams({ date: dateInput.value });
        if (withFilters) {
            const building = document.getElementById('building').value;
            const floor = document.getElementById('floor').value;
            const capacity = document.getElementById('capacity').value;
            if (building) params.set('building', building);
            if (floor !== '') params.set('floor', floor);
            if (capacity !== '') params.set('capacity', capacity);
        }
        const response = await fetch(`${searchForm.dataset.apiUrl}?${params}`, {
            headers: { Accept: 'application/json' }
        });
        if (!response.headers.get('content-type')?.includes('application/json'))
            throw new Error('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
        const data = await response.json();
        if (!response.ok) throw new Error(data.message || 'Không thể tìm phòng trống.');
        return data;
    }

    function openPanel(available) {
        clearSelection();
        document.getElementById('booking-room-id').value = available.room.id;
        document.getElementById('selected-room').textContent = available.room.code;
        document.getElementById('selected-date').textContent = dateInput.value.split('-').reverse().join('/');
        available.slots.forEach((slot, index) => {
            const button = document.createElement('button');
            button.type = 'button';
            button.className = 'booking-slot';
            button.disabled = !slot.isAvailable;
            button.setAttribute('aria-pressed', 'false');
            addText(button, 'strong', `Slot ${index + 1} · ${slotLabel(slot)}`);
            const ongoing = new Date(slot.startAt) <= new Date() && new Date(slot.endAt) > new Date();
            const availabilityText = addText(button, 'small', slot.isAvailable ?
                (ongoing ? 'Đang diễn ra · còn ít nhất 15 phút' : 'Còn trống') :
                slot.unavailableReason === 'PAST' ? 'Đã qua giờ' :
                    slot.unavailableReason === 'TOO_LATE' ? 'Còn dưới 15 phút' : 'Đã có lịch');
            button.addEventListener('click', () => {
                slotGrid.querySelectorAll('.booking-slot').forEach(item => {
                    item.classList.remove('selected');
                    item.setAttribute('aria-pressed', 'false');
                });
                selectedSlot = slot;
                button.classList.add('selected');
                button.setAttribute('aria-pressed', 'true');
                bookMessage.hidden = true;
            });
            slotGrid.appendChild(button);
            renderedSlots.push({ slot, button, availabilityText });
        });
        panel.hidden = false;
        if (!available.slots.some(slot => slot.isAvailable))
            showError('Phòng này không còn slot khả dụng trong ngày đã chọn.');
        panel.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    setInterval(() => {
        const now = Date.now();
        for (const { slot, button, availabilityText } of renderedSlots) {
            if (!slot.isAvailable || button.disabled) continue;
            const end = new Date(slot.endAt).getTime();
            if (end - now < 15 * 60 * 1000) {
                button.disabled = true;
                availabilityText.textContent = end <= now ? 'Đã qua giờ' : 'Còn dưới 15 phút';
                button.classList.remove('selected');
                button.setAttribute('aria-pressed', 'false');
                if (selectedSlot === slot) {
                    selectedSlot = null;
                    showError('Slot này còn dưới 15 phút. Vui lòng chọn slot khác.');
                }
            }
        }
    }, 1000);

    async function chooseRoom(roomId, roomCode) {
        const version = ++requestVersion;
        clearSelection();
        message.textContent = `Đang kiểm tra các slot của phòng ${roomCode}…`;
        try {
            const available = (await fetchAvailable(false))
                .find(item => item.room.id === Number(roomId));
            if (version !== requestVersion) return;
            if (!available) {
                message.textContent = 'Phòng này hiện không khả dụng.';
                return;
            }
            message.textContent = '';
            openPanel(available);
        } catch (error) {
            if (version !== requestVersion) return;
            message.textContent = error.message || 'Không thể kiểm tra phòng.';
        }
    }

    document.querySelectorAll('#all-rooms [data-room-id]').forEach(button => {
        button.addEventListener('click', () => chooseRoom(button.dataset.roomId, button.dataset.roomCode));
    });

    searchForm.addEventListener('submit', async event => {
        event.preventDefault();
        const version = ++requestVersion;
        clearSelection();
        results.replaceChildren();
        results.hidden = true;
        allRooms.hidden = false;
        document.getElementById('room-list-title').textContent = 'Tất cả phòng';
        message.textContent = 'Đang tìm phòng trống…';
        try {
            const data = (await fetchAvailable(true))
                .filter(item => item.slots.some(slot => slot.isAvailable));
            if (version !== requestVersion) return;
            for (const available of data) {
                const room = available.room;
                const card = document.createElement('article');
                card.className = 'room-card';
                const top = addText(card, 'div', '', 'room-card-top');
                addText(top, 'strong', room.code);
                addText(top, 'span', 'Còn trống', 'room-status available');
                addText(card, 'p', `${room.building} · Tầng ${room.floor} · ${room.capacity} người`);
                addText(card, 'small', `Thiết bị: ${room.assets.length ? room.assets.join(', ') : 'Chưa có'}`);
                addText(card, 'p', `${available.slots.filter(slot => slot.isAvailable).length}/5 slot còn trống`, 'available-times');
                const button = addText(card, 'button', 'Đặt phòng này →', 'primary-button room-book-button');
                button.type = 'button';
                button.disabled = !canBook;
                button.addEventListener('click', () => chooseRoom(room.id, room.code));
                results.appendChild(card);
            }
            allRooms.hidden = true;
            results.hidden = false;
            document.getElementById('room-list-title').textContent = 'Phòng trống phù hợp';
            message.textContent = data.length ? `Tìm thấy ${data.length} phòng có slot còn trống.` :
                'Không tìm thấy phòng có slot còn trống trong ngày này.';
        } catch (error) {
            if (version !== requestVersion) return;
            message.textContent = error.message || 'Không thể tìm phòng trống.';
        }
    });

    bookForm.addEventListener('submit', event => {
        if (!selectedSlot || !selectedSlot.isAvailable) {
            event.preventDefault();
            showError('Vui lòng chọn một slot còn trống.');
            return;
        }
        const start = new Date(selectedSlot.startAt);
        const end = new Date(selectedSlot.endAt);
        if (!Number.isFinite(start.getTime()) || !Number.isFinite(end.getTime()) ||
            end.getTime() - Date.now() < 15 * 60 * 1000) {
            event.preventDefault();
            showError('Slot này còn dưới 15 phút. Vui lòng chọn slot khác.');
            return;
        }
        document.getElementById('booking-start').value = start.toISOString();
        document.getElementById('booking-end').value = end.toISOString();
    });
})();
