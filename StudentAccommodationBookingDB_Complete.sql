-- Student Accommodation Booking System - complete fresh database setup
-- Run this entire file on a SQL Server instance where StudentAccommodationBookingDB does not exist.
-- Includes the original schema/sample data and sql/002 through sql/009.
-- Historical reputation events and weekly score snapshots are omitted from the sample data.
-- Every seeded student starts with 10 points and no deduction history.
USE [master];
GO
CREATE DATABASE [StudentAccommodationBookingDB];
GO
USE [StudentAccommodationBookingDB]
GO
/****** Object:  Table [dbo].[ACCOUNT]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ACCOUNT](
	[account_id] [int] IDENTITY(1,1) NOT NULL,
	[last_updated_by_admin_id] [int] NULL,
	[full_name] [nvarchar](150) NOT NULL,
	[email] [varchar](255) NOT NULL,
	[password_hash] [varchar](255) NOT NULL,
	[account_status] [varchar](20) NOT NULL,
	[created_at] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_ACCOUNT] PRIMARY KEY CLUSTERED 
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ACCOUNT_PROFILE_ITEM]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ACCOUNT_PROFILE_ITEM](
	[item_id] [int] IDENTITY(1,1) NOT NULL,
	[account_id] [int] NOT NULL,
	[label] [nvarchar](80) NOT NULL,
	[field_value] [nvarchar](500) NOT NULL,
 CONSTRAINT [PK_ACCOUNT_PROFILE_ITEM] PRIMARY KEY CLUSTERED 
(
	[item_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ADMIN]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ADMIN](
	[account_id] [int] NOT NULL,
	[admin_scope] [nvarchar](100) NULL,
 CONSTRAINT [PK_ADMIN] PRIMARY KEY CLUSTERED 
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ASSET_INCIDENT]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ASSET_INCIDENT](
	[incident_id] [bigint] IDENTITY(1,1) NOT NULL,
	[inspection_item_id] [bigint] NOT NULL,
	[incident_type] [varchar](30) NOT NULL,
	[reported_at] [datetime2](0) NOT NULL,
	[review_status] [varchar](20) NOT NULL,
	[verified_missing] [bit] NOT NULL,
	[reviewed_by_admin_id] [int] NULL,
	[reviewed_at] [datetime2](0) NULL,
	[incident_notes] [nvarchar](300) NULL,
 CONSTRAINT [PK_ASSET_INCIDENT] PRIMARY KEY CLUSTERED 
(
	[incident_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ATTENDANCE]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ATTENDANCE](
	[attendance_id] [bigint] IDENTITY(1,1) NOT NULL,
	[booking_id] [bigint] NOT NULL,
	[guard_id] [int] NOT NULL,
	[outcome] [varchar](20) NOT NULL,
	[actual_checkin_at] [datetime2](0) NULL,
	[recorded_at] [datetime2](0) NOT NULL,
	[late_minutes] [int] NULL,
 CONSTRAINT [PK_ATTENDANCE] PRIMARY KEY CLUSTERED 
(
	[attendance_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AUDIT_LOG]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AUDIT_LOG](
	[audit_id] [bigint] IDENTITY(1,1) NOT NULL,
	[performed_by_account_id] [int] NOT NULL,
	[action_type] [varchar](50) NOT NULL,
	[target_entity] [varchar](50) NOT NULL,
	[target_key] [varchar](100) NOT NULL,
	[occurred_at] [datetime2](0) NOT NULL,
	[before_summary] [nvarchar](max) NULL,
	[after_summary] [nvarchar](max) NULL,
 CONSTRAINT [PK_AUDIT_LOG] PRIMARY KEY CLUSTERED 
(
	[audit_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BOOKING]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BOOKING](
	[booking_id] [bigint] IDENTITY(1,1) NOT NULL,
	[student_id] [int] NOT NULL,
	[room_id] [int] NOT NULL,
	[start_at] [datetime2](0) NOT NULL,
	[end_at] [datetime2](0) NOT NULL,
	[booking_status] [varchar](20) NOT NULL,
	[purpose] [nvarchar](300) NULL,
	[created_at] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_BOOKING] PRIMARY KEY CLUSTERED 
(
	[booking_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CANCELLATION]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CANCELLATION](
	[cancellation_id] [bigint] IDENTITY(1,1) NOT NULL,
	[booking_id] [bigint] NOT NULL,
	[student_id] [int] NOT NULL,
	[cancelled_at] [datetime2](0) NOT NULL,
	[reason] [nvarchar](300) NULL,
	[decision] [varchar](20) NOT NULL,
	[recorded_at] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_CANCELLATION] PRIMARY KEY CLUSTERED 
(
	[cancellation_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CHECKOUT]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHECKOUT](
	[checkout_id] [bigint] IDENTITY(1,1) NOT NULL,
	[booking_id] [bigint] NOT NULL,
	[guard_id] [int] NOT NULL,
	[actual_checkout_at] [datetime2](0) NULL,
	[recorded_at] [datetime2](0) NOT NULL,
	[late_minutes] [int] NULL,
	[handover_notes] [nvarchar](300) NULL,
 CONSTRAINT [PK_CHECKOUT] PRIMARY KEY CLUSTERED 
(
	[checkout_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[FACILITIES_STAFF]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FACILITIES_STAFF](
	[account_id] [int] NOT NULL,
	[employee_code] [varchar](30) NOT NULL,
	[department] [nvarchar](100) NULL,
	[assigned_area] [nvarchar](100) NULL,
 CONSTRAINT [PK_FACILITIES_STAFF] PRIMARY KEY CLUSTERED 
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[INSPECTION]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[INSPECTION](
	[inspection_id] [bigint] IDENTITY(1,1) NOT NULL,
	[booking_id] [bigint] NOT NULL,
	[guard_id] [int] NOT NULL,
	[phase] [varchar](10) NOT NULL,
	[inspected_at] [datetime2](0) NOT NULL,
	[overall_condition] [varchar](20) NOT NULL,
	[inspection_notes] [nvarchar](300) NULL,
 CONSTRAINT [PK_INSPECTION] PRIMARY KEY CLUSTERED 
(
	[inspection_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[INSPECTION_ITEM]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[INSPECTION_ITEM](
	[inspection_item_id] [bigint] IDENTITY(1,1) NOT NULL,
	[inspection_id] [bigint] NOT NULL,
	[asset_id] [bigint] NOT NULL,
	[observed_state] [varchar](20) NOT NULL,
	[observation_notes] [nvarchar](300) NULL,
	[confirmed_at] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_INSPECTION_ITEM] PRIMARY KEY CLUSTERED 
(
	[inspection_item_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[POLICY]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[POLICY](
	[policy_id] [int] IDENTITY(1,1) NOT NULL,
	[configured_by_admin_id] [int] NOT NULL,
	[effective_from] [datetime2](0) NOT NULL,
	[effective_to] [datetime2](0) NULL,
	[weekly_initial_score] [int] NOT NULL,
	[booking_block_below] [int] NOT NULL,
	[checkin_15m_delta] [int] NOT NULL,
	[checkin_over30m_delta] [int] NOT NULL,
	[no_show_cutoff_min] [int] NULL,
	[no_show_delta] [int] NOT NULL,
	[checkout_interval_min] [int] NOT NULL,
	[checkout_delta] [int] NOT NULL,
	[checkout_cap_delta] [int] NOT NULL,
	[missing_item_delta] [int] NOT NULL,
 CONSTRAINT [PK_POLICY] PRIMARY KEY CLUSTERED 
(
	[policy_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[REPUTATION_EVENT]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[REPUTATION_EVENT](
	[event_id] [bigint] IDENTITY(1,1) NOT NULL,
	[weekly_reputation_id] [bigint] NOT NULL,
	[attendance_id] [bigint] NULL,
	[checkout_id] [bigint] NULL,
	[incident_id] [bigint] NULL,
	[policy_id] [int] NOT NULL,
	[recorded_by_account_id] [int] NULL,
	[event_type] [varchar](40) NOT NULL,
	[score_delta] [int] NOT NULL,
	[occurred_at] [datetime2](0) NOT NULL,
	[reason_code] [varchar](50) NOT NULL,
	[event_notes] [nvarchar](300) NULL,
 CONSTRAINT [PK_REPUTATION_EVENT] PRIMARY KEY CLUSTERED 
(
	[event_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ROOM]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ROOM](
	[room_id] [int] IDENTITY(1,1) NOT NULL,
	[last_configured_by_admin_id] [int] NULL,
	[room_code] [varchar](30) NOT NULL,
	[building] [nvarchar](100) NOT NULL,
	[floor] [smallint] NOT NULL,
	[capacity] [smallint] NOT NULL,
	[room_status] [varchar](20) NOT NULL,
 CONSTRAINT [PK_ROOM] PRIMARY KEY CLUSTERED 
(
	[room_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ROOM_ASSET]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ROOM_ASSET](
	[asset_id] [bigint] IDENTITY(1,1) NOT NULL,
	[room_id] [int] NOT NULL,
	[created_by_staff_id] [int] NOT NULL,
	[updated_by_staff_id] [int] NULL,
	[last_configured_by_admin_id] [int] NULL,
	[asset_tag] [varchar](50) NOT NULL,
	[asset_name] [nvarchar](150) NOT NULL,
	[registered_condition] [varchar](20) NOT NULL,
	[asset_status] [varchar](20) NOT NULL,
 CONSTRAINT [PK_ROOM_ASSET] PRIMARY KEY CLUSTERED 
(
	[asset_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SECURITY_GUARD]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SECURITY_GUARD](
	[account_id] [int] NOT NULL,
	[employee_code] [varchar](30) NOT NULL,
	[shift_label] [nvarchar](50) NULL,
 CONSTRAINT [PK_SECURITY_GUARD] PRIMARY KEY CLUSTERED 
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[STUDENT]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[STUDENT](
	[account_id] [int] NOT NULL,
	[student_code] [varchar](30) NOT NULL,
	[cohort] [varchar](20) NULL,
	[enrollment_status] [varchar](20) NOT NULL,
 CONSTRAINT [PK_STUDENT] PRIMARY KEY CLUSTERED 
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[WEEKLY_REPUTATION]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WEEKLY_REPUTATION](
	[weekly_reputation_id] [bigint] IDENTITY(1,1) NOT NULL,
	[student_id] [int] NOT NULL,
	[week_start] [date] NOT NULL,
	[opening_score] [int] NOT NULL,
	[current_score] [int] NOT NULL,
	[booking_blocked] [bit] NOT NULL,
	[updated_at] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_WEEKLY_REPUTATION] PRIMARY KEY CLUSTERED 
(
	[weekly_reputation_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[ACCOUNT] ON 

INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (1, 6, N'Nguyễn Minh An', N'an.student@example.test', N'AQAAAAIAAYagAAAAEACfFTgHCGcY22LwMe5QbuP/qflhhVlvfduWXKCV/v6lFXYs1P5RKMTrKajzhyJF/A==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (2, 6, N'Tráº§n Thu BĂ¬nh', N'binh.student@example.test', N'AQAAAAIAAYagAAAAEMNHZVvET5Add4WcIx5FoeZgKNsnAndLzkAxM/tJRU1LSdSoCbVJfEDcE62g3gm9rA==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (3, 6, N'LĂª Quá»‘c CÆ°á»ng', N'cuong.student@example.test', N'AQAAAAIAAYagAAAAEFnoMBjZoklVti3/fkvNjUvFeM52T1pyZNE5wkatjatyJQApydcUz/3hatioum3EKQ==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (4, 6, N'Pháº¡m Háº£i DÆ°Æ¡ng', N'duong.student@example.test', N'AQAAAAIAAYagAAAAEL5dNjtXFjwqFPV07VHVuIOTe+BzNijR6Ei81fhprDYTaiVSvC/OG4OKkJFinxuBSw==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (5, 6, N'VĂµ Ngá»c HĂ ', N'ha.student@example.test', N'AQAAAAIAAYagAAAAEEkdwT3FVii8j0o0H0nYdI/Tcj2dZ2lnpWFwtL9oI9VOoVCtR3LKXwi3vLGmclUn5A==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (6, NULL, N'HoĂ ng Quáº£n Trá»‹', N'admin@example.test', N'AQAAAAIAAYagAAAAEAsfIzyNfeWmqGqG4+KoRBwtamAEc211YLRxDLvV+AZuDMiZagJ4B1xjRGJvEdhHSQ==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (7, NULL, N'Äá»— Ká»¹ Thuáº­t', N'facilities@example.test', N'AQAAAAIAAYagAAAAEEiBZx//1IHwelJfjnqaP+F1xM4hCzAI8E+ALnZiVpXrSy1NYFjLbuqIIlC67U2k3A==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[ACCOUNT] ([account_id], [last_updated_by_admin_id], [full_name], [email], [password_hash], [account_status], [created_at]) VALUES (8, NULL, N'NgĂ´ Báº£o Vá»‡', N'guard@example.test', N'AQAAAAIAAYagAAAAEIIGiSbVR7yAUxeRAS06xsy3ny5fIe5kZ8eYRtBOb2LEtfmTvJYal6g4N/QNNHkmHg==', N'ACTIVE', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
SET IDENTITY_INSERT [dbo].[ACCOUNT] OFF
GO
INSERT [dbo].[ADMIN] ([account_id], [admin_scope]) VALUES (6, N'All campuses')
GO
SET IDENTITY_INSERT [dbo].[ASSET_INCIDENT] ON 

INSERT [dbo].[ASSET_INCIDENT] ([incident_id], [inspection_item_id], [incident_type], [reported_at], [review_status], [verified_missing], [reviewed_by_admin_id], [reviewed_at], [incident_notes]) VALUES (1, 4, N'MISSING', CAST(N'2026-10-27T10:22:00.0000000' AS DateTime2), N'CONFIRMED', 1, 6, CAST(N'2026-10-27T11:00:00.0000000' AS DateTime2), N'Confirmed missing chair')
SET IDENTITY_INSERT [dbo].[ASSET_INCIDENT] OFF
GO
SET IDENTITY_INSERT [dbo].[ATTENDANCE] ON 

INSERT [dbo].[ATTENDANCE] ([attendance_id], [booking_id], [guard_id], [outcome], [actual_checkin_at], [recorded_at], [late_minutes]) VALUES (1, 1, 8, N'LATE', CAST(N'2026-10-27T08:20:00.0000000' AS DateTime2), CAST(N'2026-10-27T08:20:00.0000000' AS DateTime2), 20)
INSERT [dbo].[ATTENDANCE] ([attendance_id], [booking_id], [guard_id], [outcome], [actual_checkin_at], [recorded_at], [late_minutes]) VALUES (2, 2, 8, N'ON_TIME', CAST(N'2026-10-27T09:00:00.0000000' AS DateTime2), CAST(N'2026-10-27T09:00:00.0000000' AS DateTime2), 0)
SET IDENTITY_INSERT [dbo].[ATTENDANCE] OFF
GO
SET IDENTITY_INSERT [dbo].[AUDIT_LOG] ON 

INSERT [dbo].[AUDIT_LOG] ([audit_id], [performed_by_account_id], [action_type], [target_entity], [target_key], [occurred_at], [before_summary], [after_summary]) VALUES (1, 6, N'CONFIGURE', N'ROOM', N'1', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2), NULL, N'Room A101 configured')
INSERT [dbo].[AUDIT_LOG] ([audit_id], [performed_by_account_id], [action_type], [target_entity], [target_key], [occurred_at], [before_summary], [after_summary]) VALUES (2, 7, N'CREATE', N'ROOM_ASSET', N'1', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2), NULL, N'Table added')
INSERT [dbo].[AUDIT_LOG] ([audit_id], [performed_by_account_id], [action_type], [target_entity], [target_key], [occurred_at], [before_summary], [after_summary]) VALUES (3, 8, N'CHECKIN', N'ATTENDANCE', N'1', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2), NULL, N'Arrived 20 minutes late')
INSERT [dbo].[AUDIT_LOG] ([audit_id], [performed_by_account_id], [action_type], [target_entity], [target_key], [occurred_at], [before_summary], [after_summary]) VALUES (4, 8, N'CHECKOUT', N'CHECKOUT', N'1', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2), NULL, N'Checked out 20 minutes late')
INSERT [dbo].[AUDIT_LOG] ([audit_id], [performed_by_account_id], [action_type], [target_entity], [target_key], [occurred_at], [before_summary], [after_summary]) VALUES (5, 6, N'REVIEW', N'ASSET_INCIDENT', N'1', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2), N'PENDING', N'CONFIRMED')
SET IDENTITY_INSERT [dbo].[AUDIT_LOG] OFF
GO
SET IDENTITY_INSERT [dbo].[BOOKING] ON 

INSERT [dbo].[BOOKING] ([booking_id], [student_id], [room_id], [start_at], [end_at], [booking_status], [purpose], [created_at]) VALUES (1, 1, 1, CAST(N'2026-10-27T08:00:00.0000000' AS DateTime2), CAST(N'2026-10-27T10:00:00.0000000' AS DateTime2), N'COMPLETED', N'Group study', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[BOOKING] ([booking_id], [student_id], [room_id], [start_at], [end_at], [booking_status], [purpose], [created_at]) VALUES (2, 2, 2, CAST(N'2026-10-27T09:00:00.0000000' AS DateTime2), CAST(N'2026-10-27T11:00:00.0000000' AS DateTime2), N'COMPLETED', N'Project meeting', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[BOOKING] ([booking_id], [student_id], [room_id], [start_at], [end_at], [booking_status], [purpose], [created_at]) VALUES (3, 3, 3, CAST(N'2026-10-28T08:00:00.0000000' AS DateTime2), CAST(N'2026-10-28T10:00:00.0000000' AS DateTime2), N'APPROVED', N'Study room', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[BOOKING] ([booking_id], [student_id], [room_id], [start_at], [end_at], [booking_status], [purpose], [created_at]) VALUES (4, 4, 4, CAST(N'2026-10-29T09:00:00.0000000' AS DateTime2), CAST(N'2026-10-29T11:00:00.0000000' AS DateTime2), N'CANCELLED', N'Team discussion', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
INSERT [dbo].[BOOKING] ([booking_id], [student_id], [room_id], [start_at], [end_at], [booking_status], [purpose], [created_at]) VALUES (5, 5, 5, CAST(N'2026-10-30T13:00:00.0000000' AS DateTime2), CAST(N'2026-10-30T15:00:00.0000000' AS DateTime2), N'APPROVED', N'Practice session', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
SET IDENTITY_INSERT [dbo].[BOOKING] OFF
GO
SET IDENTITY_INSERT [dbo].[CANCELLATION] ON 

INSERT [dbo].[CANCELLATION] ([cancellation_id], [booking_id], [student_id], [cancelled_at], [reason], [decision], [recorded_at]) VALUES (1, 4, 4, CAST(N'2026-10-28T07:30:00.0000000' AS DateTime2), N'Schedule changed', N'APPROVED', CAST(N'2026-10-29T14:48:21.0000000' AS DateTime2))
SET IDENTITY_INSERT [dbo].[CANCELLATION] OFF
GO
SET IDENTITY_INSERT [dbo].[CHECKOUT] ON 

INSERT [dbo].[CHECKOUT] ([checkout_id], [booking_id], [guard_id], [actual_checkout_at], [recorded_at], [late_minutes], [handover_notes]) VALUES (1, 1, 8, CAST(N'2026-10-27T10:20:00.0000000' AS DateTime2), CAST(N'2026-10-27T10:20:00.0000000' AS DateTime2), 20, N'Room checked')
INSERT [dbo].[CHECKOUT] ([checkout_id], [booking_id], [guard_id], [actual_checkout_at], [recorded_at], [late_minutes], [handover_notes]) VALUES (2, 2, 8, CAST(N'2026-10-27T11:00:00.0000000' AS DateTime2), CAST(N'2026-10-27T11:00:00.0000000' AS DateTime2), 0, N'Room checked')
SET IDENTITY_INSERT [dbo].[CHECKOUT] OFF
GO
INSERT [dbo].[FACILITIES_STAFF] ([account_id], [employee_code], [department], [assigned_area]) VALUES (7, N'FS001', N'Facilities', N'Building A')
GO
SET IDENTITY_INSERT [dbo].[INSPECTION] ON 

INSERT [dbo].[INSPECTION] ([inspection_id], [booking_id], [guard_id], [phase], [inspected_at], [overall_condition], [inspection_notes]) VALUES (1, 1, 8, N'IN', CAST(N'2026-10-27T08:20:00.0000000' AS DateTime2), N'OK', NULL)
INSERT [dbo].[INSPECTION] ([inspection_id], [booking_id], [guard_id], [phase], [inspected_at], [overall_condition], [inspection_notes]) VALUES (2, 1, 8, N'OUT', CAST(N'2026-10-27T10:20:00.0000000' AS DateTime2), N'ISSUES', N'One chair missing')
INSERT [dbo].[INSPECTION] ([inspection_id], [booking_id], [guard_id], [phase], [inspected_at], [overall_condition], [inspection_notes]) VALUES (3, 2, 8, N'IN', CAST(N'2026-10-27T09:00:00.0000000' AS DateTime2), N'OK', NULL)
INSERT [dbo].[INSPECTION] ([inspection_id], [booking_id], [guard_id], [phase], [inspected_at], [overall_condition], [inspection_notes]) VALUES (4, 2, 8, N'OUT', CAST(N'2026-10-27T11:00:00.0000000' AS DateTime2), N'OK', NULL)
SET IDENTITY_INSERT [dbo].[INSPECTION] OFF
GO
SET IDENTITY_INSERT [dbo].[INSPECTION_ITEM] ON 

INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (1, 1, 1, N'OK', NULL, CAST(N'2026-10-27T08:21:00.0000000' AS DateTime2))
INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (2, 1, 2, N'OK', NULL, CAST(N'2026-10-27T08:22:00.0000000' AS DateTime2))
INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (3, 2, 1, N'OK', NULL, CAST(N'2026-10-27T10:21:00.0000000' AS DateTime2))
INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (4, 2, 2, N'MISSING', N'Chair absent on checkout', CAST(N'2026-10-27T10:22:00.0000000' AS DateTime2))
INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (5, 3, 3, N'OK', NULL, CAST(N'2026-10-27T09:01:00.0000000' AS DateTime2))
INSERT [dbo].[INSPECTION_ITEM] ([inspection_item_id], [inspection_id], [asset_id], [observed_state], [observation_notes], [confirmed_at]) VALUES (6, 4, 3, N'OK', NULL, CAST(N'2026-10-27T11:01:00.0000000' AS DateTime2))
SET IDENTITY_INSERT [dbo].[INSPECTION_ITEM] OFF
GO
SET IDENTITY_INSERT [dbo].[POLICY] ON 

INSERT [dbo].[POLICY] ([policy_id], [configured_by_admin_id], [effective_from], [effective_to], [weekly_initial_score], [booking_block_below], [checkin_15m_delta], [checkin_over30m_delta], [no_show_cutoff_min], [no_show_delta], [checkout_interval_min], [checkout_delta], [checkout_cap_delta], [missing_item_delta]) VALUES (1, 6, CAST(N'2026-01-01T00:00:00.0000000' AS DateTime2), NULL, 0, 0, -1, -2, 45, -3, 10, -1, -3, -10)
SET IDENTITY_INSERT [dbo].[POLICY] OFF
GO
SET IDENTITY_INSERT [dbo].[ROOM] ON 

INSERT [dbo].[ROOM] ([room_id], [last_configured_by_admin_id], [room_code], [building], [floor], [capacity], [room_status]) VALUES (1, 6, N'A101', N'Building A', 1, 6, N'AVAILABLE')
INSERT [dbo].[ROOM] ([room_id], [last_configured_by_admin_id], [room_code], [building], [floor], [capacity], [room_status]) VALUES (2, 6, N'A102', N'Building A', 1, 8, N'AVAILABLE')
INSERT [dbo].[ROOM] ([room_id], [last_configured_by_admin_id], [room_code], [building], [floor], [capacity], [room_status]) VALUES (3, 6, N'A201', N'Building A', 2, 6, N'AVAILABLE')
INSERT [dbo].[ROOM] ([room_id], [last_configured_by_admin_id], [room_code], [building], [floor], [capacity], [room_status]) VALUES (4, 6, N'B101', N'Building B', 1, 10, N'AVAILABLE')
INSERT [dbo].[ROOM] ([room_id], [last_configured_by_admin_id], [room_code], [building], [floor], [capacity], [room_status]) VALUES (5, 6, N'B202', N'Building B', 2, 4, N'AVAILABLE')
SET IDENTITY_INSERT [dbo].[ROOM] OFF
GO
SET IDENTITY_INSERT [dbo].[ROOM_ASSET] ON 

INSERT [dbo].[ROOM_ASSET] ([asset_id], [room_id], [created_by_staff_id], [updated_by_staff_id], [last_configured_by_admin_id], [asset_tag], [asset_name], [registered_condition], [asset_status]) VALUES (1, 1, 7, NULL, 6, N'A101-TBL-01', N'Study table', N'GOOD', N'ACTIVE')
INSERT [dbo].[ROOM_ASSET] ([asset_id], [room_id], [created_by_staff_id], [updated_by_staff_id], [last_configured_by_admin_id], [asset_tag], [asset_name], [registered_condition], [asset_status]) VALUES (2, 1, 7, NULL, 6, N'A101-CHR-01', N'Chair', N'GOOD', N'ACTIVE')
INSERT [dbo].[ROOM_ASSET] ([asset_id], [room_id], [created_by_staff_id], [updated_by_staff_id], [last_configured_by_admin_id], [asset_tag], [asset_name], [registered_condition], [asset_status]) VALUES (3, 2, 7, NULL, 6, N'A102-PRJ-01', N'Projector', N'GOOD', N'ACTIVE')
INSERT [dbo].[ROOM_ASSET] ([asset_id], [room_id], [created_by_staff_id], [updated_by_staff_id], [last_configured_by_admin_id], [asset_tag], [asset_name], [registered_condition], [asset_status]) VALUES (4, 3, 7, NULL, 6, N'A201-AC-01', N'Air conditioner', N'GOOD', N'ACTIVE')
INSERT [dbo].[ROOM_ASSET] ([asset_id], [room_id], [created_by_staff_id], [updated_by_staff_id], [last_configured_by_admin_id], [asset_tag], [asset_name], [registered_condition], [asset_status]) VALUES (5, 5, 7, NULL, 6, N'B202-BRD-01', N'Whiteboard', N'GOOD', N'ACTIVE')
SET IDENTITY_INSERT [dbo].[ROOM_ASSET] OFF
GO
INSERT [dbo].[SECURITY_GUARD] ([account_id], [employee_code], [shift_label]) VALUES (8, N'SG001', N'Morning shift')
GO
INSERT [dbo].[STUDENT] ([account_id], [student_code], [cohort], [enrollment_status]) VALUES (1, N'ST001', N'K18', N'ENROLLED')
INSERT [dbo].[STUDENT] ([account_id], [student_code], [cohort], [enrollment_status]) VALUES (2, N'ST002', N'K18', N'ENROLLED')
INSERT [dbo].[STUDENT] ([account_id], [student_code], [cohort], [enrollment_status]) VALUES (3, N'ST003', N'K19', N'ENROLLED')
INSERT [dbo].[STUDENT] ([account_id], [student_code], [cohort], [enrollment_status]) VALUES (4, N'ST004', N'K19', N'ENROLLED')
INSERT [dbo].[STUDENT] ([account_id], [student_code], [cohort], [enrollment_status]) VALUES (5, N'ST005', N'K20', N'ENROLLED')
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_ACCOUNT_email]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[ACCOUNT] ADD  CONSTRAINT [UQ_ACCOUNT_email] UNIQUE NONCLUSTERED 
(
	[email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_ACCOUNT_PROFILE_ITEM_account]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE NONCLUSTERED INDEX [IX_ACCOUNT_PROFILE_ITEM_account] ON [dbo].[ACCOUNT_PROFILE_ITEM]
(
	[account_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_ASSET_INCIDENT_item]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[ASSET_INCIDENT] ADD  CONSTRAINT [UQ_ASSET_INCIDENT_item] UNIQUE NONCLUSTERED 
(
	[inspection_item_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_ATTENDANCE_booking]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[ATTENDANCE] ADD  CONSTRAINT [UQ_ATTENDANCE_booking] UNIQUE NONCLUSTERED 
(
	[booking_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_BOOKING_id_student]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[BOOKING] ADD  CONSTRAINT [UQ_BOOKING_id_student] UNIQUE NONCLUSTERED 
(
	[booking_id] ASC,
	[student_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_BOOKING_room_time]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE NONCLUSTERED INDEX [IX_BOOKING_room_time] ON [dbo].[BOOKING]
(
	[room_id] ASC,
	[start_at] ASC,
	[end_at] ASC
)
INCLUDE([booking_status]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_CANCELLATION_booking]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[CANCELLATION] ADD  CONSTRAINT [UQ_CANCELLATION_booking] UNIQUE NONCLUSTERED 
(
	[booking_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_CHECKOUT_booking]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[CHECKOUT] ADD  CONSTRAINT [UQ_CHECKOUT_booking] UNIQUE NONCLUSTERED 
(
	[booking_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_FACILITIES_STAFF_code]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[FACILITIES_STAFF] ADD  CONSTRAINT [UQ_FACILITIES_STAFF_code] UNIQUE NONCLUSTERED 
(
	[employee_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_INSPECTION_booking_phase]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[INSPECTION] ADD  CONSTRAINT [UQ_INSPECTION_booking_phase] UNIQUE NONCLUSTERED 
(
	[booking_id] ASC,
	[phase] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_INSPECTION_ITEM_pair]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[INSPECTION_ITEM] ADD  CONSTRAINT [UQ_INSPECTION_ITEM_pair] UNIQUE NONCLUSTERED 
(
	[inspection_id] ASC,
	[asset_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_REPUTATION_EVENT_week]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE NONCLUSTERED INDEX [IX_REPUTATION_EVENT_week] ON [dbo].[REPUTATION_EVENT]
(
	[weekly_reputation_id] ASC,
	[occurred_at] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_REPUTATION_EVENT_attendance]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_REPUTATION_EVENT_attendance] ON [dbo].[REPUTATION_EVENT]
(
	[attendance_id] ASC
)
WHERE ([attendance_id] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_REPUTATION_EVENT_checkout]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_REPUTATION_EVENT_checkout] ON [dbo].[REPUTATION_EVENT]
(
	[checkout_id] ASC
)
WHERE ([checkout_id] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UX_REPUTATION_EVENT_incident]    Script Date: 03/11/2026 10:14:21 SA ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_REPUTATION_EVENT_incident] ON [dbo].[REPUTATION_EVENT]
(
	[incident_id] ASC
)
WHERE ([incident_id] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_ROOM_code]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[ROOM] ADD  CONSTRAINT [UQ_ROOM_code] UNIQUE NONCLUSTERED 
(
	[room_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_ROOM_ASSET_tag]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[ROOM_ASSET] ADD  CONSTRAINT [UQ_ROOM_ASSET_tag] UNIQUE NONCLUSTERED 
(
	[asset_tag] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_SECURITY_GUARD_code]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[SECURITY_GUARD] ADD  CONSTRAINT [UQ_SECURITY_GUARD_code] UNIQUE NONCLUSTERED 
(
	[employee_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_STUDENT_code]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[STUDENT] ADD  CONSTRAINT [UQ_STUDENT_code] UNIQUE NONCLUSTERED 
(
	[student_code] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_WEEKLY_REPUTATION_student_week]    Script Date: 03/11/2026 10:14:21 SA ******/
