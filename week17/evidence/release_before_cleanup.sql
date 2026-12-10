-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: campus_library_release
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `book`
--

DROP TABLE IF EXISTS `book`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `category_id` bigint NOT NULL,
  `title` varchar(150) NOT NULL,
  `author` varchar(100) NOT NULL,
  `isbn` varchar(20) NOT NULL,
  `total_copies` int NOT NULL DEFAULT '1',
  `available_copies` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `isbn` (`isbn`),
  KEY `fk_book_category` (`category_id`),
  CONSTRAINT `fk_book_category` FOREIGN KEY (`category_id`) REFERENCES `category` (`id`),
  CONSTRAINT `chk_book_available` CHECK (((`available_copies` >= 0) and (`available_copies` <= `total_copies`))),
  CONSTRAINT `chk_book_total` CHECK ((`total_copies` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book`
--

/*!40000 ALTER TABLE `book` DISABLE KEYS */;
INSERT INTO `book` VALUES (1,1,'Intro to Relational Databases','A. Villanueva','978-1-00000-001-1',3,2),(2,1,'Practical SQL Basics','R. Bautista','978-1-00000-002-8',2,1),(3,2,'The Island Lantern','L. Fernandez','978-1-00000-003-5',2,2),(4,3,'Backyard Astronomy','M. Torres','978-1-00000-004-2',1,0),(5,4,'Stories of the Archipelago','J. Ramos','978-1-00000-005-9',2,2);
/*!40000 ALTER TABLE `book` ENABLE KEYS */;

--
-- Temporary view structure for view `book_availability`
--

DROP TABLE IF EXISTS `book_availability`;
/*!50001 DROP VIEW IF EXISTS `book_availability`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `book_availability` AS SELECT 
 1 AS `book_id`,
 1 AS `title`,
 1 AS `author`,
 1 AS `category_name`,
 1 AS `total_copies`,
 1 AS `available_copies`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `category`
--

DROP TABLE IF EXISTS `category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `category` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `category`
--

/*!40000 ALTER TABLE `category` DISABLE KEYS */;
INSERT INTO `category` VALUES (1,'Computing'),(2,'Fiction'),(4,'History'),(3,'Science');
/*!40000 ALTER TABLE `category` ENABLE KEYS */;

--
-- Table structure for table `loan`
--

DROP TABLE IF EXISTS `loan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `book_id` bigint NOT NULL,
  `member_id` bigint NOT NULL,
  `loaned_on` date NOT NULL,
  `due_on` date NOT NULL,
  `returned_on` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_loan_book` (`book_id`),
  KEY `fk_loan_member` (`member_id`),
  CONSTRAINT `fk_loan_book` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`),
  CONSTRAINT `fk_loan_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`id`),
  CONSTRAINT `chk_loan_due` CHECK ((`due_on` >= `loaned_on`)),
  CONSTRAINT `chk_loan_returned` CHECK (((`returned_on` is null) or (`returned_on` >= `loaned_on`)))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loan`
--

/*!40000 ALTER TABLE `loan` DISABLE KEYS */;
INSERT INTO `loan` VALUES (1,1,1,'2026-11-02','2026-11-16',NULL),(2,2,2,'2026-11-03','2026-11-17',NULL),(3,4,3,'2026-11-04','2026-11-18',NULL),(4,3,1,'2026-10-20','2026-11-03','2026-10-30'),(5,1,4,'2026-10-15','2026-10-29','2026-10-28'),(6,1,1,'2026-11-02','2026-11-16',NULL),(7,2,2,'2026-11-03','2026-11-17',NULL),(8,4,3,'2026-11-04','2026-11-18',NULL),(9,3,1,'2026-10-20','2026-11-03','2026-10-30'),(10,1,4,'2026-10-15','2026-10-29','2026-10-28');
/*!40000 ALTER TABLE `loan` ENABLE KEYS */;

--
-- Temporary view structure for view `loan_details`
--

DROP TABLE IF EXISTS `loan_details`;
/*!50001 DROP VIEW IF EXISTS `loan_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `loan_details` AS SELECT 
 1 AS `loan_id`,
 1 AS `member_name`,
 1 AS `book_title`,
 1 AS `category_name`,
 1 AS `loaned_on`,
 1 AS `due_on`,
 1 AS `returned_on`,
 1 AS `loan_status`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `member`
--

DROP TABLE IF EXISTS `member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `joined_on` date NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `member`
--

/*!40000 ALTER TABLE `member` DISABLE KEYS */;
INSERT INTO `member` VALUES (1,'Maria Santos','maria.santos@example.com','2026-08-10'),(2,'Juan Dela Cruz','juan.delacruz@example.com','2026-08-12'),(3,'Ana Reyes','ana.reyes@example.com','2026-09-01'),(4,'Carlo Mendoza','carlo.mendoza@example.com','2026-09-05');
/*!40000 ALTER TABLE `member` ENABLE KEYS */;

--
-- Final view structure for view `book_availability`
--

/*!50001 DROP VIEW IF EXISTS `book_availability`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `book_availability` AS select `b`.`id` AS `book_id`,`b`.`title` AS `title`,`b`.`author` AS `author`,`c`.`name` AS `category_name`,`b`.`total_copies` AS `total_copies`,`b`.`available_copies` AS `available_copies` from (`book` `b` join `category` `c` on((`c`.`id` = `b`.`category_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `loan_details`
--

/*!50001 DROP VIEW IF EXISTS `loan_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `loan_details` AS select `l`.`id` AS `loan_id`,`m`.`full_name` AS `member_name`,`b`.`title` AS `book_title`,`c`.`name` AS `category_name`,`l`.`loaned_on` AS `loaned_on`,`l`.`due_on` AS `due_on`,`l`.`returned_on` AS `returned_on`,(case when (`l`.`returned_on` is null) then 'ON LOAN' else 'RETURNED' end) AS `loan_status` from (((`loan` `l` join `member` `m` on((`m`.`id` = `l`.`member_id`))) join `book` `b` on((`b`.`id` = `l`.`book_id`))) join `category` `c` on((`c`.`id` = `b`.`category_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-10 20:40:57
