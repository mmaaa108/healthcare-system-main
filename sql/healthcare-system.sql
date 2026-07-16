-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: 23 مارس 2026 الساعة 16:42
-- إصدار الخادم: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `healthcare-system`
--

DELIMITER $$
--
-- الإجراءات
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `GetNextPatient` ()   BEGIN
    SELECT * FROM v_patient_queue LIMIT 1;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `GetQueuePosition` (IN `p_user_id` INT)   BEGIN
    SELECT COUNT(*) + 1 as position
    FROM patients p1
    JOIN patients p2 ON p2.user_id = p_user_id AND p2.status = 'waiting'
    WHERE p1.status = 'waiting'
    AND (p1.priority < p2.priority 
         OR (p1.priority = p2.priority AND p1.created_at < p2.created_at));
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `UpdatePatientStatus` (IN `p_patient_id` INT, IN `p_new_status` VARCHAR(50))   BEGIN
    UPDATE patients 
    SET status = p_new_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_patient_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- بنية الجدول `appointments`
--

CREATE TABLE `appointments` (
  `id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `doctor_id` int(11) DEFAULT NULL,
  `appointment_date` date NOT NULL,
  `appointment_time` time NOT NULL,
  `status` enum('scheduled','completed','cancelled','no_show') DEFAULT 'scheduled',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `dispensed_medications`
--

CREATE TABLE `dispensed_medications` (
  `id` int(11) NOT NULL,
  `prescription_id` int(11) NOT NULL,
  `medication_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `dosage_times_per_day` int(11) NOT NULL,
  `dosage_instructions` text DEFAULT NULL,
  `dispensed_by` int(11) NOT NULL COMMENT 'Pharmacist user_id',
  `dispensed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `dispensed_medications`
--

INSERT INTO `dispensed_medications` (`id`, `prescription_id`, `medication_id`, `quantity`, `dosage_times_per_day`, `dosage_instructions`, `dispensed_by`, `dispensed_at`) VALUES
(1, 6, 1, 3, 3, 'after meals', 8, '2026-01-10 20:04:22'),
(2, 7, 11, 2, 3, 'after meals', 8, '2026-01-13 13:58:51'),
(3, 8, 1, 1, 3, 'بعد الوجبات', 8, '2026-03-18 21:36:13'),
(4, 9, 4, 1, 3, 'بعد الوجبات', 8, '2026-03-19 10:02:48'),
(5, 10, 14, 1, 3, 'مرتين في اليوم ', 8, '2026-03-19 10:24:15'),
(6, 11, 14, 1, 3, 'مرتين باليوم', 8, '2026-03-19 10:42:07'),
(7, 12, 16, 1, 3, '', 8, '2026-03-19 13:46:21');

--
-- القوادح `dispensed_medications`
--
DELIMITER $$
CREATE TRIGGER `after_medication_dispensed` AFTER INSERT ON `dispensed_medications` FOR EACH ROW BEGIN
    UPDATE medications
    SET quantity_in_stock = quantity_in_stock - NEW.quantity
    WHERE id = NEW.medication_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- بنية الجدول `doctors`
--

CREATE TABLE `doctors` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `specialization` varchar(100) NOT NULL,
  `years_experience` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `previous_work` text DEFAULT NULL,
  `previous_institution` varchar(200) DEFAULT NULL,
  `certificates_path` varchar(255) DEFAULT NULL,
  `is_approved` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `medications`
--

CREATE TABLE `medications` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `category` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `quantity_in_stock` int(11) DEFAULT 0,
  `unit_price` decimal(10,2) DEFAULT NULL,
  `alternative_medications` text DEFAULT NULL COMMENT 'Comma-separated list of alternative medication IDs',
  `requires_prescription` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `medications`
--

INSERT INTO `medications` (`id`, `name`, `category`, `description`, `quantity_in_stock`, `unit_price`, `alternative_medications`, `requires_prescription`, `created_at`, `updated_at`) VALUES
(1, 'Paracetamol 500mg', 'Pain Relief', NULL, 492, 2.50, '2,3', 1, '2026-01-01 15:37:28', '2026-03-18 21:36:13'),
(2, 'Ibuprofen 200mg', 'Pain Relief', NULL, 400, 3.00, '1,3', 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(3, 'Aspirin 100mg', 'Pain Relief', NULL, 300, 2.00, '1,2', 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(4, 'Amoxicillin 500mg', 'Antibiotic', NULL, 248, 5.50, '5', 1, '2026-01-01 15:37:28', '2026-03-19 10:02:48'),
(5, 'Azithromycin 250mg', 'Antibiotic', NULL, 200, 8.00, '4', 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(6, 'Omeprazole 20mg', 'Gastric', NULL, 350, 4.50, NULL, 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(7, 'Metformin 500mg', 'Diabetes', NULL, 400, 3.50, NULL, 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(8, 'Atenolol 50mg', 'Hypertension', NULL, 300, 4.00, NULL, 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(9, 'Salbutamol Inhaler', 'Respiratory', NULL, 150, 12.00, NULL, 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(10, 'Cetirizine 10mg', 'Allergy', NULL, 500, 2.50, NULL, 1, '2026-01-01 15:37:28', '2026-01-01 15:37:28'),
(11, 'Acamole', 'Antibiotic', '', 44, 10.00, NULL, 1, '2026-01-05 14:55:51', '2026-01-13 13:58:51'),
(13, 'sevex', 'Diabetes', '', 0, 20.00, NULL, 1, '2026-01-09 14:28:54', '2026-01-09 14:29:30'),
(14, 'Acamoly', 'Pain Relief', '', -1, 10.00, NULL, 1, '2026-03-19 10:12:42', '2026-03-19 10:42:07'),
(16, 'practamoley', 'Antibiotic', '', 0, 10.00, NULL, 1, '2026-03-19 13:42:29', '2026-03-19 13:46:21');

-- --------------------------------------------------------

--
-- بنية الجدول `medication_consumption_log`
--

CREATE TABLE `medication_consumption_log` (
  `id` int(11) NOT NULL,
  `medication_id` int(11) NOT NULL,
  `quantity_consumed` int(11) NOT NULL,
  `consumed_by` int(11) NOT NULL COMMENT 'Pharmacist user_id',
  `prescription_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `medication_consumption_log`
--

INSERT INTO `medication_consumption_log` (`id`, `medication_id`, `quantity_consumed`, `consumed_by`, `prescription_id`, `created_at`) VALUES
(1, 11, 2, 8, 5, '2026-01-09 14:27:53');

--
-- القوادح `medication_consumption_log`
--
DELIMITER $$
CREATE TRIGGER `before_medication_consumption` BEFORE INSERT ON `medication_consumption_log` FOR EACH ROW BEGIN
    DECLARE current_stock INT;
    
    SELECT quantity_in_stock INTO current_stock 
    FROM medications 
    WHERE id = NEW.medication_id;
    
    IF current_stock < NEW.quantity_consumed THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Insufficient stock for consumption';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- بنية الجدول `patients`
--

CREATE TABLE `patients` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `is_chronic` tinyint(1) DEFAULT 0,
  `other_diseases` text DEFAULT NULL,
  `current_conditions` text NOT NULL,
  `is_pregnant` tinyint(1) DEFAULT 0,
  `is_critical` tinyint(1) DEFAULT 0,
  `priority` int(11) NOT NULL CHECK (`priority` between 1 and 5),
  `suggested_department` varchar(100) DEFAULT NULL,
  `suggested_doctor` varchar(100) DEFAULT NULL,
  `status` enum('waiting','in_consultation','completed','cancelled') DEFAULT 'waiting',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `patients`
--

INSERT INTO `patients` (`id`, `user_id`, `is_chronic`, `other_diseases`, `current_conditions`, `is_pregnant`, `is_critical`, `priority`, `suggested_department`, `suggested_doctor`, `status`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 'Diabetes', ' I severe from my backache.', 0, 1, 3, 'Internal Medicine', 'Dr. Mohammed Ali', 'completed', '2026-01-02 18:51:25', '2026-01-02 19:04:12'),
(2, 6, 1, 'Asthma', 'i severe from my teeth', 0, 1, 3, 'General Practice', 'Dr. Sara Youssef', 'completed', '2026-01-03 14:49:03', '2026-01-03 14:52:58'),
(3, 6, 1, 'Hypertension', ' i critical from my head', 0, 1, 3, 'Internal Medicine', 'Dr. Mohammed Ali', 'completed', '2026-01-03 14:57:56', '2026-01-03 15:24:33'),
(4, 6, 0, '', 'headache', 0, 0, 5, 'General Practice', 'Dr. Sara Youssef', 'completed', '2026-01-05 13:57:01', '2026-01-05 14:03:24'),
(5, 6, 0, 'Asthma', 'stomache', 0, 0, 5, 'General Practice', 'Dr. Sara Youssef', 'completed', '2026-01-09 14:22:26', '2026-01-09 14:23:17'),
(6, 6, 0, '', 'i severe from flue', 0, 1, 3, 'General Practice', 'Dr. Sara Youssef', 'completed', '2026-01-10 19:58:51', '2026-01-10 19:59:41'),
(7, 6, 0, 'Hypertension', ' i critical of my teeth\r\n', 0, 1, 3, 'Internal Medicine', 'Dr. Mohammed Ali', 'completed', '2026-01-13 13:56:43', '2026-01-13 13:57:24'),
(8, 6, 0, 'التقيؤ المستمر', 'اعاني من التقيؤ المستمر منذ يومين و الم في البطن شديد', 0, 0, 5, 'General Practice', 'Dr. Sara Youssef', 'completed', '2026-03-18 21:29:05', '2026-03-18 21:34:21'),
(9, 6, 1, '  اعاني من مرض السكري و الضغط', 'اعاني من الرشح و الزكام و الصداع و التقيؤ و السخونة بشكل حرج و اعاني من ذلك في 10 ايام', 0, 0, 5, 'General Practice', 'Pending Assignment', 'completed', '2026-03-19 09:51:16', '2026-03-19 10:00:27'),
(10, 6, 1, 'الربو', 'صعوبة في التنفس ', 0, 0, 4, 'General Practice', 'Pending Assignment', 'completed', '2026-03-19 10:13:47', '2026-03-19 10:22:58'),
(11, 6, 1, 'ضغط', 'صداع منذ 5 ايام', 0, 0, 4, 'General Practice', 'Pending Assignment', 'completed', '2026-03-19 10:36:36', '2026-03-19 10:38:23'),
(12, 6, 1, 'ضغط', 'انفلونزا ', 0, 0, 4, 'General Practice', 'Pending Assignment', 'completed', '2026-03-19 13:43:44', '2026-03-19 13:44:27');

-- --------------------------------------------------------

--
-- بنية الجدول `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `prescription_id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` enum('cash','bank','palPay','jawalPay') NOT NULL,
  `institution_type` enum('charity','government','private') NOT NULL,
  `transaction_id` varchar(100) DEFAULT NULL,
  `status` enum('pending','completed','failed') DEFAULT 'pending',
  `paid_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `payments`
--

INSERT INTO `payments` (`id`, `prescription_id`, `patient_id`, `amount`, `payment_method`, `institution_type`, `transaction_id`, `status`, `paid_at`) VALUES
(1, 1, 1, 50.00, 'cash', 'private', NULL, 'completed', '2026-01-02 19:08:33'),
(2, 2, 2, 19.97, 'cash', 'government', NULL, 'completed', '2026-01-03 14:55:34'),
(3, 3, 3, 50.00, 'palPay', 'government', NULL, 'completed', '2026-01-03 15:25:47'),
(4, 4, 4, 10.00, 'cash', 'government', NULL, 'completed', '2026-01-05 15:00:56'),
(5, 5, 5, 20.00, 'cash', 'government', NULL, 'completed', '2026-01-09 14:27:54'),
(6, 6, 6, 7.50, 'cash', 'government', NULL, 'completed', '2026-01-10 20:04:22'),
(7, 7, 7, 20.00, 'cash', 'government', NULL, 'completed', '2026-01-13 13:58:51'),
(8, 8, 8, 2.50, 'cash', 'government', NULL, 'completed', '2026-03-18 21:36:13'),
(9, 9, 9, 0.00, 'cash', 'charity', NULL, 'completed', '2026-03-19 10:02:48'),
(10, 10, 10, 10.00, 'cash', 'government', NULL, 'completed', '2026-03-19 10:24:15'),
(11, 11, 11, 10.00, 'cash', 'private', NULL, 'completed', '2026-03-19 10:42:07'),
(12, 12, 12, 10.00, 'cash', 'government', NULL, 'completed', '2026-03-19 13:46:21');

-- --------------------------------------------------------

--
-- بنية الجدول `pharmacists`
--

CREATE TABLE `pharmacists` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `years_experience` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `previous_work` text DEFAULT NULL,
  `previous_institution` varchar(200) DEFAULT NULL,
  `certificates_path` varchar(255) DEFAULT NULL,
  `is_approved` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `pharmacist_purchases`
--

CREATE TABLE `pharmacist_purchases` (
  `id` int(11) NOT NULL,
  `pharmacist_id` int(11) NOT NULL,
  `medication_name` varchar(200) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  `purchase_date` date NOT NULL,
  `purchase_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- بنية الجدول `prescriptions`
--

CREATE TABLE `prescriptions` (
  `id` int(11) NOT NULL,
  `patient_id` int(11) NOT NULL,
  `doctor_id` int(11) NOT NULL,
  `medication` text NOT NULL,
  `notes` text DEFAULT NULL,
  `consultation_duration` int(11) NOT NULL COMMENT 'Duration in minutes',
  `status` enum('pending','dispensed','completed') DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `prescriptions`
--

INSERT INTO `prescriptions` (`id`, `patient_id`, `doctor_id`, `medication`, `notes`, `consultation_duration`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 5, 'drink water', '', 15, 'completed', '2026-01-02 19:04:12', '2026-01-02 19:08:33'),
(2, 2, 7, 'Acamole', '', 15, 'completed', '2026-01-03 14:52:58', '2026-01-03 14:55:34'),
(3, 3, 7, 'Acamole', '', 15, 'completed', '2026-01-03 15:24:33', '2026-01-03 15:25:47'),
(4, 4, 7, 'Acamole', '', 15, 'completed', '2026-01-05 14:03:24', '2026-01-05 15:00:56'),
(5, 5, 7, 'Acamole', '', 15, 'completed', '2026-01-09 14:23:17', '2026-01-09 14:27:54'),
(6, 6, 7, 'paractamole', '', 15, 'completed', '2026-01-10 19:59:41', '2026-01-10 20:04:22'),
(7, 7, 7, 'Acamole', '', 15, 'completed', '2026-01-13 13:57:24', '2026-01-13 13:58:51'),
(8, 8, 7, 'اكامول ', '30مل', 15, 'completed', '2026-03-18 21:34:21', '2026-03-18 21:36:13'),
(9, 9, 7, 'sevex', '3 جرعات باليوم ', 15, 'completed', '2026-03-19 10:00:27', '2026-03-19 10:02:48'),
(10, 10, 7, 'acamoly', '2 في اليوم - 3 علب دواء\r\n', 15, 'completed', '2026-03-19 10:22:58', '2026-03-19 10:24:15'),
(11, 11, 7, 'acamoly', 'التزم بالدواء مرتين باليوم', 15, 'completed', '2026-03-19 10:38:23', '2026-03-19 10:42:07'),
(12, 12, 7, 'براكتامولي', '2 في اليوم', 15, 'completed', '2026-03-19 13:44:27', '2026-03-19 13:46:21');

-- --------------------------------------------------------

--
-- بنية الجدول `system_logs`
--

CREATE TABLE `system_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `system_logs`
--

INSERT INTO `system_logs` (`id`, `user_id`, `action`, `description`, `ip_address`, `created_at`) VALUES
(1, 1, 'REGISTRATION_SUCCESS', 'New user registered: doctor', '::1', '2026-01-02 17:52:51'),
(2, 1, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:25:26'),
(3, 2, 'REGISTRATION_SUCCESS', 'New user registered: patient', '::1', '2026-01-02 18:34:25'),
(4, 2, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:40:59'),
(5, 3, 'REGISTRATION_SUCCESS', 'New user registered: doctor', '::1', '2026-01-02 18:42:03'),
(6, 3, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:42:39'),
(7, 4, 'REGISTRATION_SUCCESS', 'New user registered: pharmacist', '::1', '2026-01-02 18:43:18'),
(8, 4, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:43:30'),
(9, 4, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-02 18:43:52'),
(10, 4, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:43:55'),
(11, 2, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-02 18:45:11'),
(12, 2, 'APPOINTMENT_CREATED', 'Priority: 3, Department: Internal Medicine', '::1', '2026-01-02 18:51:25'),
(13, 2, 'LOGOUT', 'User logged out', '::1', '2026-01-02 18:59:04'),
(14, 5, 'REGISTRATION_SUCCESS', 'New user registered: doctor', '::1', '2026-01-02 19:00:47'),
(15, 5, 'LOGOUT', 'User logged out', '::1', '2026-01-02 19:04:25'),
(16, 4, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-02 19:04:41'),
(17, 6, 'REGISTRATION_SUCCESS', 'New user registered: patient', '::1', '2026-01-03 14:48:02'),
(18, 6, 'APPOINTMENT_CREATED', 'Priority: 3, Department: General Practice', '::1', '2026-01-03 14:49:03'),
(19, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-03 14:50:55'),
(20, 7, 'REGISTRATION_SUCCESS', 'New user registered: doctor', '::1', '2026-01-03 14:52:08'),
(21, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-03 14:53:03'),
(22, 8, 'REGISTRATION_SUCCESS', 'New user registered: pharmacist', '::1', '2026-01-03 14:54:25'),
(23, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-03 14:56:39'),
(24, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-03 14:56:53'),
(25, 6, 'APPOINTMENT_CREATED', 'Priority: 3, Department: Internal Medicine', '::1', '2026-01-03 14:57:56'),
(26, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-03 14:58:16'),
(27, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-03 14:58:29'),
(28, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-03 15:19:16'),
(29, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-03 15:24:12'),
(30, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-03 15:24:39'),
(31, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-03 15:24:57'),
(32, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 13:55:31'),
(33, 6, 'APPOINTMENT_CREATED', 'Priority: 5, Department: General Practice', '::1', '2026-01-05 13:57:01'),
(34, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:00:17'),
(35, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:00:33'),
(36, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:03:26'),
(37, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:03:48'),
(38, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:13:28'),
(39, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:13:44'),
(40, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:15:47'),
(41, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:16:03'),
(42, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:41:55'),
(43, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:42:13'),
(44, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:57:34'),
(45, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:58:02'),
(46, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 14:58:45'),
(47, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-05 14:59:18'),
(48, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-05 15:09:21'),
(49, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-09 14:14:59'),
(50, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-09 14:21:24'),
(51, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-09 14:21:38'),
(52, 6, 'APPOINTMENT_CREATED', 'Priority: 5, Department: General Practice', '::1', '2026-01-09 14:22:26'),
(53, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-09 14:22:36'),
(54, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-09 14:22:50'),
(55, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-09 14:23:21'),
(56, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-09 14:23:38'),
(57, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-10 19:57:11'),
(58, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-10 19:57:32'),
(59, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-10 19:57:51'),
(60, 6, 'APPOINTMENT_CREATED', 'Priority: 3, Department: General Practice', '::1', '2026-01-10 19:58:51'),
(61, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-10 19:59:04'),
(62, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-10 19:59:17'),
(63, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-10 19:59:44'),
(64, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-10 20:00:00'),
(65, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-10 20:13:45'),
(66, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-10 20:14:35'),
(67, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-13 13:17:09'),
(68, 8, 'LOGOUT', 'User logged out', '::1', '2026-01-13 13:55:47'),
(69, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-13 13:56:01'),
(70, 6, 'APPOINTMENT_CREATED', 'Priority: 3, Department: Internal Medicine', '::1', '2026-01-13 13:56:43'),
(71, 6, 'LOGOUT', 'User logged out', '::1', '2026-01-13 13:56:50'),
(72, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-13 13:57:03'),
(73, 7, 'LOGOUT', 'User logged out', '::1', '2026-01-13 13:57:29'),
(74, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-01-13 13:57:49'),
(75, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:10:24'),
(76, 8, 'LOGOUT', 'User logged out', '::1', '2026-03-18 21:12:43'),
(77, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:13:03'),
(78, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-18 21:13:34'),
(79, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:13:45'),
(80, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-18 21:17:33'),
(81, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:26:15'),
(82, 6, 'APPOINTMENT_CREATED', 'Priority: 5, Department: General Practice', '::1', '2026-03-18 21:29:05'),
(83, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-18 21:29:39'),
(84, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:29:55'),
(85, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-18 21:34:28'),
(86, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-18 21:35:16'),
(87, 8, 'LOGOUT', 'User logged out', '::1', '2026-03-19 09:47:43'),
(88, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 09:48:21'),
(89, 6, 'APPOINTMENT_CREATED', 'Priority: 5, Department: General Practice', '::1', '2026-03-19 09:51:16'),
(90, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-19 09:52:05'),
(91, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 09:52:23'),
(92, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:00:37'),
(93, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:00:50'),
(94, 8, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:12:56'),
(95, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:13:06'),
(96, 6, 'APPOINTMENT_CREATED', 'Priority: 4, Department: General Practice', '::1', '2026-03-19 10:13:47'),
(97, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:21:30'),
(98, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:21:48'),
(99, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:23:12'),
(100, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:23:23'),
(101, 8, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:35:37'),
(102, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:35:49'),
(103, 6, 'APPOINTMENT_CREATED', 'Priority: 4, Department: General Practice', '::1', '2026-03-19 10:36:36'),
(104, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:37:14'),
(105, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:37:29'),
(106, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-19 10:38:27'),
(107, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 10:38:40'),
(108, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 13:13:46'),
(109, 8, 'LOGOUT', 'User logged out', '::1', '2026-03-19 13:42:56'),
(110, 6, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 13:43:07'),
(111, 6, 'APPOINTMENT_CREATED', 'Priority: 4, Department: General Practice', '::1', '2026-03-19 13:43:44'),
(112, 6, 'LOGOUT', 'User logged out', '::1', '2026-03-19 13:43:58'),
(113, 7, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 13:44:09'),
(114, 7, 'LOGOUT', 'User logged out', '::1', '2026-03-19 13:44:31'),
(115, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-19 13:44:42'),
(116, 8, 'LOGIN_SUCCESS', 'User logged in successfully', '::1', '2026-03-23 15:33:55');

-- --------------------------------------------------------

--
-- بنية الجدول `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `national_id` varchar(20) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `gender` enum('male','female') NOT NULL,
  `age` int(11) NOT NULL,
  `user_type` enum('patient','doctor','pharmacist') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- إرجاع أو استيراد بيانات الجدول `users`
--

INSERT INTO `users` (`id`, `national_id`, `password`, `full_name`, `gender`, `age`, `user_type`, `created_at`, `updated_at`) VALUES
(1, '12222', '$2y$10$bWEiG4/zgaKkpVLmKzEEgeK8l9aF38srJWMV7T73Mr8sv6y7auhrm', 'محمود الخضري', 'male', 22, 'doctor', '2026-01-02 17:52:51', '2026-01-02 17:52:51'),
(2, '222222222', '$2y$10$NzAe9GMmfhsPlLwu4EXww./M46xzkky64oNVL8s/utOdZ0URxAOSm', 'محمد', 'male', 22, 'patient', '2026-01-02 18:34:25', '2026-01-02 18:34:25'),
(3, '111111111', '$2y$10$TXJSnaviUmj7wtIMt8MARumDMyuIbJhY5F2kbGi5uclT97m/TzByO', 'احمد', 'male', 50, 'doctor', '2026-01-02 18:42:03', '2026-01-02 18:42:03'),
(4, '444444444', '$2y$10$8.VtL40uIfn68Ey/6E/ZdOb3B4B9tGDu4Zsgb6MW.0sYWkuq./C/i', 'مرام', 'female', 30, 'pharmacist', '2026-01-02 18:43:18', '2026-01-02 18:43:18'),
(5, '333333333', '$2y$10$FmPIveiUPDFFg3ZDi6Naze16C.Umkuo6iF8Q6tx5hmCgsR1saMTQC', 'سامي', 'male', 50, 'doctor', '2026-01-02 19:00:47', '2026-01-02 19:00:47'),
(6, '123456789', '$2y$10$ux4/e6zCoSdwRgY9xql2G.d7BoJySsMBjXXf/vg9A2K86GKwa18nK', 'محمود الخضري', 'male', 22, 'patient', '2026-01-03 14:48:02', '2026-01-03 14:48:02'),
(7, '987654321', '$2y$10$Vt9Mk6CNZyf3GMxlW8u/eOarwtm8Sj8JRdOoiyy8234rJUGp3Hn7q', 'احمد سعيد', 'male', 50, 'doctor', '2026-01-03 14:52:08', '2026-01-03 14:52:08'),
(8, '123459876', '$2y$10$khGLICzJrIoKQ8nbBPKnaeBjOySXMygBNXXMIPxTf0.xq9gQ2nHPG', 'مريم كريم', 'male', 30, 'pharmacist', '2026-01-03 14:54:25', '2026-01-03 14:54:25');

--
-- القوادح `users`
--
DELIMITER $$
CREATE TRIGGER `after_user_login` AFTER UPDATE ON `users` FOR EACH ROW BEGIN
    IF NEW.updated_at > OLD.updated_at THEN
        INSERT INTO system_logs (user_id, action, description)
        VALUES (NEW.id, 'LOGIN', CONCAT('User ', NEW.full_name, ' logged in'));
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_doctor_statistics`
-- (See below for the actual view)
--
CREATE TABLE `v_doctor_statistics` (
`doctor_id` int(11)
,`doctor_name` varchar(100)
,`specialization` varchar(100)
,`total_consultations` bigint(21)
,`avg_consultation_duration` decimal(14,4)
,`waiting_patients` bigint(21)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_patient_queue`
-- (See below for the actual view)
--
CREATE TABLE `v_patient_queue` (
`id` int(11)
,`user_id` int(11)
,`full_name` varchar(100)
,`age` int(11)
,`gender` enum('male','female')
,`is_chronic` tinyint(1)
,`is_pregnant` tinyint(1)
,`is_critical` tinyint(1)
,`priority` int(11)
,`current_conditions` text
,`other_diseases` text
,`suggested_department` varchar(100)
,`suggested_doctor` varchar(100)
,`status` enum('waiting','in_consultation','completed','cancelled')
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_pending_prescriptions`
-- (See below for the actual view)
--
CREATE TABLE `v_pending_prescriptions` (
`prescription_id` int(11)
,`medication` text
,`notes` text
,`consultation_duration` int(11)
,`patient_id` int(11)
,`patient_name` varchar(100)
,`patient_age` int(11)
,`patient_gender` enum('male','female')
,`current_conditions` text
,`doctor_name` varchar(100)
,`specialization` varchar(100)
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Structure for view `v_doctor_statistics`
--
DROP TABLE IF EXISTS `v_doctor_statistics`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_doctor_statistics`  AS SELECT `u`.`id` AS `doctor_id`, `u`.`full_name` AS `doctor_name`, `d`.`specialization` AS `specialization`, count(distinct `pr`.`id`) AS `total_consultations`, avg(`pr`.`consultation_duration`) AS `avg_consultation_duration`, count(distinct case when `p`.`status` = 'waiting' then `p`.`id` end) AS `waiting_patients` FROM (((`users` `u` join `doctors` `d` on(`u`.`id` = `d`.`user_id`)) left join `prescriptions` `pr` on(`u`.`id` = `pr`.`doctor_id`)) left join `patients` `p` on(`pr`.`patient_id` = `p`.`id`)) WHERE `u`.`user_type` = 'doctor' GROUP BY `u`.`id`, `u`.`full_name`, `d`.`specialization` ;

-- --------------------------------------------------------

--
-- Structure for view `v_patient_queue`
--
DROP TABLE IF EXISTS `v_patient_queue`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_patient_queue`  AS SELECT `p`.`id` AS `id`, `p`.`user_id` AS `user_id`, `u`.`full_name` AS `full_name`, `u`.`age` AS `age`, `u`.`gender` AS `gender`, `p`.`is_chronic` AS `is_chronic`, `p`.`is_pregnant` AS `is_pregnant`, `p`.`is_critical` AS `is_critical`, `p`.`priority` AS `priority`, `p`.`current_conditions` AS `current_conditions`, `p`.`other_diseases` AS `other_diseases`, `p`.`suggested_department` AS `suggested_department`, `p`.`suggested_doctor` AS `suggested_doctor`, `p`.`status` AS `status`, `p`.`created_at` AS `created_at` FROM (`patients` `p` join `users` `u` on(`p`.`user_id` = `u`.`id`)) WHERE `p`.`status` = 'waiting' ORDER BY `p`.`priority` ASC, `p`.`created_at` ASC ;

-- --------------------------------------------------------

--
-- Structure for view `v_pending_prescriptions`
--
DROP TABLE IF EXISTS `v_pending_prescriptions`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_pending_prescriptions`  AS SELECT `pr`.`id` AS `prescription_id`, `pr`.`medication` AS `medication`, `pr`.`notes` AS `notes`, `pr`.`consultation_duration` AS `consultation_duration`, `p`.`id` AS `patient_id`, `u_patient`.`full_name` AS `patient_name`, `u_patient`.`age` AS `patient_age`, `u_patient`.`gender` AS `patient_gender`, `p`.`current_conditions` AS `current_conditions`, `u_doctor`.`full_name` AS `doctor_name`, `d`.`specialization` AS `specialization`, `pr`.`created_at` AS `created_at` FROM ((((`prescriptions` `pr` join `patients` `p` on(`pr`.`patient_id` = `p`.`id`)) join `users` `u_patient` on(`p`.`user_id` = `u_patient`.`id`)) join `doctors` `d` on(`pr`.`doctor_id` = `d`.`user_id`)) join `users` `u_doctor` on(`d`.`user_id` = `u_doctor`.`id`)) WHERE `pr`.`status` = 'pending' ORDER BY `pr`.`created_at` ASC ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_patient_id` (`patient_id`),
  ADD KEY `idx_doctor_id` (`doctor_id`),
  ADD KEY `idx_appointment_date` (`appointment_date`),
  ADD KEY `idx_status` (`status`);

--
-- Indexes for table `dispensed_medications`
--
ALTER TABLE `dispensed_medications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `dispensed_by` (`dispensed_by`),
  ADD KEY `idx_prescription_id` (`prescription_id`),
  ADD KEY `idx_medication_id` (`medication_id`);

--
-- Indexes for table `doctors`
--
ALTER TABLE `doctors`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_specialization` (`specialization`);

--
-- Indexes for table `medications`
--
ALTER TABLE `medications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_name` (`name`),
  ADD KEY `idx_category` (`category`);

--
-- Indexes for table `medication_consumption_log`
--
ALTER TABLE `medication_consumption_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `prescription_id` (`prescription_id`),
  ADD KEY `idx_medication` (`medication_id`),
  ADD KEY `idx_consumed_by` (`consumed_by`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `patients`
--
ALTER TABLE `patients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_priority` (`priority`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_patient_status_priority` (`status`,`priority`,`created_at`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_prescription_id` (`prescription_id`),
  ADD KEY `idx_patient_id` (`patient_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_payment_status_date` (`status`,`paid_at`);

--
-- Indexes for table `pharmacists`
--
ALTER TABLE `pharmacists`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`);

--
-- Indexes for table `pharmacist_purchases`
--
ALTER TABLE `pharmacist_purchases`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pharmacist_purchases_ibfk_1` (`pharmacist_id`);

--
-- Indexes for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_patient_id` (`patient_id`),
  ADD KEY `idx_doctor_id` (`doctor_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_prescription_status_created` (`status`,`created_at`);

--
-- Indexes for table `system_logs`
--
ALTER TABLE `system_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_action` (`action`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `national_id` (`national_id`),
  ADD KEY `idx_national_id` (`national_id`),
  ADD KEY `idx_user_type` (`user_type`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `appointments`
--
ALTER TABLE `appointments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dispensed_medications`
--
ALTER TABLE `dispensed_medications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `doctors`
--
ALTER TABLE `doctors`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `medications`
--
ALTER TABLE `medications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `medication_consumption_log`
--
ALTER TABLE `medication_consumption_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `patients`
--
ALTER TABLE `patients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `pharmacists`
--
ALTER TABLE `pharmacists`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pharmacist_purchases`
--
ALTER TABLE `pharmacist_purchases`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `prescriptions`
--
ALTER TABLE `prescriptions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `system_logs`
--
ALTER TABLE `system_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=117;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- قيود الجداول المُلقاة.
--

--
-- قيود الجداول `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- قيود الجداول `dispensed_medications`
--
ALTER TABLE `dispensed_medications`
  ADD CONSTRAINT `dispensed_medications_ibfk_1` FOREIGN KEY (`prescription_id`) REFERENCES `prescriptions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `dispensed_medications_ibfk_2` FOREIGN KEY (`medication_id`) REFERENCES `medications` (`id`),
  ADD CONSTRAINT `dispensed_medications_ibfk_3` FOREIGN KEY (`dispensed_by`) REFERENCES `users` (`id`);

--
-- قيود الجداول `doctors`
--
ALTER TABLE `doctors`
  ADD CONSTRAINT `doctors_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `medication_consumption_log`
--
ALTER TABLE `medication_consumption_log`
  ADD CONSTRAINT `medication_consumption_log_ibfk_1` FOREIGN KEY (`medication_id`) REFERENCES `medications` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `medication_consumption_log_ibfk_2` FOREIGN KEY (`consumed_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `medication_consumption_log_ibfk_3` FOREIGN KEY (`prescription_id`) REFERENCES `prescriptions` (`id`) ON DELETE SET NULL;

--
-- قيود الجداول `patients`
--
ALTER TABLE `patients`
  ADD CONSTRAINT `patients_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`prescription_id`) REFERENCES `prescriptions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `pharmacists`
--
ALTER TABLE `pharmacists`
  ADD CONSTRAINT `pharmacists_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `pharmacist_purchases`
--
ALTER TABLE `pharmacist_purchases`
  ADD CONSTRAINT `pharmacist_purchases_ibfk_1` FOREIGN KEY (`pharmacist_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD CONSTRAINT `prescriptions_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `prescriptions_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- قيود الجداول `system_logs`
--
ALTER TABLE `system_logs`
  ADD CONSTRAINT `system_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