ALTER TABLE [dbo].[WEEKLY_REPUTATION] ADD  CONSTRAINT [UQ_WEEKLY_REPUTATION_student_week] UNIQUE NONCLUSTERED 
(
	[student_id] ASC,
	[week_start] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[ACCOUNT] ADD  CONSTRAINT [DF_ACCOUNT_status]  DEFAULT ('ACTIVE') FOR [account_status]
GO
ALTER TABLE [dbo].[ACCOUNT] ADD  CONSTRAINT [DF_ACCOUNT_created]  DEFAULT (sysutcdatetime()) FOR [created_at]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] ADD  CONSTRAINT [DF_ASSET_INCIDENT_verified]  DEFAULT ((0)) FOR [verified_missing]
GO
ALTER TABLE [dbo].[ATTENDANCE] ADD  CONSTRAINT [DF_ATTENDANCE_recorded]  DEFAULT (sysutcdatetime()) FOR [recorded_at]
GO
ALTER TABLE [dbo].[AUDIT_LOG] ADD  CONSTRAINT [DF_AUDIT_LOG_occurred]  DEFAULT (sysutcdatetime()) FOR [occurred_at]
GO
ALTER TABLE [dbo].[BOOKING] ADD  CONSTRAINT [DF_BOOKING_status]  DEFAULT ('APPROVED') FOR [booking_status]
GO
ALTER TABLE [dbo].[BOOKING] ADD  CONSTRAINT [DF_BOOKING_created]  DEFAULT (sysutcdatetime()) FOR [created_at]
GO
ALTER TABLE [dbo].[CANCELLATION] ADD  CONSTRAINT [DF_CANCELLATION_recorded]  DEFAULT (sysutcdatetime()) FOR [recorded_at]
GO
ALTER TABLE [dbo].[CHECKOUT] ADD  CONSTRAINT [DF_CHECKOUT_recorded]  DEFAULT (sysutcdatetime()) FOR [recorded_at]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_initial]  DEFAULT ((0)) FOR [weekly_initial_score]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_threshold]  DEFAULT ((0)) FOR [booking_block_below]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_15m]  DEFAULT ((-1)) FOR [checkin_15m_delta]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_over30]  DEFAULT ((-2)) FOR [checkin_over30m_delta]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_noshow]  DEFAULT ((-3)) FOR [no_show_delta]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_interval]  DEFAULT ((10)) FOR [checkout_interval_min]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_checkout]  DEFAULT ((-1)) FOR [checkout_delta]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_cap]  DEFAULT ((-3)) FOR [checkout_cap_delta]
GO
ALTER TABLE [dbo].[POLICY] ADD  CONSTRAINT [DF_POLICY_missing]  DEFAULT ((-10)) FOR [missing_item_delta]
GO
ALTER TABLE [dbo].[ROOM] ADD  CONSTRAINT [DF_ROOM_status]  DEFAULT ('AVAILABLE') FOR [room_status]
GO
ALTER TABLE [dbo].[STUDENT] ADD  CONSTRAINT [DF_STUDENT_status]  DEFAULT ('ENROLLED') FOR [enrollment_status]
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION] ADD  CONSTRAINT [DF_WEEKLY_REPUTATION_updated]  DEFAULT (sysutcdatetime()) FOR [updated_at]
GO
ALTER TABLE [dbo].[ACCOUNT]  WITH CHECK ADD  CONSTRAINT [FK_ACCOUNT_last_admin] FOREIGN KEY([last_updated_by_admin_id])
REFERENCES [dbo].[ADMIN] ([account_id])
GO
ALTER TABLE [dbo].[ACCOUNT] CHECK CONSTRAINT [FK_ACCOUNT_last_admin]
GO
ALTER TABLE [dbo].[ACCOUNT_PROFILE_ITEM]  WITH CHECK ADD  CONSTRAINT [FK_ACCOUNT_PROFILE_ITEM_ACCOUNT] FOREIGN KEY([account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[ACCOUNT_PROFILE_ITEM] CHECK CONSTRAINT [FK_ACCOUNT_PROFILE_ITEM_ACCOUNT]
GO
ALTER TABLE [dbo].[ADMIN]  WITH CHECK ADD  CONSTRAINT [FK_ADMIN_account] FOREIGN KEY([account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[ADMIN] CHECK CONSTRAINT [FK_ADMIN_account]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_INCIDENT_admin] FOREIGN KEY([reviewed_by_admin_id])
REFERENCES [dbo].[ADMIN] ([account_id])
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [FK_ASSET_INCIDENT_admin]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [FK_ASSET_INCIDENT_item] FOREIGN KEY([inspection_item_id])
REFERENCES [dbo].[INSPECTION_ITEM] ([inspection_item_id])
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [FK_ASSET_INCIDENT_item]
GO
ALTER TABLE [dbo].[ATTENDANCE]  WITH CHECK ADD  CONSTRAINT [FK_ATTENDANCE_booking] FOREIGN KEY([booking_id])
REFERENCES [dbo].[BOOKING] ([booking_id])
GO
ALTER TABLE [dbo].[ATTENDANCE] CHECK CONSTRAINT [FK_ATTENDANCE_booking]
GO
ALTER TABLE [dbo].[ATTENDANCE]  WITH CHECK ADD  CONSTRAINT [FK_ATTENDANCE_guard] FOREIGN KEY([guard_id])
REFERENCES [dbo].[SECURITY_GUARD] ([account_id])
GO
ALTER TABLE [dbo].[ATTENDANCE] CHECK CONSTRAINT [FK_ATTENDANCE_guard]
GO
ALTER TABLE [dbo].[AUDIT_LOG]  WITH CHECK ADD  CONSTRAINT [FK_AUDIT_LOG_account] FOREIGN KEY([performed_by_account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[AUDIT_LOG] CHECK CONSTRAINT [FK_AUDIT_LOG_account]
GO
ALTER TABLE [dbo].[BOOKING]  WITH CHECK ADD  CONSTRAINT [FK_BOOKING_room] FOREIGN KEY([room_id])
REFERENCES [dbo].[ROOM] ([room_id])
GO
ALTER TABLE [dbo].[BOOKING] CHECK CONSTRAINT [FK_BOOKING_room]
GO
ALTER TABLE [dbo].[BOOKING]  WITH CHECK ADD  CONSTRAINT [FK_BOOKING_student] FOREIGN KEY([student_id])
REFERENCES [dbo].[STUDENT] ([account_id])
GO
ALTER TABLE [dbo].[BOOKING] CHECK CONSTRAINT [FK_BOOKING_student]
GO
ALTER TABLE [dbo].[CANCELLATION]  WITH CHECK ADD  CONSTRAINT [FK_CANCELLATION_booking_student] FOREIGN KEY([booking_id], [student_id])
REFERENCES [dbo].[BOOKING] ([booking_id], [student_id])
GO
ALTER TABLE [dbo].[CANCELLATION] CHECK CONSTRAINT [FK_CANCELLATION_booking_student]
GO
ALTER TABLE [dbo].[CHECKOUT]  WITH CHECK ADD  CONSTRAINT [FK_CHECKOUT_booking] FOREIGN KEY([booking_id])
REFERENCES [dbo].[BOOKING] ([booking_id])
GO
ALTER TABLE [dbo].[CHECKOUT] CHECK CONSTRAINT [FK_CHECKOUT_booking]
GO
ALTER TABLE [dbo].[CHECKOUT]  WITH CHECK ADD  CONSTRAINT [FK_CHECKOUT_guard] FOREIGN KEY([guard_id])
REFERENCES [dbo].[SECURITY_GUARD] ([account_id])
GO
ALTER TABLE [dbo].[CHECKOUT] CHECK CONSTRAINT [FK_CHECKOUT_guard]
GO
ALTER TABLE [dbo].[FACILITIES_STAFF]  WITH CHECK ADD  CONSTRAINT [FK_FACILITIES_STAFF_account] FOREIGN KEY([account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[FACILITIES_STAFF] CHECK CONSTRAINT [FK_FACILITIES_STAFF_account]
GO
ALTER TABLE [dbo].[INSPECTION]  WITH CHECK ADD  CONSTRAINT [FK_INSPECTION_booking] FOREIGN KEY([booking_id])
REFERENCES [dbo].[BOOKING] ([booking_id])
GO
ALTER TABLE [dbo].[INSPECTION] CHECK CONSTRAINT [FK_INSPECTION_booking]
GO
ALTER TABLE [dbo].[INSPECTION]  WITH CHECK ADD  CONSTRAINT [FK_INSPECTION_guard] FOREIGN KEY([guard_id])
REFERENCES [dbo].[SECURITY_GUARD] ([account_id])
GO
ALTER TABLE [dbo].[INSPECTION] CHECK CONSTRAINT [FK_INSPECTION_guard]
GO
ALTER TABLE [dbo].[INSPECTION_ITEM]  WITH CHECK ADD  CONSTRAINT [FK_INSPECTION_ITEM_asset] FOREIGN KEY([asset_id])
REFERENCES [dbo].[ROOM_ASSET] ([asset_id])
GO
ALTER TABLE [dbo].[INSPECTION_ITEM] CHECK CONSTRAINT [FK_INSPECTION_ITEM_asset]
GO
ALTER TABLE [dbo].[INSPECTION_ITEM]  WITH CHECK ADD  CONSTRAINT [FK_INSPECTION_ITEM_inspection] FOREIGN KEY([inspection_id])
REFERENCES [dbo].[INSPECTION] ([inspection_id])
GO
ALTER TABLE [dbo].[INSPECTION_ITEM] CHECK CONSTRAINT [FK_INSPECTION_ITEM_inspection]
GO
ALTER TABLE [dbo].[POLICY]  WITH CHECK ADD  CONSTRAINT [FK_POLICY_admin] FOREIGN KEY([configured_by_admin_id])
REFERENCES [dbo].[ADMIN] ([account_id])
GO
ALTER TABLE [dbo].[POLICY] CHECK CONSTRAINT [FK_POLICY_admin]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_attendance] FOREIGN KEY([attendance_id])
REFERENCES [dbo].[ATTENDANCE] ([attendance_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_attendance]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_checkout] FOREIGN KEY([checkout_id])
REFERENCES [dbo].[CHECKOUT] ([checkout_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_checkout]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_incident] FOREIGN KEY([incident_id])
REFERENCES [dbo].[ASSET_INCIDENT] ([incident_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_incident]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_policy] FOREIGN KEY([policy_id])
REFERENCES [dbo].[POLICY] ([policy_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_policy]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_recorder] FOREIGN KEY([recorded_by_account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_recorder]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [FK_REPUTATION_EVENT_week] FOREIGN KEY([weekly_reputation_id])
REFERENCES [dbo].[WEEKLY_REPUTATION] ([weekly_reputation_id])
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [FK_REPUTATION_EVENT_week]
GO
ALTER TABLE [dbo].[ROOM]  WITH CHECK ADD  CONSTRAINT [FK_ROOM_admin] FOREIGN KEY([last_configured_by_admin_id])
REFERENCES [dbo].[ADMIN] ([account_id])
GO
ALTER TABLE [dbo].[ROOM] CHECK CONSTRAINT [FK_ROOM_admin]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [FK_ROOM_ASSET_admin] FOREIGN KEY([last_configured_by_admin_id])
REFERENCES [dbo].[ADMIN] ([account_id])
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [FK_ROOM_ASSET_admin]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [FK_ROOM_ASSET_creator] FOREIGN KEY([created_by_staff_id])
REFERENCES [dbo].[FACILITIES_STAFF] ([account_id])
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [FK_ROOM_ASSET_creator]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [FK_ROOM_ASSET_room] FOREIGN KEY([room_id])
REFERENCES [dbo].[ROOM] ([room_id])
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [FK_ROOM_ASSET_room]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [FK_ROOM_ASSET_updater] FOREIGN KEY([updated_by_staff_id])
REFERENCES [dbo].[FACILITIES_STAFF] ([account_id])
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [FK_ROOM_ASSET_updater]
GO
ALTER TABLE [dbo].[SECURITY_GUARD]  WITH CHECK ADD  CONSTRAINT [FK_SECURITY_GUARD_account] FOREIGN KEY([account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[SECURITY_GUARD] CHECK CONSTRAINT [FK_SECURITY_GUARD_account]
GO
ALTER TABLE [dbo].[STUDENT]  WITH CHECK ADD  CONSTRAINT [FK_STUDENT_account] FOREIGN KEY([account_id])
REFERENCES [dbo].[ACCOUNT] ([account_id])
GO
ALTER TABLE [dbo].[STUDENT] CHECK CONSTRAINT [FK_STUDENT_account]
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION]  WITH CHECK ADD  CONSTRAINT [FK_WEEKLY_REPUTATION_student] FOREIGN KEY([student_id])
REFERENCES [dbo].[STUDENT] ([account_id])
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION] CHECK CONSTRAINT [FK_WEEKLY_REPUTATION_student]
GO
ALTER TABLE [dbo].[ACCOUNT]  WITH CHECK ADD  CONSTRAINT [CK_ACCOUNT_status] CHECK  (([account_status]='LOCKED' OR [account_status]='INACTIVE' OR [account_status]='ACTIVE'))
GO
ALTER TABLE [dbo].[ACCOUNT] CHECK CONSTRAINT [CK_ACCOUNT_status]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [CK_ASSET_INCIDENT_review] CHECK  (([review_status]='REJECTED' OR [review_status]='CONFIRMED' OR [review_status]='PENDING'))
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [CK_ASSET_INCIDENT_review]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [CK_ASSET_INCIDENT_reviewer] CHECK  (([reviewed_by_admin_id] IS NULL AND [reviewed_at] IS NULL OR [reviewed_by_admin_id] IS NOT NULL AND [reviewed_at] IS NOT NULL))
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [CK_ASSET_INCIDENT_reviewer]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [CK_ASSET_INCIDENT_type] CHECK  (([incident_type]='DAMAGED' OR [incident_type]='MISSING'))
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [CK_ASSET_INCIDENT_type]
GO
ALTER TABLE [dbo].[ASSET_INCIDENT]  WITH CHECK ADD  CONSTRAINT [CK_ASSET_INCIDENT_verified] CHECK  (([verified_missing]=(0) OR [incident_type]='MISSING' AND [review_status]='CONFIRMED'))
GO
ALTER TABLE [dbo].[ASSET_INCIDENT] CHECK CONSTRAINT [CK_ASSET_INCIDENT_verified]
GO
ALTER TABLE [dbo].[ATTENDANCE]  WITH CHECK ADD  CONSTRAINT [CK_ATTENDANCE_checkin] CHECK  (([outcome]='NO_SHOW' AND [actual_checkin_at] IS NULL AND [late_minutes] IS NULL OR [outcome]='ON_TIME' AND [actual_checkin_at] IS NOT NULL AND [late_minutes]=(0) OR [outcome]='LATE' AND [actual_checkin_at] IS NOT NULL AND [late_minutes]>(0)))
GO
ALTER TABLE [dbo].[ATTENDANCE] CHECK CONSTRAINT [CK_ATTENDANCE_checkin]
GO
ALTER TABLE [dbo].[ATTENDANCE]  WITH CHECK ADD  CONSTRAINT [CK_ATTENDANCE_outcome] CHECK  (([outcome]='NO_SHOW' OR [outcome]='LATE' OR [outcome]='ON_TIME'))
GO
ALTER TABLE [dbo].[ATTENDANCE] CHECK CONSTRAINT [CK_ATTENDANCE_outcome]
GO
ALTER TABLE [dbo].[BOOKING]  WITH CHECK ADD  CONSTRAINT [CK_BOOKING_period] CHECK  (([end_at]>[start_at]))
GO
ALTER TABLE [dbo].[BOOKING] CHECK CONSTRAINT [CK_BOOKING_period]
GO
ALTER TABLE [dbo].[BOOKING]  WITH CHECK ADD  CONSTRAINT [CK_BOOKING_status] CHECK  (([booking_status]='REJECTED' OR [booking_status]='COMPLETED' OR [booking_status]='CANCELLED' OR [booking_status]='APPROVED' OR [booking_status]='PENDING'))
GO
ALTER TABLE [dbo].[BOOKING] CHECK CONSTRAINT [CK_BOOKING_status]
GO
ALTER TABLE [dbo].[CANCELLATION]  WITH CHECK ADD  CONSTRAINT [CK_CANCELLATION_decision] CHECK  (([decision]='REJECTED' OR [decision]='APPROVED'))
GO
ALTER TABLE [dbo].[CANCELLATION] CHECK CONSTRAINT [CK_CANCELLATION_decision]
GO
ALTER TABLE [dbo].[CHECKOUT]  WITH CHECK ADD  CONSTRAINT [CK_CHECKOUT_late] CHECK  (([late_minutes] IS NULL OR [late_minutes]>=(0)))
GO
ALTER TABLE [dbo].[CHECKOUT] CHECK CONSTRAINT [CK_CHECKOUT_late]
GO
ALTER TABLE [dbo].[CHECKOUT]  WITH CHECK ADD  CONSTRAINT [CK_CHECKOUT_time] CHECK  (([actual_checkout_at] IS NULL AND [late_minutes] IS NULL OR [actual_checkout_at] IS NOT NULL AND [late_minutes] IS NOT NULL))
GO
ALTER TABLE [dbo].[CHECKOUT] CHECK CONSTRAINT [CK_CHECKOUT_time]
GO
ALTER TABLE [dbo].[INSPECTION]  WITH CHECK ADD  CONSTRAINT [CK_INSPECTION_condition] CHECK  (([overall_condition]='PENDING' OR [overall_condition]='ISSUES' OR [overall_condition]='OK'))
GO
ALTER TABLE [dbo].[INSPECTION] CHECK CONSTRAINT [CK_INSPECTION_condition]
GO
ALTER TABLE [dbo].[INSPECTION]  WITH CHECK ADD  CONSTRAINT [CK_INSPECTION_phase] CHECK  (([phase]='OUT' OR [phase]='IN'))
GO
ALTER TABLE [dbo].[INSPECTION] CHECK CONSTRAINT [CK_INSPECTION_phase]
GO
ALTER TABLE [dbo].[INSPECTION_ITEM]  WITH CHECK ADD  CONSTRAINT [CK_INSPECTION_ITEM_state] CHECK  (([observed_state]='MISSING' OR [observed_state]='DAMAGED' OR [observed_state]='OK'))
GO
ALTER TABLE [dbo].[INSPECTION_ITEM] CHECK CONSTRAINT [CK_INSPECTION_ITEM_state]
GO
ALTER TABLE [dbo].[POLICY]  WITH CHECK ADD  CONSTRAINT [CK_POLICY_period] CHECK  (([effective_to] IS NULL OR [effective_to]>[effective_from]))
GO
ALTER TABLE [dbo].[POLICY] CHECK CONSTRAINT [CK_POLICY_period]
GO
ALTER TABLE [dbo].[POLICY]  WITH CHECK ADD  CONSTRAINT [CK_POLICY_values] CHECK  (([checkin_15m_delta]<=(0) AND [checkin_over30m_delta]<=(0) AND [no_show_delta]<=(0) AND [checkout_delta]<(0) AND [checkout_cap_delta]<=(0) AND [missing_item_delta]<=(0) AND [checkout_interval_min]>(0) AND ([no_show_cutoff_min] IS NULL OR [no_show_cutoff_min]>(30))))
GO
ALTER TABLE [dbo].[POLICY] CHECK CONSTRAINT [CK_POLICY_values]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [CK_REPUTATION_EVENT_source] CHECK  ((([event_type]='NO_SHOW' OR [event_type]='LATE_CHECKIN') AND [attendance_id] IS NOT NULL AND [checkout_id] IS NULL AND [incident_id] IS NULL OR [event_type]='LATE_CHECKOUT' AND [attendance_id] IS NULL AND [checkout_id] IS NOT NULL AND [incident_id] IS NULL OR [event_type]='MISSING_ASSET' AND [attendance_id] IS NULL AND [checkout_id] IS NULL AND [incident_id] IS NOT NULL OR [event_type]='MANUAL_ADJUSTMENT' AND [attendance_id] IS NULL AND [checkout_id] IS NULL AND [incident_id] IS NULL AND [recorded_by_account_id] IS NOT NULL))
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [CK_REPUTATION_EVENT_source]
GO
ALTER TABLE [dbo].[REPUTATION_EVENT]  WITH CHECK ADD  CONSTRAINT [CK_REPUTATION_EVENT_type] CHECK  (([event_type]='MANUAL_ADJUSTMENT' OR [event_type]='MISSING_ASSET' OR [event_type]='LATE_CHECKOUT' OR [event_type]='NO_SHOW' OR [event_type]='LATE_CHECKIN'))
GO
ALTER TABLE [dbo].[REPUTATION_EVENT] CHECK CONSTRAINT [CK_REPUTATION_EVENT_type]
GO
ALTER TABLE [dbo].[ROOM]  WITH CHECK ADD  CONSTRAINT [CK_ROOM_capacity] CHECK  (([capacity]>(0)))
GO
ALTER TABLE [dbo].[ROOM] CHECK CONSTRAINT [CK_ROOM_capacity]
GO
ALTER TABLE [dbo].[ROOM]  WITH CHECK ADD  CONSTRAINT [CK_ROOM_floor] CHECK  (([floor]>=(0)))
GO
ALTER TABLE [dbo].[ROOM] CHECK CONSTRAINT [CK_ROOM_floor]
GO
ALTER TABLE [dbo].[ROOM]  WITH CHECK ADD  CONSTRAINT [CK_ROOM_status] CHECK  (([room_status]='INACTIVE' OR [room_status]='MAINTENANCE' OR [room_status]='AVAILABLE'))
GO
ALTER TABLE [dbo].[ROOM] CHECK CONSTRAINT [CK_ROOM_status]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [CK_ROOM_ASSET_condition] CHECK  (([registered_condition]='DAMAGED' OR [registered_condition]='WORN' OR [registered_condition]='GOOD'))
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [CK_ROOM_ASSET_condition]
GO
ALTER TABLE [dbo].[ROOM_ASSET]  WITH CHECK ADD  CONSTRAINT [CK_ROOM_ASSET_status] CHECK  (([asset_status]='MISSING' OR [asset_status]='RETIRED' OR [asset_status]='MAINTENANCE' OR [asset_status]='ACTIVE'))
GO
ALTER TABLE [dbo].[ROOM_ASSET] CHECK CONSTRAINT [CK_ROOM_ASSET_status]
GO
ALTER TABLE [dbo].[STUDENT]  WITH CHECK ADD  CONSTRAINT [CK_STUDENT_status] CHECK  (([enrollment_status]='GRADUATED' OR [enrollment_status]='SUSPENDED' OR [enrollment_status]='ENROLLED'))
GO
ALTER TABLE [dbo].[STUDENT] CHECK CONSTRAINT [CK_STUDENT_status]
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION]  WITH CHECK ADD  CONSTRAINT [CK_WEEKLY_REPUTATION_block] CHECK  (([booking_blocked]=case when [current_score]<(0) then (1) else (0) end))
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION] CHECK CONSTRAINT [CK_WEEKLY_REPUTATION_block]
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION]  WITH CHECK ADD  CONSTRAINT [CK_WEEKLY_REPUTATION_monday] CHECK  ((datediff(day,CONVERT([date],'19000101',(112)),[week_start])%(7)=(0)))
GO
ALTER TABLE [dbo].[WEEKLY_REPUTATION] CHECK CONSTRAINT [CK_WEEKLY_REPUTATION_monday]
GO
/****** Object:  StoredProcedure [dbo].[usp_BookRoom]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* Atomic booking request; prevents double-booking and negative-score booking.
   Times are stored as UTC DATETIME2; supply UTC values from the application. */
CREATE   PROCEDURE [dbo].[usp_BookRoom]
    @student_id INT, @room_id INT, @start_at DATETIME2(0), @end_at DATETIME2(0),
    @purpose NVARCHAR(300)=NULL, @booking_id BIGINT OUTPUT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  IF @start_at>=@end_at THROW 51003, 'End time must be after start time.', 1;
  BEGIN TRAN;
    DECLARE @policy_id INT, @initial INT, @threshold INT, @week DATE;
    -- Booking permission is based on the current week's reputation at request time,
    -- even when the reserved room is for a later week.
    SET @week=DATEADD(DAY, -(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,SYSUTCDATETIME())) % 7), CONVERT(DATE,SYSUTCDATETIME()));
    SELECT TOP (1) @policy_id=policy_id,@initial=weekly_initial_score,@threshold=booking_block_below
      FROM dbo.POLICY WHERE effective_from<=SYSUTCDATETIME()
       AND (effective_to IS NULL OR effective_to>SYSUTCDATETIME())
      ORDER BY effective_from DESC,policy_id DESC;
    IF @policy_id IS NULL THROW 51004, 'No active booking policy.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.STUDENT s JOIN dbo.ACCOUNT a ON a.account_id=s.account_id
          WHERE s.account_id=@student_id AND s.enrollment_status='ENROLLED' AND a.account_status='ACTIVE')
        THROW 51005, 'Student is not active.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.ROOM WHERE room_id=@room_id AND room_status='AVAILABLE')
        THROW 51006, 'Room is unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK) WHERE student_id=@student_id AND week_start=@week)
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES (@student_id,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
    IF EXISTS (SELECT 1 FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student_id AND week_start=@week AND current_score<@threshold)
        THROW 51007, 'Weekly reputation is below booking threshold.', 1;
    IF EXISTS (SELECT 1 FROM dbo.BOOKING WITH (UPDLOCK,HOLDLOCK,INDEX(IX_BOOKING_room_time))
      WHERE room_id=@room_id AND booking_status IN ('PENDING','APPROVED')
        AND start_at<@end_at AND @start_at<end_at)
        THROW 51008, 'Time slot is occupied.', 1;
    INSERT dbo.BOOKING(student_id,room_id,start_at,end_at,booking_status,purpose)
      VALUES(@student_id,@room_id,@start_at,@end_at,'APPROVED',@purpose);
    SET @booking_id=CONVERT(BIGINT,SCOPE_IDENTITY());
  COMMIT;
END;

GO
/****** Object:  StoredProcedure [dbo].[usp_CancelBooking]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[usp_CancelBooking]
    @booking_id BIGINT, @student_id INT, @reason NVARCHAR(300)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    IF NOT EXISTS (SELECT 1 FROM dbo.BOOKING WITH (UPDLOCK,HOLDLOCK)
      WHERE booking_id=@booking_id AND student_id=@student_id AND booking_status IN ('PENDING','APPROVED') AND start_at>SYSUTCDATETIME())
      THROW 51009, 'Booking is not owned by this student or cannot be cancelled.', 1;
    UPDATE dbo.BOOKING SET booking_status='CANCELLED' WHERE booking_id=@booking_id;
    INSERT dbo.CANCELLATION(booking_id,student_id,cancelled_at,reason,decision)
      VALUES(@booking_id,@student_id,SYSUTCDATETIME(),@reason,'APPROVED');
  COMMIT;
END;

GO
/****** Object:  StoredProcedure [dbo].[usp_RecordPenalty]    Script Date: 03/11/2026 10:14:21 SA ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/* Penalty categories are exclusive for a single check-in record:
   <=15 minutes: no penalty; >15 and <=30: -1; >30: -2; no-show: -3.
   Checkout: over 10/20/30 minutes -1/-2/-3, capped at -3.
   Confirmed missing item: -10 per distinct asset incident.
   No-show cutoff remains a configurable policy value; NULL disables no-show recording. */
CREATE   PROCEDURE [dbo].[usp_RecordPenalty]
    @source_type VARCHAR(30), @source_id BIGINT, @actor_account_id INT,
    @manual_delta INT=NULL, @notes NVARCHAR(300)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    DECLARE @student INT,@at DATETIME2(0),@delta INT,@late INT,@policy INT,
      @weekly BIGINT,@event_type VARCHAR(40),@reason VARCHAR(50),@initial INT;
    IF @source_type='ATTENDANCE'
    BEGIN
      SELECT @student=b.student_id,@at=COALESCE(a.actual_checkin_at,a.recorded_at),@late=a.late_minutes,
        @event_type=CASE WHEN a.outcome='NO_SHOW' THEN 'NO_SHOW' ELSE 'LATE_CHECKIN' END
      FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE a.attendance_id=@source_id;
      IF @student IS NULL THROW 51010, 'Attendance not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE attendance_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
      IF NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id
         WHERE a.attendance_id=@source_id AND b.booking_status IN ('APPROVED','COMPLETED'))
        THROW 51012, 'Booking status is not eligible for a penalty.', 1;
    END
    ELSE IF @source_type='CHECKOUT'
    BEGIN
      SELECT @student=b.student_id,@at=c.actual_checkout_at,@late=c.late_minutes,@event_type='LATE_CHECKOUT'
      FROM dbo.CHECKOUT c JOIN dbo.BOOKING b ON b.booking_id=c.booking_id WHERE c.checkout_id=@source_id;
      IF @student IS NULL OR @at IS NULL THROW 51013, 'Completed checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE checkout_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE IF @source_type='ASSET_INCIDENT'
    BEGIN
      SELECT @student=b.student_id,@at=i.reviewed_at,@event_type='MISSING_ASSET'
      FROM dbo.ASSET_INCIDENT i JOIN dbo.INSPECTION_ITEM it ON it.inspection_item_id=i.inspection_item_id
       JOIN dbo.INSPECTION p ON p.inspection_id=it.inspection_id
       JOIN dbo.BOOKING b ON b.booking_id=p.booking_id
      WHERE i.incident_id=@source_id AND p.phase='OUT' AND it.observed_state='MISSING'
        AND i.incident_type='MISSING' AND i.review_status='CONFIRMED' AND i.verified_missing=1;
      IF @student IS NULL THROW 51014, 'Confirmed missing item at checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE THROW 51015, 'Source type must be ATTENDANCE, CHECKOUT or ASSET_INCIDENT.', 1;
    SELECT TOP (1) @policy=policy_id,@initial=weekly_initial_score,
      @delta=CASE @event_type
        WHEN 'NO_SHOW' THEN no_show_delta
        WHEN 'LATE_CHECKIN' THEN CASE WHEN @late>30 THEN checkin_over30m_delta WHEN @late>15 THEN checkin_15m_delta ELSE 0 END
        WHEN 'LATE_CHECKOUT' THEN CASE WHEN @late>checkout_interval_min
          THEN CASE WHEN ((@late-1)/checkout_interval_min)*checkout_delta<checkout_cap_delta THEN checkout_cap_delta
                    ELSE ((@late-1)/checkout_interval_min)*checkout_delta END ELSE 0 END
        WHEN 'MISSING_ASSET' THEN missing_item_delta END,
      @reason=CASE @event_type WHEN 'NO_SHOW' THEN 'NO_SHOW' WHEN 'LATE_CHECKIN' THEN 'LATE_CHECKIN'
        WHEN 'LATE_CHECKOUT' THEN 'LATE_CHECKOUT' ELSE 'MISSING_ITEM' END
    FROM dbo.POLICY WHERE effective_from<=@at AND (effective_to IS NULL OR effective_to>@at)
    ORDER BY effective_from DESC,policy_id DESC;
    IF @policy IS NULL THROW 51016, 'No policy effective at the event time.', 1;
    IF @event_type='NO_SHOW' AND NOT EXISTS (
      SELECT 1 FROM dbo.POLICY p JOIN dbo.ATTENDANCE a ON a.attendance_id=@source_id
      JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE p.policy_id=@policy
        AND p.no_show_cutoff_min IS NOT NULL AND a.recorded_at>=DATEADD(MINUTE,p.no_show_cutoff_min,b.start_at))
        THROW 51017, 'No-show cutoff has not passed.', 1;
    IF @delta=0 THROW 51018, 'This event does not qualify for a penalty.', 1;
    DECLARE @week DATE=DATEADD(DAY,-(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,@at)) % 7),CONVERT(DATE,@at));
    SELECT @weekly=weekly_reputation_id FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student AND week_start=@week;
    IF @weekly IS NULL
    BEGIN
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES(@student,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
      SET @weekly=CONVERT(BIGINT,SCOPE_IDENTITY());
    END;
    INSERT dbo.REPUTATION_EVENT(weekly_reputation_id,attendance_id,checkout_id,incident_id,
      policy_id,recorded_by_account_id,event_type,score_delta,occurred_at,reason_code,event_notes)
    VALUES(@weekly,CASE WHEN @source_type='ATTENDANCE' THEN @source_id END,
      CASE WHEN @source_type='CHECKOUT' THEN @source_id END,
      CASE WHEN @source_type='ASSET_INCIDENT' THEN @source_id END,
      @policy,@actor_account_id,@event_type,@delta,@at,@reason,@notes);
  COMMIT;
END;

GO
USE [master]
GO
ALTER DATABASE [StudentAccommodationBookingDB] SET  READ_WRITE 
GO

-- ===== 002_student_booking_rules.sql =====
USE [StudentAccommodationBookingDB];
GO

-- New policy values are applied to existing policies without changing historical events.
IF COL_LENGTH('dbo.POLICY', 'monthly_initial_score') IS NULL
    ALTER TABLE dbo.POLICY ADD monthly_initial_score INT NOT NULL
        CONSTRAINT DF_POLICY_monthly_initial_score DEFAULT (10);
IF COL_LENGTH('dbo.POLICY', 'weekly_booking_limit') IS NULL
    ALTER TABLE dbo.POLICY ADD weekly_booking_limit INT NOT NULL
        CONSTRAINT DF_POLICY_weekly_booking_limit DEFAULT (5);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.POLICY') AND name='CK_POLICY_student_booking_rules')
    ALTER TABLE dbo.POLICY ADD CONSTRAINT CK_POLICY_student_booking_rules
        CHECK (monthly_initial_score >= 0 AND weekly_booking_limit > 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.BOOKING') AND name = 'IX_BOOKING_student_created')
    CREATE INDEX IX_BOOKING_student_created ON dbo.BOOKING(student_id, created_at) INCLUDE (booking_status);
GO

-- Calendar months and weeks use Vietnam time (UTC+7); BOOKING timestamps remain UTC.
CREATE OR ALTER PROCEDURE dbo.usp_BookRoom
    @student_id INT, @room_id INT, @start_at DATETIME2(0), @end_at DATETIME2(0),
    @purpose NVARCHAR(300)=NULL, @booking_id BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @now DATETIME2(0) = SYSUTCDATETIME();
    IF @start_at >= @end_at THROW 51003, 'End time must be after start time.', 1;
    IF @start_at <= @now THROW 51019, 'Booking must start in the future.', 1;
    IF CONVERT(date, DATEADD(HOUR, 7, @start_at)) <> CONVERT(date, DATEADD(HOUR, 7, DATEADD(SECOND, -1, @end_at)))
        THROW 51020, 'Booking must fit within one Vietnam calendar day.', 1;

    DECLARE @localToday DATE = CONVERT(date, DATEADD(HOUR, 7, @now));
    DECLARE @monthStartLocal DATE = DATEFROMPARTS(YEAR(@localToday), MONTH(@localToday), 1);
    DECLARE @monthStartUtc DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @monthStartLocal));
    DECLARE @monthEndUtc DATETIME2(0) = DATEADD(HOUR, -7,
        CONVERT(DATETIME2(0), DATEADD(MONTH, 1, @monthStartLocal)));
    DECLARE @weekStartLocal DATE = DATEADD(DAY,
        -(DATEDIFF(DAY, CONVERT(date, '19000101', 112), @localToday) % 7), @localToday);
    DECLARE @weekStartUtc DATETIME2(0) = DATEADD(HOUR, -7, CONVERT(DATETIME2(0), @weekStartLocal));
    DECLARE @weekEndUtc DATETIME2(0) = DATEADD(DAY, 7, @weekStartUtc);
    DECLARE @initial INT, @threshold INT, @weeklyLimit INT, @monthlyScore INT;
    DECLARE @used BIGINT;

    BEGIN TRANSACTION;
        SELECT TOP (1) @initial=p.monthly_initial_score,
            @threshold=p.booking_block_below, @weeklyLimit=p.weekly_booking_limit
        FROM dbo.POLICY p
        WHERE p.effective_from <= @now AND (p.effective_to IS NULL OR p.effective_to > @now)
        ORDER BY p.effective_from DESC, p.policy_id DESC;
        IF @initial IS NULL THROW 51004, 'No active booking policy.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.STUDENT s WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.ACCOUNT a ON a.account_id=s.account_id
            WHERE s.account_id=@student_id AND s.enrollment_status='ENROLLED' AND a.account_status='ACTIVE')
            THROW 51005, 'Student is not active.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ROOM WHERE room_id=@room_id AND room_status='AVAILABLE')
            THROW 51006, 'Room is unavailable.', 1;

        SELECT @monthlyScore = @initial + COALESCE(SUM(COALESCE(e.score_delta, 0)), 0)
        FROM dbo.WEEKLY_REPUTATION w WITH (UPDLOCK, HOLDLOCK)
        LEFT JOIN dbo.REPUTATION_EVENT e ON e.weekly_reputation_id=w.weekly_reputation_id
            AND e.occurred_at >= @monthStartUtc AND e.occurred_at < @monthEndUtc
        WHERE w.student_id=@student_id;
        IF @monthlyScore <= 0
            THROW 51023, 'Current reputation must be greater than zero to book.', 1;
        IF @monthlyScore < @threshold
            THROW 51007, 'Monthly reputation is below booking threshold.', 1;

        SELECT @used=COUNT_BIG(*)
        FROM dbo.BOOKING WITH (UPDLOCK, HOLDLOCK, INDEX(IX_BOOKING_student_created))
        WHERE student_id=@student_id AND created_at >= @weekStartUtc AND created_at < @weekEndUtc
            AND booking_status NOT IN ('REJECTED', 'CANCELLED');
        IF @used >= @weeklyLimit THROW 51021, 'Weekly booking limit reached.', 1;

        IF EXISTS (SELECT 1 FROM dbo.BOOKING WITH (UPDLOCK, HOLDLOCK, INDEX(IX_BOOKING_room_time))
            WHERE room_id=@room_id AND booking_status IN ('PENDING', 'APPROVED')
                AND start_at < @end_at AND @start_at < end_at)
            THROW 51008, 'Time slot is occupied.', 1;

        INSERT dbo.BOOKING(student_id, room_id, start_at, end_at, booking_status, purpose, created_at)
            VALUES(@student_id, @room_id, @start_at, @end_at, 'APPROVED', @purpose, @now);
        SET @booking_id=CONVERT(BIGINT, SCOPE_IDENTITY());
    COMMIT TRANSACTION;
END;
GO

-- ===== 003_incident_compensation.sql =====
-- Run after 002_student_booking_rules.sql on an existing installation.
USE [StudentAccommodationBookingDB];
GO

-- Existing incidents have no recorded cause. Preserve the old penalty cases as
-- student-caused; all other historical reports default to system-caused.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'fault_source') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD fault_source VARCHAR(20) NOT NULL
        CONSTRAINT DF_ASSET_INCIDENT_fault_source DEFAULT ('SYSTEM');
GO
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_amount') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_amount DECIMAL(18,2) NULL;
GO
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_paid_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_paid_at DATETIME2(0) NULL;
GO

UPDATE ai SET fault_source = 'STUDENT'
FROM dbo.ASSET_INCIDENT ai
WHERE ai.fault_source = 'SYSTEM'
  AND EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT e WHERE e.incident_id = ai.incident_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'CK_ASSET_INCIDENT_fault_source')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_fault_source
        CHECK (fault_source IN ('STUDENT', 'SYSTEM'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'CK_ASSET_INCIDENT_compensation')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_compensation
        CHECK ((compensation_amount IS NULL OR (fault_source = 'STUDENT' AND review_status = 'CONFIRMED' AND compensation_amount > 0))
           AND (compensation_paid_at IS NULL OR compensation_amount IS NOT NULL));
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'IX_ASSET_INCIDENT_unpaid_student')
    CREATE INDEX IX_ASSET_INCIDENT_unpaid_student
        ON dbo.ASSET_INCIDENT (fault_source, review_status, compensation_paid_at, inspection_item_id)
        INCLUDE (compensation_amount, reported_at);
GO

-- DAMAGED now uses the same full-month penalty as MISSING.
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.REPUTATION_EVENT') AND name = 'CK_REPUTATION_EVENT_source')
    ALTER TABLE dbo.REPUTATION_EVENT DROP CONSTRAINT CK_REPUTATION_EVENT_source;
GO
ALTER TABLE dbo.REPUTATION_EVENT ADD CONSTRAINT CK_REPUTATION_EVENT_source CHECK
    (((event_type = 'NO_SHOW' OR event_type = 'LATE_CHECKIN') AND attendance_id IS NOT NULL AND checkout_id IS NULL AND incident_id IS NULL)
      OR (event_type = 'LATE_CHECKOUT' AND attendance_id IS NULL AND checkout_id IS NOT NULL AND incident_id IS NULL)
      OR (event_type IN ('MISSING_ASSET', 'DAMAGED_ASSET') AND attendance_id IS NULL AND checkout_id IS NULL AND incident_id IS NOT NULL)
      OR (event_type = 'MANUAL_ADJUSTMENT' AND attendance_id IS NULL AND checkout_id IS NULL AND incident_id IS NULL AND recorded_by_account_id IS NOT NULL));
GO
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.REPUTATION_EVENT') AND name = 'CK_REPUTATION_EVENT_type')
    ALTER TABLE dbo.REPUTATION_EVENT DROP CONSTRAINT CK_REPUTATION_EVENT_type;
GO
ALTER TABLE dbo.REPUTATION_EVENT ADD CONSTRAINT CK_REPUTATION_EVENT_type
    CHECK (event_type IN ('MANUAL_ADJUSTMENT', 'MISSING_ASSET', 'DAMAGED_ASSET', 'LATE_CHECKOUT', 'NO_SHOW', 'LATE_CHECKIN'));
GO

-- ===== 004_payos_compensation.sql =====
USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
GO

-- Old compensation_paid_at values came from the manual demo confirmation.
-- Only payos_verified_at may release the reputation hold from this version on.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'payos_verified_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD payos_verified_at DATETIME2(0) NULL;
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_note') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_note NVARCHAR(300) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.ASSET_INCIDENT') AND name='CK_ASSET_INCIDENT_vnd_quote')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_vnd_quote
        CHECK (compensation_amount IS NULL OR
              (compensation_amount = FLOOR(compensation_amount)
               AND compensation_amount BETWEEN 1 AND 2000000000));
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID('dbo.ASSET_INCIDENT') AND name='CK_ASSET_INCIDENT_payos_verified')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_payos_verified
        CHECK (payos_verified_at IS NULL OR
              (compensation_paid_at IS NOT NULL AND compensation_amount IS NOT NULL));
GO

IF OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.INCIDENT_PAYMENT_ORDER (
        order_code BIGINT IDENTITY(1000000,1) NOT NULL PRIMARY KEY,
        incident_id BIGINT NOT NULL,
        student_id INT NOT NULL,
        amount BIGINT NOT NULL,
        status VARCHAR(20) NOT NULL,
        payment_link_id VARCHAR(64) NULL,
        checkout_url VARCHAR(500) NULL,
        qr_payload VARCHAR(1000) NULL,
        created_at DATETIME2(0) NOT NULL,
        updated_at DATETIME2(0) NOT NULL,
        paid_at DATETIME2(0) NULL,
        CONSTRAINT FK_INCIDENT_PAYMENT_ORDER_incident FOREIGN KEY (incident_id)
            REFERENCES dbo.ASSET_INCIDENT(incident_id),
        CONSTRAINT FK_INCIDENT_PAYMENT_ORDER_student FOREIGN KEY (student_id)
            REFERENCES dbo.STUDENT(account_id),
        CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_amount CHECK (amount BETWEEN 1 AND 2000000000),
        CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_status CHECK
            (status IN ('CREATING','PENDING','PAID','CANCELLED','EXPIRED','FAILED'))
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER') AND name='IX_INCIDENT_PAYMENT_ORDER_incident')
    CREATE INDEX IX_INCIDENT_PAYMENT_ORDER_incident
        ON dbo.INCIDENT_PAYMENT_ORDER(incident_id, order_code DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER') AND name='UX_INCIDENT_PAYMENT_ORDER_link')
    CREATE UNIQUE INDEX UX_INCIDENT_PAYMENT_ORDER_link
        ON dbo.INCIDENT_PAYMENT_ORDER(payment_link_id)
        WHERE payment_link_id IS NOT NULL;
GO

-- ===== 005_facilities_asset_workflow.sql =====
USE [StudentAccommodationBookingDB];
GO

-- Keep inspected assets for historical records while removing them from active lists.
IF COL_LENGTH('dbo.ROOM_ASSET', 'deleted_at') IS NULL
    ALTER TABLE dbo.ROOM_ASSET ADD deleted_at DATETIME2(0) NULL;
GO

-- An approved incident remains visible on the asset until facilities handles it.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'facility_handled_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD facility_handled_at DATETIME2(0) NULL;
GO

-- Quotes already completed before this change count as facilities handling.
UPDATE dbo.ASSET_INCIDENT
SET facility_handled_at = COALESCE(reviewed_at, reported_at)
WHERE review_status = 'CONFIRMED'
  AND fault_source = 'STUDENT'
  AND compensation_amount IS NOT NULL
  AND facility_handled_at IS NULL;
GO

-- Preserve maintenance work recorded before this change.
UPDATE ai
SET facility_handled_at = work.occurred_at
FROM dbo.ASSET_INCIDENT ai
JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
CROSS APPLY (
    SELECT TOP (1) al.occurred_at
    FROM dbo.AUDIT_LOG al
    WHERE al.target_entity = 'ROOM_ASSET'
      AND al.target_key = CONVERT(varchar(100), ii.asset_id)
      AND al.action_type = 'INCIDENT_MAINTENANCE'
      AND al.occurred_at >= COALESCE(ai.reviewed_at, ai.reported_at)
    ORDER BY al.occurred_at
) work
WHERE ai.review_status = 'CONFIRMED'
  AND ai.fault_source = 'SYSTEM'
  AND ai.facility_handled_at IS NULL;
GO

-- The new UI has four visible states; legacy MISSING assets enter maintenance
-- unless an approved incident still needs handling (shown as incident in the UI).
UPDATE dbo.ROOM_ASSET
SET asset_status = 'MAINTENANCE'
WHERE asset_status = 'MISSING';
GO

UPDATE ra
SET asset_status = 'MAINTENANCE'
FROM dbo.ROOM_ASSET ra
WHERE ra.asset_status = 'ACTIVE'
  AND ra.deleted_at IS NULL
  AND EXISTS (
      SELECT 1
      FROM dbo.INSPECTION_ITEM ii
      JOIN dbo.ASSET_INCIDENT ai ON ai.inspection_item_id = ii.inspection_item_id
      WHERE ii.asset_id = ra.asset_id
        AND ai.review_status = 'CONFIRMED'
        AND ai.facility_handled_at IS NULL
  );
GO

-- ===== 006_attendance_penalty_rules.sql =====
USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
GO

IF COL_LENGTH('dbo.POLICY', 'checkin_20m_delta') IS NULL
    ALTER TABLE dbo.POLICY ADD checkin_20m_delta INT NOT NULL
        CONSTRAINT DF_POLICY_checkin_20m_delta DEFAULT (-2);
GO

-- The policy columns supply the total penalty for each late tier.
UPDATE dbo.POLICY
SET checkin_15m_delta = -1,
    checkin_20m_delta = -2,
    checkin_over30m_delta = -3,
    no_show_delta = -4
WHERE checkin_15m_delta <> -1 OR checkin_20m_delta <> -2
   OR checkin_over30m_delta <> -3 OR no_show_delta <> -4;
GO

-- A check-in within ten minutes is on time. Later check-ins receive one
-- penalty event at their final tier; no-show receives one -4 event.
UPDATE a
SET outcome = 'ON_TIME', late_minutes = 0
FROM dbo.ATTENDANCE a
WHERE a.outcome = 'LATE' AND a.late_minutes <= 10
  AND NOT EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT e WHERE e.attendance_id = a.attendance_id);
GO
CREATE OR ALTER PROCEDURE [dbo].[usp_RecordPenalty]
    @source_type VARCHAR(30), @source_id BIGINT, @actor_account_id INT,
    @manual_delta INT=NULL, @notes NVARCHAR(300)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    DECLARE @student INT,@at DATETIME2(0),@delta INT,@late INT,@policy INT,
      @weekly BIGINT,@event_type VARCHAR(40),@reason VARCHAR(50),@initial INT;
    IF @source_type='ATTENDANCE'
    BEGIN
      SELECT @student=b.student_id,@at=COALESCE(a.actual_checkin_at,a.recorded_at),@late=a.late_minutes,
        @event_type=CASE WHEN a.outcome='NO_SHOW' THEN 'NO_SHOW' ELSE 'LATE_CHECKIN' END
      FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE a.attendance_id=@source_id;
      IF @student IS NULL THROW 51010, 'Attendance not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE attendance_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
      IF NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id
         WHERE a.attendance_id=@source_id AND b.booking_status IN ('APPROVED','COMPLETED'))
        THROW 51012, 'Booking status is not eligible for a penalty.', 1;
    END
    ELSE IF @source_type='CHECKOUT'
    BEGIN
      SELECT @student=b.student_id,@at=c.actual_checkout_at,@late=c.late_minutes,@event_type='LATE_CHECKOUT'
      FROM dbo.CHECKOUT c JOIN dbo.BOOKING b ON b.booking_id=c.booking_id WHERE c.checkout_id=@source_id;
      IF @student IS NULL OR @at IS NULL THROW 51013, 'Completed checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE checkout_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE IF @source_type='ASSET_INCIDENT'
    BEGIN
      SELECT @student=b.student_id,@at=i.reviewed_at,@event_type='MISSING_ASSET'
      FROM dbo.ASSET_INCIDENT i JOIN dbo.INSPECTION_ITEM it ON it.inspection_item_id=i.inspection_item_id
       JOIN dbo.INSPECTION p ON p.inspection_id=it.inspection_id
       JOIN dbo.BOOKING b ON b.booking_id=p.booking_id
      WHERE i.incident_id=@source_id AND p.phase='OUT' AND it.observed_state='MISSING'
        AND i.incident_type='MISSING' AND i.review_status='CONFIRMED' AND i.verified_missing=1;
      IF @student IS NULL THROW 51014, 'Confirmed missing item at checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE THROW 51015, 'Source type must be ATTENDANCE, CHECKOUT or ASSET_INCIDENT.', 1;
    SELECT TOP (1) @policy=policy_id,@initial=weekly_initial_score,
      @delta=CASE @event_type
        WHEN 'NO_SHOW' THEN no_show_delta
        WHEN 'LATE_CHECKIN' THEN CASE WHEN @late>30 THEN checkin_over30m_delta WHEN @late>20 THEN checkin_20m_delta WHEN @late>10 THEN checkin_15m_delta ELSE 0 END
        WHEN 'LATE_CHECKOUT' THEN CASE WHEN @late>=checkout_interval_min
          THEN CASE WHEN (@late/checkout_interval_min)*checkout_delta<checkout_cap_delta THEN checkout_cap_delta
                    ELSE (@late/checkout_interval_min)*checkout_delta END ELSE 0 END
        WHEN 'MISSING_ASSET' THEN missing_item_delta END,
      @reason=CASE @event_type WHEN 'NO_SHOW' THEN 'NO_SHOW' WHEN 'LATE_CHECKIN' THEN 'LATE_CHECKIN'
        WHEN 'LATE_CHECKOUT' THEN 'LATE_CHECKOUT' ELSE 'MISSING_ITEM' END
    FROM dbo.POLICY WHERE effective_from<=@at AND (effective_to IS NULL OR effective_to>@at)
    ORDER BY effective_from DESC,policy_id DESC;
    IF @policy IS NULL THROW 51016, 'No policy effective at the event time.', 1;
    IF @event_type='NO_SHOW' AND NOT EXISTS (
      SELECT 1 FROM dbo.POLICY p JOIN dbo.ATTENDANCE a ON a.attendance_id=@source_id
      JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE p.policy_id=@policy
        AND p.no_show_cutoff_min IS NOT NULL AND a.recorded_at>=DATEADD(MINUTE,p.no_show_cutoff_min,b.start_at))
        THROW 51017, 'No-show cutoff has not passed.', 1;
    IF @delta=0 THROW 51018, 'This event does not qualify for a penalty.', 1;
    DECLARE @week DATE=DATEADD(DAY,-(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,@at)) % 7),CONVERT(DATE,@at));
    SELECT @weekly=weekly_reputation_id FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student AND week_start=@week;
    IF @weekly IS NULL
    BEGIN
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES(@student,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
      SET @weekly=CONVERT(BIGINT,SCOPE_IDENTITY());
    END;
    INSERT dbo.REPUTATION_EVENT(weekly_reputation_id,attendance_id,checkout_id,incident_id,
      policy_id,recorded_by_account_id,event_type,score_delta,occurred_at,reason_code,event_notes)
    VALUES(@weekly,CASE WHEN @source_type='ATTENDANCE' THEN @source_id END,
      CASE WHEN @source_type='CHECKOUT' THEN @source_id END,
      CASE WHEN @source_type='ASSET_INCIDENT' THEN @source_id END,
      @policy,@actor_account_id,@event_type,@delta,@at,@reason,@notes);
  COMMIT;
END;

GO

-- ===== 007_checkout_penalty_rules.sql =====
USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Một sự kiện trừ điểm khi check-out: >10 phút = -1, >20 = -2, >30 = -3.
-- Cập nhật chính sách hiện có; điểm của những sự kiện đã ghi nhận được giữ nguyên.
UPDATE dbo.POLICY
SET checkout_interval_min = 10,
    checkout_delta = -1,
    checkout_cap_delta = -3
WHERE checkout_interval_min <> 10 OR checkout_delta <> -1 OR checkout_cap_delta <> -3;
GO
CREATE OR ALTER PROCEDURE [dbo].[usp_RecordPenalty]
    @source_type VARCHAR(30), @source_id BIGINT, @actor_account_id INT,
    @manual_delta INT=NULL, @notes NVARCHAR(300)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    DECLARE @student INT,@at DATETIME2(0),@delta INT,@late INT,@policy INT,
      @weekly BIGINT,@event_type VARCHAR(40),@reason VARCHAR(50),@initial INT;
    IF @source_type='ATTENDANCE'
    BEGIN
      SELECT @student=b.student_id,@at=COALESCE(a.actual_checkin_at,a.recorded_at),@late=a.late_minutes,
        @event_type=CASE WHEN a.outcome='NO_SHOW' THEN 'NO_SHOW' ELSE 'LATE_CHECKIN' END
      FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE a.attendance_id=@source_id;
      IF @student IS NULL THROW 51010, 'Attendance not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE attendance_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
      IF NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id
         WHERE a.attendance_id=@source_id AND b.booking_status IN ('APPROVED','COMPLETED'))
        THROW 51012, 'Booking status is not eligible for a penalty.', 1;
    END
    ELSE IF @source_type='CHECKOUT'
    BEGIN
      SELECT @student=b.student_id,@at=c.actual_checkout_at,@late=c.late_minutes,@event_type='LATE_CHECKOUT'
      FROM dbo.CHECKOUT c JOIN dbo.BOOKING b ON b.booking_id=c.booking_id WHERE c.checkout_id=@source_id;
      IF @student IS NULL OR @at IS NULL THROW 51013, 'Completed checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE checkout_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE IF @source_type='ASSET_INCIDENT'
    BEGIN
      SELECT @student=b.student_id,@at=i.reviewed_at,@event_type='MISSING_ASSET'
      FROM dbo.ASSET_INCIDENT i JOIN dbo.INSPECTION_ITEM it ON it.inspection_item_id=i.inspection_item_id
       JOIN dbo.INSPECTION p ON p.inspection_id=it.inspection_id
       JOIN dbo.BOOKING b ON b.booking_id=p.booking_id
      WHERE i.incident_id=@source_id AND p.phase='OUT' AND it.observed_state='MISSING'
        AND i.incident_type='MISSING' AND i.review_status='CONFIRMED' AND i.verified_missing=1;
      IF @student IS NULL THROW 51014, 'Confirmed missing item at checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE THROW 51015, 'Source type must be ATTENDANCE, CHECKOUT or ASSET_INCIDENT.', 1;
    SELECT TOP (1) @policy=policy_id,@initial=weekly_initial_score,
      @delta=CASE @event_type
        WHEN 'NO_SHOW' THEN no_show_delta
        WHEN 'LATE_CHECKIN' THEN CASE WHEN @late>30 THEN checkin_over30m_delta WHEN @late>20 THEN checkin_20m_delta WHEN @late>10 THEN checkin_15m_delta ELSE 0 END
        WHEN 'LATE_CHECKOUT' THEN CASE WHEN @late>checkout_interval_min
          THEN CASE WHEN ((@late-1)/checkout_interval_min)*checkout_delta<checkout_cap_delta THEN checkout_cap_delta
                    ELSE ((@late-1)/checkout_interval_min)*checkout_delta END ELSE 0 END
        WHEN 'MISSING_ASSET' THEN missing_item_delta END,
      @reason=CASE @event_type WHEN 'NO_SHOW' THEN 'NO_SHOW' WHEN 'LATE_CHECKIN' THEN 'LATE_CHECKIN'
        WHEN 'LATE_CHECKOUT' THEN 'LATE_CHECKOUT' ELSE 'MISSING_ITEM' END
    FROM dbo.POLICY WHERE effective_from<=@at AND (effective_to IS NULL OR effective_to>@at)
    ORDER BY effective_from DESC,policy_id DESC;
    IF @policy IS NULL THROW 51016, 'No policy effective at the event time.', 1;
    IF @event_type='NO_SHOW' AND NOT EXISTS (
      SELECT 1 FROM dbo.POLICY p JOIN dbo.ATTENDANCE a ON a.attendance_id=@source_id
      JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE p.policy_id=@policy
        AND p.no_show_cutoff_min IS NOT NULL AND a.recorded_at>=DATEADD(MINUTE,p.no_show_cutoff_min,b.start_at))
        THROW 51017, 'No-show cutoff has not passed.', 1;
    IF @delta=0 THROW 51018, 'This event does not qualify for a penalty.', 1;
    DECLARE @week DATE=DATEADD(DAY,-(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,@at)) % 7),CONVERT(DATE,@at));
    SELECT @weekly=weekly_reputation_id FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student AND week_start=@week;
    IF @weekly IS NULL
    BEGIN
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES(@student,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
      SET @weekly=CONVERT(BIGINT,SCOPE_IDENTITY());
    END;
    INSERT dbo.REPUTATION_EVENT(weekly_reputation_id,attendance_id,checkout_id,incident_id,
      policy_id,recorded_by_account_id,event_type,score_delta,occurred_at,reason_code,event_notes)
    VALUES(@weekly,CASE WHEN @source_type='ATTENDANCE' THEN @source_id END,
      CASE WHEN @source_type='CHECKOUT' THEN @source_id END,
      CASE WHEN @source_type='ASSET_INCIDENT' THEN @source_id END,
      @policy,@actor_account_id,@event_type,@delta,@at,@reason,@notes);
  COMMIT;
END;

GO

-- ===== 008_reputation_floor.sql =====
USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Giới hạn điểm uy tín ở 0; sự kiện vi phạm vẫn được lưu khi không còn điểm để trừ.
UPDATE dbo.WEEKLY_REPUTATION
SET current_score = 0, booking_blocked = 0
WHERE current_score < 0;
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_RecordPenalty]
    @source_type VARCHAR(30), @source_id BIGINT, @actor_account_id INT,
    @manual_delta INT=NULL, @notes NVARCHAR(300)=NULL,
    @month_start DATETIME2(0)=NULL, @month_end DATETIME2(0)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    DECLARE @student INT,@at DATETIME2(0),@delta INT,@late INT,@policy INT,
      @weekly BIGINT,@event_type VARCHAR(40),@reason VARCHAR(50),@initial INT,
      @monthlyInitial INT,@currentScore INT;
    IF @source_type='ATTENDANCE'
    BEGIN
      SELECT @student=b.student_id,@at=COALESCE(a.actual_checkin_at,a.recorded_at),@late=a.late_minutes,
        @event_type=CASE WHEN a.outcome='NO_SHOW' THEN 'NO_SHOW' ELSE 'LATE_CHECKIN' END
      FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE a.attendance_id=@source_id;
      IF @student IS NULL THROW 51010, 'Attendance not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE attendance_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
      IF NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id
         WHERE a.attendance_id=@source_id AND b.booking_status IN ('APPROVED','COMPLETED'))
        THROW 51012, 'Booking status is not eligible for a penalty.', 1;
    END
    ELSE IF @source_type='CHECKOUT'
    BEGIN
      SELECT @student=b.student_id,@at=c.actual_checkout_at,@late=c.late_minutes,@event_type='LATE_CHECKOUT'
      FROM dbo.CHECKOUT c JOIN dbo.BOOKING b ON b.booking_id=c.booking_id WHERE c.checkout_id=@source_id;
      IF @student IS NULL OR @at IS NULL THROW 51013, 'Completed checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE checkout_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE IF @source_type='ASSET_INCIDENT'
    BEGIN
      SELECT @student=b.student_id,@at=i.reviewed_at,@event_type='MISSING_ASSET'
      FROM dbo.ASSET_INCIDENT i JOIN dbo.INSPECTION_ITEM it ON it.inspection_item_id=i.inspection_item_id
       JOIN dbo.INSPECTION p ON p.inspection_id=it.inspection_id
       JOIN dbo.BOOKING b ON b.booking_id=p.booking_id
      WHERE i.incident_id=@source_id AND p.phase='OUT' AND it.observed_state='MISSING'
        AND i.incident_type='MISSING' AND i.review_status='CONFIRMED' AND i.verified_missing=1;
      IF @student IS NULL THROW 51014, 'Confirmed missing item at checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE THROW 51015, 'Source type must be ATTENDANCE, CHECKOUT or ASSET_INCIDENT.', 1;
    SELECT TOP (1) @policy=policy_id,@initial=weekly_initial_score,@monthlyInitial=monthly_initial_score,
      @delta=CASE @event_type
        WHEN 'NO_SHOW' THEN no_show_delta
        WHEN 'LATE_CHECKIN' THEN CASE WHEN @late>30 THEN checkin_over30m_delta WHEN @late>20 THEN checkin_20m_delta WHEN @late>10 THEN checkin_15m_delta ELSE 0 END
        WHEN 'LATE_CHECKOUT' THEN CASE WHEN @late>checkout_interval_min
          THEN CASE WHEN ((@late-1)/checkout_interval_min)*checkout_delta<checkout_cap_delta THEN checkout_cap_delta
                    ELSE ((@late-1)/checkout_interval_min)*checkout_delta END ELSE 0 END
        WHEN 'MISSING_ASSET' THEN missing_item_delta END,
      @reason=CASE @event_type WHEN 'NO_SHOW' THEN 'NO_SHOW' WHEN 'LATE_CHECKIN' THEN 'LATE_CHECKIN'
        WHEN 'LATE_CHECKOUT' THEN 'LATE_CHECKOUT' ELSE 'MISSING_ITEM' END
    FROM dbo.POLICY WHERE effective_from<=@at AND (effective_to IS NULL OR effective_to>@at)
    ORDER BY effective_from DESC,policy_id DESC;
    IF @policy IS NULL THROW 51016, 'No policy effective at the event time.', 1;
    IF @event_type='NO_SHOW' AND NOT EXISTS (
      SELECT 1 FROM dbo.POLICY p JOIN dbo.ATTENDANCE a ON a.attendance_id=@source_id
      JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE p.policy_id=@policy
        AND p.no_show_cutoff_min IS NOT NULL AND a.recorded_at>=DATEADD(MINUTE,p.no_show_cutoff_min,b.start_at))
        THROW 51017, 'No-show cutoff has not passed.', 1;
    IF @delta=0 THROW 51018, 'This event does not qualify for a penalty.', 1;
    IF @month_start IS NULL OR @month_end IS NULL
    BEGIN
      -- Fallback for direct SQL callers. Application calls pass machine-local month bounds.
      DECLARE @localAt DATETIME2(0)=DATEADD(HOUR,7,@at);
      DECLARE @localMonth DATE=DATEFROMPARTS(YEAR(@localAt),MONTH(@localAt),1);
      SET @month_start=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@localMonth));
      SET @month_end=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),DATEADD(MONTH,1,@localMonth)));
    END;
    IF NOT EXISTS (SELECT 1 FROM dbo.STUDENT WITH (UPDLOCK,HOLDLOCK) WHERE account_id=@student)
      THROW 51010, 'Student not found.', 1;
    SELECT @currentScore=@monthlyInitial+COALESCE(SUM(e.score_delta),0)
    FROM dbo.REPUTATION_EVENT e
    JOIN dbo.WEEKLY_REPUTATION wr ON wr.weekly_reputation_id=e.weekly_reputation_id
    WHERE wr.student_id=@student AND e.occurred_at>=@month_start AND e.occurred_at<@month_end;
    IF @currentScore<=0 SET @delta=0;
    ELSE IF @delta < -@currentScore SET @delta=-@currentScore;
    DECLARE @week DATE=DATEADD(DAY,-(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,@at)) % 7),CONVERT(DATE,@at));
    SELECT @weekly=weekly_reputation_id FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student AND week_start=@week;
    IF @weekly IS NULL
    BEGIN
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES(@student,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
      SET @weekly=CONVERT(BIGINT,SCOPE_IDENTITY());
    END;
    INSERT dbo.REPUTATION_EVENT(weekly_reputation_id,attendance_id,checkout_id,incident_id,
      policy_id,recorded_by_account_id,event_type,score_delta,occurred_at,reason_code,event_notes)
    VALUES(@weekly,CASE WHEN @source_type='ATTENDANCE' THEN @source_id END,
      CASE WHEN @source_type='CHECKOUT' THEN @source_id END,
      CASE WHEN @source_type='ASSET_INCIDENT' THEN @source_id END,
      @policy,@actor_account_id,@event_type,@delta,@at,@reason,@notes);
  COMMIT;
END;

GO

-- ===== 009_payos_unique_order_codes.sql =====
USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
GO

-- The local identity is only an internal row ID. A separate, unpredictable
-- order code prevents a reset database from reusing a paid payOS order code.
IF COL_LENGTH('dbo.INCIDENT_PAYMENT_ORDER', 'payos_order_code') IS NULL
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ADD payos_order_code BIGINT NULL;
GO

UPDATE dbo.INCIDENT_PAYMENT_ORDER
SET payos_order_code = order_code
WHERE payos_order_code IS NULL;
GO

IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'payos_order_code' AND is_nullable = 1
)
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ALTER COLUMN payos_order_code BIGINT NOT NULL;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'UX_INCIDENT_PAYMENT_ORDER_payos_code'
)
    CREATE UNIQUE INDEX UX_INCIDENT_PAYMENT_ORDER_payos_code
        ON dbo.INCIDENT_PAYMENT_ORDER(payos_order_code);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.INCIDENT_PAYMENT_ORDER')
      AND name = 'CK_INCIDENT_PAYMENT_ORDER_payos_code'
)
    ALTER TABLE dbo.INCIDENT_PAYMENT_ORDER ADD CONSTRAINT CK_INCIDENT_PAYMENT_ORDER_payos_code
        CHECK (payos_order_code BETWEEN 1 AND 9007199254740991);
GO

-- ===== Fresh reputation baseline =====
USE [StudentAccommodationBookingDB];
GO
UPDATE dbo.POLICY SET weekly_initial_score = 10, monthly_initial_score = 10;
GO
DECLARE @today date = CONVERT(date, DATEADD(hour, 7, SYSUTCDATETIME()));
DECLARE @monday date = DATEADD(day, -(DATEDIFF(day, CONVERT(date, '19000101', 112), @today) % 7), @today);
INSERT dbo.WEEKLY_REPUTATION (student_id, week_start, opening_score, current_score, booking_blocked)
SELECT s.account_id, @monday, 10, 10, 0 FROM dbo.STUDENT AS s;
GO
IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT) THROW 51090, 'Seeded deduction history was not cleared.', 1;
IF EXISTS (SELECT 1 FROM dbo.WEEKLY_REPUTATION WHERE opening_score <> 10 OR current_score <> 10 OR booking_blocked <> 0) THROW 51091, 'Initial student scores must be 10.', 1;
IF EXISTS (SELECT 1 FROM dbo.STUDENT s LEFT JOIN dbo.WEEKLY_REPUTATION w ON w.student_id = s.account_id WHERE w.weekly_reputation_id IS NULL) THROW 51092, 'A student has no initial score.', 1;
GO
