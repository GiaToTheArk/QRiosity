-- phpMyAdmin SQL Dump
-- version 5.2.2deb1+deb13u1
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 01, 2026 at 09:37 AM
-- Server version: 11.8.6-MariaDB-0+deb13u1 from Debian-log
-- PHP Version: 8.4.27

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `e22400857_db1`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`e22400857sql`@`%` PROCEDURE `ajout_com` (IN `mat` CHAR(6), IN `mdp` CHAR(15), IN `mail` VARCHAR(300), IN `com` VARCHAR(1000), IN `nom` VARCHAR(80), IN `prenom` VARCHAR(80), IN `dep` VARCHAR(3), OUT `code_erreur` INT)   BEGIN
DECLARE v_tic_id INT DEFAULT 0;
DECLARE v_vis_id INT DEFAULT 0;

-- Code par défaut : aucune erreur
SET code_erreur = 0;

SELECT tic_id INTO v_tic_id FROM t_ticket_tic WHERE tic_matricule=mat AND tic_mdp=mdp AND tic_date_heure_creation >= NOW() - INTERVAL 3 HOUR;

-- vérifications
IF v_tic_id = 0 THEN
    SET code_erreur = 1;
ELSEIF mail IS NULL OR mail='' THEN
    SET code_erreur = 2;
ELSEIF com IS NULL OR com='' THEN
    SET code_erreur = 3;
END IF;

IF code_erreur = 0 THEN
	SELECT vis_id INTO v_vis_id FROM t_visiteur_vis WHERE vis_email=mail;
	IF v_vis_id = 0 THEN
    INSERT INTO t_visiteur_vis (vis_nom, vis_prenom, vis_departement, vis_email) VALUES (nom, prenom, dep, mail);
    SELECT vis_id INTO v_vis_id FROM t_visiteur_vis WHERE vis_email=mail;
	END IF;

	INSERT INTO t_commentaire_com (com_texte, com_date_ajout, com_etat, tic_id) VALUES (com, NOW(), 'P', v_tic_id);

	UPDATE t_ticket_tic SET vis_id=v_vis_id WHERE tic_id=v_tic_id;
END IF;
END$$

CREATE DEFINER=`e22400857sql`@`%` PROCEDURE `suppression_ticket` (IN `ID_TIC` INT, OUT `NB_TIC_VIS` INT)   BEGIN
	DECLARE ID_VISITEUR INT;
	DELETE FROM t_commentaire_com WHERE tic_id=ID_TIC;
	SELECT ticket_par_visiteur(ID_TIC) INTO NB_TIC_VIS;
	IF (NB_TIC_VIS = 1) THEN
		SELECT vis_id INTO ID_VISITEUR FROM t_ticket_tic WHERE tic_id=ID_TIC;
		UPDATE t_ticket_tic SET vis_id=NULL WHERE tic_id=ID_TIC;
		DELETE FROM t_visiteur_vis WHERE vis_id=ID_VISITEUR;
		DELETE FROM t_ticket_tic WHERE tic_id=ID_TIC;
	ELSE
		DELETE FROM t_ticket_tic WHERE tic_id=ID_TIC;
	END IF;
END$$

--
-- Functions
--
CREATE DEFINER=`e22400857sql`@`%` FUNCTION `langues_traduction` (`choix` CHAR(12)) RETURNS TEXT CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci  BEGIN
	DECLARE resultat TEXT;
	SELECT GROUP_CONCAT(lan_code SEPARATOR ', ') INTO resultat FROM t_langue_lan JOIN t_traduction_tra USING(lan_id) JOIN t_oeuvre_oeu USING(oeu_id) WHERE oeu_code=choix;
    RETURN resultat;
END$$

CREATE DEFINER=`e22400857sql`@`%` FUNCTION `ticket_par_visiteur` (`id_ticket` INT) RETURNS INT(11)  BEGIN
	SELECT tic_id INTO @EXISTENCE_TICKET from t_ticket_tic WHERE tic_id=id_ticket;
	IF (@EXISTENCE_TICKET IS NULL) THEN
		RETURN -1;
	ELSE
		SELECT vis_id INTO @ID_VISITEUR FROM t_ticket_tic WHERE tic_id=@EXISTENCE_TICKET;
		SELECT COUNT(*) INTO @NB FROM t_ticket_tic WHERE vis_id=@ID_VISITEUR;
		RETURN @NB;
	END IF;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `commentaires_visiteurs`
-- (See below for the actual view)
--
CREATE TABLE `commentaires_visiteurs` (
`com_id` int(11)
,`com_texte` varchar(1000)
,`com_date_ajout` datetime
,`com_etat` char(1)
,`vis_nom` varchar(80)
,`vis_prenom` varchar(80)
,`vis_email` varchar(300)
);

-- --------------------------------------------------------

--
-- Table structure for table `t_actualite_act`
--

CREATE TABLE `t_actualite_act` (
  `act_id` int(11) NOT NULL,
  `act_titre` varchar(200) NOT NULL,
  `act_date_publication` date NOT NULL,
  `act_texte` varchar(1000) DEFAULT NULL,
  `act_etat` char(1) NOT NULL,
  `cpt_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_actualite_act`
--

INSERT INTO `t_actualite_act` (`act_id`, `act_titre`, `act_date_publication`, `act_texte`, `act_etat`, `cpt_id`) VALUES
(1, 'Ouverture des réservations pour la date de vernissage.', '2026-07-20', NULL, 'P', 1),
(2, 'Atelier Hanfu', '2026-10-31', 'Il y aura lieu un atelier où les enfants pourront venir et essayer un hanfu et se faire photographier dans un décor de leur choix (demander à l’acceuil les options).', 'P', 5),
(3, 'Atelier de couture Hanfu avec l’atelier Qiaozhi.', '2026-11-03', NULL, 'P', 3),
(4, 'Sale sur les hanfus vendus', '2026-11-16', 'Jusqu\'à la fin de l\'exposition, chaque hanfu est vendu avec une réduction de 50% sur leurs prix. Cette réduction ne porte pas sur les livres.', 'P', 17),
(5, 'Chen Shiyu parle', '2026-11-16', 'Chen Shiyu vient sur le site de l\'exposition afin de parler du processus de restauration des hanfus à base de différents vestiges historiques.', 'P', 17),
(6, 'Travaux sur le site web en cours', '2026-11-16', NULL, 'P', 18),
(7, 'Augmentation du nombre de visiteurs internationaux.', '2026-11-16', NULL, 'P', 1),
(8, 'Œuvre temporairement retirée des expositions afin de faire des travaux de restauration', '2026-11-16', 'Nous rappelons à chaque visiteur qu\'ils sont soumis, comme chaque citoyen, à une éthique de bon comportement, et que les œuvres exposées ne sont pas des costumes qu\'ils peuvent porter commme ils souhaitent.', 'P', 16),
(9, 'Ajout de nouvelles œuvres à l\'exposition', '2026-11-16', NULL, 'P', 5),
(10, 'Fermeture du aux grèves du musée', '2026-11-16', 'Par précaution, nous avons pris la décision de temporairement fermé le musée, afin d\'éviter des riques lors des débordements.', 'P', 5);

-- --------------------------------------------------------

--
-- Table structure for table `t_commentaire_com`
--

CREATE TABLE `t_commentaire_com` (
  `com_id` int(11) NOT NULL,
  `com_texte` varchar(1000) NOT NULL,
  `com_date_ajout` datetime NOT NULL,
  `com_etat` char(1) NOT NULL,
  `tic_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_commentaire_com`
--

INSERT INTO `t_commentaire_com` (`com_id`, `com_texte`, `com_date_ajout`, `com_etat`, `tic_id`) VALUES
(1, 'Cette exposition était très intéressante et contenait des informations pertinentes. Beaucoup aimé!', '2026-10-06 00:00:00', 'P', 1),
(2, 'Belle expo.', '2026-10-06 00:00:00', 'P', 2),
(3, 'Je suis revenue une deuxième fois à cette exposition, et elle est toujours aussi intéressante que la fois précedante!', '2026-10-06 00:00:00', 'P', 5),
(6, 'Les oeuvres sont très intéressantes, ainsi que les histoires qui y sont liées.', '2026-10-09 12:22:23', 'P', 34),
(7, 'Les oeuvres sont très intéressantes, ainsi que les histoires qui y sont liées.', '2026-10-21 07:06:21', 'P', 26),
(11, 'J\'ai adoré cette exposition, je la recommanderai à tous mes amis!', '2026-10-29 13:31:07', 'P', 997),
(15, 'Expo très intéressante.', '2026-11-14 14:30:05', 'P', 3),
(19, 'Commentaire de test', '2026-11-16 14:38:46', 'P', 7);

-- --------------------------------------------------------

--
-- Table structure for table `t_compte_cpt`
--

CREATE TABLE `t_compte_cpt` (
  `cpt_id` int(11) NOT NULL,
  `cpt_pseudo` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cpt_mdp` char(128) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_compte_cpt`
--

INSERT INTO `t_compte_cpt` (`cpt_id`, `cpt_pseudo`, `cpt_mdp`) VALUES
(1, 'gEstionnaire@qriosity.fr', 'ce3a5247dc4c64055f345d8bfef3cbb0d30d92014bf674ea2c5dc17e339a0ea53f306d2f7b8d16c752c76f773f2b19a0a442231999c31d95b4e9391cfce829f4'),
(2, 'erastegeorgia@qriosity.fr', '434067c591fd06c9d8a7bd23cb911e91af84b54de409ed657be7b5278389f66922d504a3a32fc8079e2443d40240cfc97b82f57f9723524811c6016ceb555f87'),
(3, 'louise_sun_264@qriosity.fr', 'a50d6bcd013be4cf5e162c505e4ab980fd2b2bb716833361fc1ac15002dfe0beb3bcee36bcb85c13ad13344b802da7cd6f8a0931f9a3da75cae56c694e057bf9'),
(4, 'coulandoniona@qriosity.fr', '09ad0e043da14a92a535054675cf465ed8e68ba40b0a19f27ce9aa8e23ae5110221dae70b59fcfe98090616499e117293d70cf880cec4a69a73baa0c00f35347'),
(5, 'fidrie.s@qriosity.fr', '71e437ee9efc60056bc1dbdb15dbc0682e94ca6fe15278e76253273afdfa5b7635f54fbf6a3d75dd0ab34e7f5442b8d080870c47d8e4423dbf2d8ec9e93b5923'),
(16, 'gEstionnaire2@qriosity.fr', '586f79c34d5ee9f9aafc8a239fb3a046015f59901128ff645a45236f00121239b239f6a1519ca047231e36c7a400a150a8a1cc9ea7e6a8f1504d7afcb8139c09'),
(17, 'organisAteur@qriosity.fr', 'c255b3c872c21e0b7acf782dcb144bf12b4dc5254523094cc01cdc6b2e9ce36ff960ebbf2bfd5fa62cf84477b50d67332473c19491ff9b98921fed3a36457d5f'),
(18, 'organisAteur2@qriosity.fr', '810e2049a4140ed18c445d6d6f4616cf406d6b49a4855b0e1bba9d84def84da6f985206766c504abf2de02fc4f888cded31a8089e46f042b5c7ebef2d85daf70'),
(26, 'compte.test@gmail.com', 'fb330d5a35f273e8f324bec70aaee8172323e0f895ed6e4de71b85afbef923486588d955695b4a1c0135d13334e914806596309504ff91919fdcb3401d23f043'),
(27, 'vm77@test.fr', '1b42f60f8e9ec15ad7be20a8b154dc29e658118f1386ffd55a3c7bd4bc02ae45fd7fe860e6649973dcfb8ecfb452367c7c33992425754c670e1441a0e193ff25');

--
-- Triggers `t_compte_cpt`
--
DELIMITER $$
CREATE TRIGGER `sal_hachage_insert` BEFORE INSERT ON `t_compte_cpt` FOR EACH ROW BEGIN
    SET NEW.cpt_mdp = SHA2(CONCAT('HanfuQiaozhiya2026', NEW.cpt_mdp, 'MDPLavenderDeer'), 512);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `sal_hachage_update` BEFORE UPDATE ON `t_compte_cpt` FOR EACH ROW BEGIN
    SET NEW.cpt_mdp = SHA2(CONCAT('HanfuQiaozhiya2026', NEW.cpt_mdp, 'MDPLavenderDeer'),512);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `t_exposant_exp`
--

CREATE TABLE `t_exposant_exp` (
  `exp_id` int(11) NOT NULL,
  `exp_code` char(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `exp_nom` varchar(80) NOT NULL,
  `exp_prenom` varchar(80) DEFAULT NULL,
  `exp_biographie` varchar(1000) NOT NULL,
  `exp_site_web` varchar(300) DEFAULT NULL,
  `cpt_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_exposant_exp`
--

INSERT INTO `t_exposant_exp` (`exp_id`, `exp_code`, `exp_nom`, `exp_prenom`, `exp_biographie`, `exp_site_web`, `cpt_id`) VALUES
(1, 'EXP-CSYHST', 'Chen', 'Shiyu', 'Chen Shiyu est un historien du costume et consultant en restauration qui a consacré sa carrière à reconstituer l’apparence authentique des vêtements historiques chinois. En 2005, avec quelques amis partageant la même passion, il fonda le forum « Daming Yiguan Costume History », l’une des premières archives numériques en ligne dédiées au costume historique chinois.', NULL, 2),
(2, 'EXP-SSYSEW', 'Shisanyu', NULL, 'Shisanyu est une marque de fashion Chinoise crée en 2016 qui crée des hanfus pour toutes les dynasties, et est une nom reconnue dans la communauté.', 'https://linktr.ee/shisanyu.official', 5),
(3, 'EXP-GTCHST', 'Guichunji Traditional Costumes', NULL, 'Guichunji Traditional Costumes est une marque de hanfu respectée dans la communauté qui met l’accent sur la dynastie Ming.', NULL, 4),
(4, 'EXP-QFMHST', 'Qing Fen', NULL, 'Qing Fen est une boutique spécialisée dans le hanfu pour hommes, proposant notamment des tenues militaires, des robes de lettré et des vêtements de roturier.', NULL, 2),
(5, 'EXP-SJHIST', 'Sun', 'Ji', 'Mort en 2023, Sun Ji était l’un des plus grands historiens chinois de la culture matérielle et du costume ancien et chercheur à vie dans le département d’archéologie du Musée d’histoire de Chine', NULL, 2);

-- --------------------------------------------------------

--
-- Table structure for table `t_exposition_exo`
--

CREATE TABLE `t_exposition_exo` (
  `exp_id` int(11) NOT NULL,
  `oeu_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_exposition_exo`
--

INSERT INTO `t_exposition_exo` (`exp_id`, `oeu_id`) VALUES
(1, 1),
(5, 1),
(1, 2),
(2, 3),
(4, 4),
(1, 6),
(5, 7),
(5, 8),
(2, 9),
(2, 10),
(4, 13),
(4, 14),
(1, 16),
(3, 16),
(5, 16);

-- --------------------------------------------------------

--
-- Table structure for table `t_langue_lan`
--

CREATE TABLE `t_langue_lan` (
  `lan_id` int(11) NOT NULL,
  `lan_code` char(2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_langue_lan`
--

INSERT INTO `t_langue_lan` (`lan_id`, `lan_code`) VALUES
(1, 'en'),
(2, 'es');

-- --------------------------------------------------------

--
-- Table structure for table `t_oeuvre_catalogue_cat`
--

CREATE TABLE `t_oeuvre_catalogue_cat` (
  `cat_id` int(11) NOT NULL,
  `cat_prix` double NOT NULL,
  `cat_titre` varchar(200) NOT NULL,
  `cat_description` varchar(1000) NOT NULL,
  `cat_fichier` varchar(150) NOT NULL,
  `exp_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_oeuvre_catalogue_cat`
--

INSERT INTO `t_oeuvre_catalogue_cat` (`cat_id`, `cat_prix`, `cat_titre`, `cat_description`, `cat_fichier`, `exp_id`) VALUES
(1, 52.95, 'Tang Dynasty Ensemble Ruqun', 'Cet ensemble coloré Ruqun datant de la dynastie Tang, composé d\'un vêtement supérieur ouvert sur le devant, d\'une jupe d’une montant jusqu’à la poitrine, d\'un châle en soie (pibo), d\'une ceinture, et d\'une paire de chaussures ornées de motifs de volutes en forme de nuages, vous permettra de vous transformer en une noble Tang.', 'tang_dynasty_ss_set_sell.jpg', 2),
(2, 138.95, 'Tenue de cérémonie de la dynastie Ming', 'Un ensemble cérémonial datant de la dynastie Ming, composé d\'une robe longue à col long rose-pêche et d\'une jupe mamian dorée.', 'mamian_set_ssy_sell.jpg', 2),
(3, 38.95, 'Ensemble Hanfu de paysan', 'Généralement appelé « Shanku », cet ensemble se composait le plus souvent d’une simple chemise et d’un pantalon. Ce modèle précis est confectionné dans un mélange de lin et de coton de haute qualité.', 'farmer_set.jpg', 4),
(4, 16, 'Livre « La beauté du maquillage chinois traditionnel » (Zhongguo zhuangrong zhi mei)', 'Ouvrage de 280 pages coécrit par Li Ya et Chen Shiyu (Shanghai Insight Media), consacré à l’histoire du maquillage chinois traditionnel. Édition en chinois simplifié.', 'zhongguo_zhuangrong_zhimei_sell.jpg', 1),
(5, 29, 'Livre « Zhongguo gudai wuzhi wenhua » (La culture matérielle de la Chine ancienne)', 'Ouvrage de Sun Ji paru en 2014 chez Zhonghua Book Company, couvrant dix domaines, de l’agriculture et l’alimentation au textile et au costume. Il contient plus de 300 dessins au trait réalisés par l’auteur.', 'wuzhi_wenhua_sj_sell.jpg', 5),
(6, 24, 'Livre « Handai wuzhi wenhua ziliao tushuo » (La culture matérielle des Han en images)', 'Ouvrage de Sun Ji, dans une édition révisée de Zhonghua Book Company, qui confronte vestiges archéologiques et sources écrites pour décrire la vie des Han : culture, pêche et chasse, céramique, métallurgie.', 'handai_wuzhi_sj_sell.jpg', 5),
(7, 64.75, 'Tenues quotidienne de la dynastie Ming', 'Ensemble hanfu simple de la dynastie Ming composé d\'un Aoqun bleu et d\'une jupe mamian blanche', 'rumeng_ling_gtc_sell.jpg', 3);

-- --------------------------------------------------------

--
-- Table structure for table `t_oeuvre_oeu`
--

CREATE TABLE `t_oeuvre_oeu` (
  `oeu_id` int(11) NOT NULL,
  `oeu_code` char(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `oeu_titre` varchar(200) NOT NULL,
  `oeu_fichier` varchar(150) NOT NULL,
  `oeu_description` varchar(1000) NOT NULL,
  `oeu_date_creation` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_oeuvre_oeu`
--

INSERT INTO `t_oeuvre_oeu` (`oeu_id`, `oeu_code`, `oeu_titre`, `oeu_fichier`, `oeu_description`, `oeu_date_creation`) VALUES
(1, 'OEU-HAN-QUJ', 'Quju en soie - reconstitution', 'quju-han-csy.jpg', 'Reconstitution d’une robe Qūjū de la dynastie Han (202 av. J.-C. – 220 apr. J.-C.), réalisée par Chen Shiyu. La robe est composée d\'une robe extérieure à ourlet incurvé (la Qūjū), ainsi que d\'un vêtement intérieur à col croisé et d\'une jupe.', '2026-11-17'),
(2, 'OEU-SONG-COS', 'Costumes de cérémonie', 'ceremonies-song-csy.jpg', 'Ensemble de costumes de cérémonie royal masculin et féminin de la dynastie Song (960 av. J.-C. - 1279 apr. J.-C.) conçus pas Chen Shiyu en tant que conseiller historique et costumes pour la série \"Qingping Yue\" (2020).', '2026-11-17'),
(3, 'OEU-TANG-SSY', 'Ensemble Tang dynasty', 'tang_hanfu_ssy.png', 'Reconstitution d\'un hanfu de la dynastie Tang (618 - 907) basée sur un détail d\'une mural localisée dans la cave Mogoa numéro 9 à Dunhuang. Il est composé notemment d\'une Qíxiōng Rúqún, une jupe faite pour être portée à hauteur de poitrine.', '2026-11-17'),
(4, 'OEU-HAN-ARM', 'Restauration d’une armure datant de la dynastie Han', 'han_armor.png', 'Récréation par la boutique Qing Fen d’une uniforme de guerrier, habituellement porté sous l’armure.', '2026-11-17'),
(5, 'OEU-MING-MQN', 'Jupe Mamian de la dynastie Ming', 'mamian_ming.png', 'Jupe Mǎmiàn Qún (jupe tête de cheval) portée historiquement durant la dynastie Ming (1368 - 1644). Bien que son nom fait penser qu\'il y ait un lien avec les chevaux, cette jupe tire réellement son nom de sa structure, qui s\'apparente à celle d\'anciens forts militaires appelés \"Mǎmiàn\".', '2026-11-17'),
(6, 'OEU-HAN-SHEN', 'Shenyi de la dynastie Han - reconstitution', 'shenyi-han-csy.jpg', 'Reconstitution d’un Shenyi (robe à pans croisés) de la dynastie Han (202 av. J.-C. – 220 apr. J.-C.), réalisée par Chen Shiyu d’après des vestiges textiles de tombes de la période.', '2026-11-17'),
(7, 'OEU-HAN-CEIN', 'Planche d’étude des ceintures et crochets Han', 'planche_ceintures_han_sj.jpg', 'Planche illustrée issue des travaux de Sun Ji sur la culture matérielle de la dynastie Han (202 av. J.-C. – 220 apr. J.-C.), présentant différents types de crochets de ceinture en bronze et leur mode de port.', '2026-11-17'),
(8, 'OEU-TANG-COI', 'Étude des coiffures et couvre-chefs Tang', 'etude_coiffes_tang_sj.jpg', 'Série de dessins de recherche de Sun Ji démontrant les coiffures féminines de la dynastie Tang (618 - 907), à partir de fresques et de figurines funéraires.', '2026-11-17'),
(9, 'OEU-SONG-BZI', 'Ensemble Song : Beizi et jupe plissée', 'song_hanfu_ssy.png', 'Ensemble de la dynastie Song (960 - 1279) recosntitué d\'un détail provenant d\'une peinture sur soie par Liu Zonggu composé d\'un beizi (veste longue), d\'un haut sans bretelles et d\'une jupe plissée.', '2026-11-17'),
(10, 'OEU-MING-AOQ', 'Aoqun brodé de la dynastie Ming', 'ming_aoqun_ssy.png', 'Ǎo (veste courte) avec des manches pípá xiù (manches de pipa) de style Ming (1368 - 1644) créé par Shisanyu, orné de broderies de branches et de plantes sur un satin blanc.', '2026-11-17'),
(11, 'OEU-MING-BZI', 'Robe à Beizi de fonctionnaire Ming', 'beizi_ming_gtc.png', 'Robe de fonctionnaire de la dynastie Ming, reconstituée par Guichunji Traditional Costumes.', '2026-11-17'),
(12, 'OEU-MING-PIF', 'Pifeng Ming', 'pifeng_ming_gtc.png', 'Pifeng (manteau long à col droit et manches larges) de cérémonie Ming, réalisé par Guichunji Traditional Costumes dans un brocart aux nuages stylisés.', '2026-11-17'),
(13, 'OEU-MING-DAO', 'Daopao de lettré de la dynastie Ming', 'daopao_lettre_ming_qf.png', 'Daopao (robe longue à col rond) de lettré de la dynastie Ming (1368 - 1644), en lin mauve pale.', '2026-11-17'),
(14, 'OEU-WEIJ-RUQ', 'Ruqun de la dynastie Wei-Jin', 'ruqun_wj.png', 'Reconstitution à partir d\'une statuette d\'un ensemble ruqun datant de la dynastie Wei-Jin (220 - 420).', '2026-11-17'),
(16, 'OEU-TANG-SET', 'Beizi de la dynastie Tang', 'tang_beizi.png', 'Basé sur une figurine datant de la dynastie Tang, cette reconstitution est composée d\'un beizi (veste longue) à col ouvert, d\'un chemisier à col rond, ainsi que d\'une jupe bicolore et de chassures à bout pointus.', '2026-11-17');

-- --------------------------------------------------------

--
-- Table structure for table `t_presentation_pre`
--

CREATE TABLE `t_presentation_pre` (
  `pre_id` int(11) NOT NULL,
  `pre_intitule` varchar(200) NOT NULL,
  `pre_date_debut` date NOT NULL,
  `pre_date_fin` date NOT NULL,
  `pre_adresse` varchar(100) NOT NULL,
  `pre_presentation` varchar(1000) NOT NULL,
  `pre_date_vernissage` datetime NOT NULL,
  `pre_numero_telephone` char(12) NOT NULL,
  `pre_code_postal` char(5) NOT NULL,
  `pre_ville` varchar(100) NOT NULL,
  `pre_code_wifi` varchar(100) NOT NULL,
  `pre_horaires_ouverture` time NOT NULL,
  `pre_horaires_fermeture` time NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_presentation_pre`
--

INSERT INTO `t_presentation_pre` (`pre_id`, `pre_intitule`, `pre_date_debut`, `pre_date_fin`, `pre_adresse`, `pre_presentation`, `pre_date_vernissage`, `pre_numero_telephone`, `pre_code_postal`, `pre_ville`, `pre_code_wifi`, `pre_horaires_ouverture`, `pre_horaires_fermeture`) VALUES
(1, 'L’Histoire du Hanfu : Renaissance d’un Costume Millénaire', '2026-09-01', '2026-12-02', '25 Rue de Pontaniou', 'Un voyage à travers plus de 3 000 ans d’histoire du vêtement chinois, de ces tous premiers débuts à ces reconstitutions modernes.', '2026-09-01 18:30:00', '+33666943918', '29200', 'BREST', 'HANFU-EXPO-CAPUCINS-26', '09:00:00', '17:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `t_profil_pfl`
--

CREATE TABLE `t_profil_pfl` (
  `pfl_id` int(11) NOT NULL,
  `pfl_nom` varchar(80) NOT NULL,
  `pfl_prenom` varchar(80) NOT NULL,
  `pfl_role` char(1) NOT NULL,
  `pfl_etat` char(1) NOT NULL,
  `pfl_date_creation` date NOT NULL,
  `cpt_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_profil_pfl`
--

INSERT INTO `t_profil_pfl` (`pfl_id`, `pfl_nom`, `pfl_prenom`, `pfl_role`, `pfl_etat`, `pfl_date_creation`, `cpt_id`) VALUES
(1, 'Eraste', 'Georgia', 'A', 'D', '2026-10-06', 2),
(2, 'Johnson-Eraste', 'Louise', 'O', 'A', '2026-10-06', 3),
(3, 'Coulandon', 'Iona', 'O', 'A', '2026-10-06', 4),
(4, 'Fidrie', 'Sarah', 'O', 'D', '2026-10-06', 5),
(5, 'gestionnaire', 'gestion', 'A', 'A', '2026-11-24', 1),
(6, 'gestionnaire2', 'gestion2', 'A', 'A', '2026-11-24', 16),
(7, 'organisateur', 'org', 'O', 'A', '2026-11-24', 17),
(8, 'organisateur2', 'org2', 'O', 'D', '2026-11-24', 18);

-- --------------------------------------------------------

--
-- Table structure for table `t_ticket_tic`
--

CREATE TABLE `t_ticket_tic` (
  `tic_id` int(11) NOT NULL,
  `tic_date_heure_creation` datetime NOT NULL,
  `tic_mdp` char(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `tic_matricule` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cpt_id` int(11) NOT NULL,
  `vis_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_ticket_tic`
--

INSERT INTO `t_ticket_tic` (`tic_id`, `tic_date_heure_creation`, `tic_mdp`, `tic_matricule`, `cpt_id`, `vis_id`) VALUES
(1, '2026-11-30 08:42:17', 'Lj3cKIxc19MvAsN', 'T00001', 3, 1),
(2, '2026-03-04 14:05:51', '7uJIu8RiLgm4pZe', 'T00002', 4, 2),
(3, '2026-11-14 13:23:08', 'mOUJF1fVwqoI6rE', 'T00003', 5, 7),
(5, '2026-11-14 13:58:29', 'UtsaZRa1Pta/YkN', 'T00005', 3, 1),
(7, '2026-12-01 08:00:00', 'mwn7MaP0BlnhXqs', 'T00007', 3, 8),
(8, '2026-11-30 08:13:03', '6JR3JvyIUT4np01', 'T00008', 5, NULL),
(9, '2026-03-25 16:13:03', 'KchY7XZf2O5DEDQ', 'T00009', 2, NULL),
(10, '2026-03-25 17:26:03', 'p9LLHw9T3AA1Zg0', 'T00010', 3, NULL),
(11, '2026-03-26 11:01:16', 'JC+Q5MlDwTmNNSw', 'T00011', 2, NULL),
(12, '2026-03-26 11:45:40', '3VVit+aBsnnPvS9', 'T00012', 3, NULL),
(13, '2026-03-26 12:44:27', 'BkGyuZ9oPfVzMPr', 'T00013', 2, NULL),
(14, '2026-03-26 12:55:09', 'h6ckMflm6E517/b', 'T00014', 5, NULL),
(15, '2026-03-26 14:28:23', 'AuXQsKxqOXOhllE', 'T00015', 2, NULL),
(16, '2026-03-26 17:47:27', 'zJVRwNquJJ7WABw', 'T00016', 3, NULL),
(17, '2026-03-27 11:27:08', 'CvDJv1jU30JCsCH', 'T00017', 3, NULL),
(18, '2026-03-27 11:43:56', 'f3xMLetOc1PP6AT', 'T00018', 5, NULL),
(19, '2026-03-27 12:05:31', 'wD0Ko0Yr5aMbG4C', 'T00019', 5, NULL),
(20, '2026-03-27 13:32:29', 'rqWHcMuPEl/54qT', 'T00020', 4, NULL),
(21, '2026-03-28 11:59:48', 'NZI/8hfuPKGore5', 'T00021', 3, NULL),
(22, '2026-03-28 13:02:30', 'matFPq4G3D5IHAa', 'T00022', 2, NULL),
(23, '2026-03-28 14:13:02', 'e+L0aaPXSh6uexC', 'T00023', 2, NULL),
(24, '2026-03-28 14:26:24', 'BtbmYl1G/bclxDK', 'T00024', 3, NULL),
(25, '2026-03-28 14:30:30', '+NDpk9TA0gItS3t', 'T00025', 4, NULL),
(26, '2026-03-28 15:50:18', 'oTnd1Q8axUjjCW6', 'T00026', 2, 3),
(27, '2026-03-28 15:59:20', 'R1AmuaRiWMJafvb', 'T00027', 5, NULL),
(28, '2026-03-28 16:05:14', 'WoULR9ncU60NrK1', 'T00028', 3, NULL),
(29, '2026-03-29 10:34:35', '+ccBo06LVUThgSB', 'T00029', 2, NULL),
(30, '2026-03-29 13:13:04', 'G9GPm+PQu3KqVwE', 'T00030', 2, NULL),
(31, '2026-03-29 16:51:58', 'rMW//ftabPBc4cv', 'T00031', 3, NULL),
(32, '2026-03-31 12:00:22', 'rOvh1QjSn5bjqzr', 'T00032', 5, NULL),
(33, '2026-03-31 14:13:33', 'Y72CPzn6FZk70bp', 'T00033', 3, NULL),
(34, '2026-03-31 14:36:43', 'WIsxWnxQCGEMotq', 'T00034', 2, 4),
(36, '2026-03-31 16:03:25', 'YApffrlCVnXikk6', 'T00036', 4, NULL),
(37, '2026-04-01 10:30:54', 'uE9RAJ5Dc5wqhta', 'T00037', 5, NULL),
(38, '2026-04-01 11:02:41', '11MSjIorGI9fqQL', 'T00038', 3, NULL),
(39, '2026-04-01 14:50:28', 'Bwl3QEmxWEcnMKp', 'T00039', 3, NULL),
(40, '2026-04-01 16:54:28', 'abdmcgZ/qqjNLFI', 'T00040', 5, NULL),
(41, '2026-04-01 17:56:40', 'q/CxZjtU+RYoZQl', 'T00041', 2, NULL),
(42, '2026-04-02 10:05:13', 'baBCA6XnbC4+Mr5', 'T00042', 5, NULL),
(43, '2026-04-02 11:25:24', 'RYyIPBqOL3KOA/i', 'T00043', 5, NULL),
(45, '2026-04-02 15:04:32', 'ayr+8tVstZSHa6D', 'T00045', 2, NULL),
(46, '2026-04-02 17:16:22', '8NFU/w+6fRI1Yqo', 'T00046', 3, NULL),
(47, '2026-04-03 10:23:53', 'Rzm9yoFPgR2BaT0', 'T00047', 2, NULL),
(48, '2026-04-03 11:15:40', 'NduWWNy8ZJoWtBa', 'T00048', 5, NULL),
(49, '2026-04-03 11:38:27', 'wPwu6pC+9hY4pI6', 'T00049', 5, NULL),
(50, '2026-04-03 17:14:12', 'ZTj50fzUItBaV7v', 'T00050', 4, NULL),
(51, '2026-04-04 14:23:57', 'F0t+LbM+gIk58EG', 'T00051', 5, NULL),
(52, '2026-04-04 15:13:43', '5dYpClldlABxj7W', 'T00052', 5, NULL),
(53, '2026-12-01 08:00:00', 'JuBAE1AoS4BK734', 'T00053', 5, NULL),
(54, '2026-04-04 15:59:19', 'mlLLk8fV2tIIfs2', 'T00054', 2, NULL),
(55, '2026-04-04 16:01:29', 'ojA/6AuiRFS/Jxn', 'T00055', 2, NULL),
(56, '2026-04-04 17:34:13', 'QXoim2zb7YUjbyD', 'T00056', 4, NULL),
(57, '2026-04-05 10:08:45', 'lR+WvvP7L3vu/oT', 'T00057', 2, NULL),
(58, '2026-04-05 15:50:03', 'S/+osMxy9vefmz2', 'T00058', 5, NULL),
(59, '2026-04-05 16:23:43', 'jxc181WEMTPxZLf', 'T00059', 2, NULL),
(60, '2026-04-05 16:28:14', 'BmEXYqvueErM3zT', 'T00060', 3, NULL),
(61, '2026-04-07 11:03:25', '5hkojk3VtgRJ+Gk', 'T00061', 2, NULL),
(62, '2026-04-07 11:26:21', 'WG+16xkt19pbm6P', 'T00062', 4, NULL),
(63, '2026-04-07 14:44:08', 'L7n5h4BR3CzDqBl', 'T00063', 5, NULL),
(64, '2026-04-07 15:14:41', 'kpXG+jNhDE54b2F', 'T00064', 2, NULL),
(65, '2026-04-07 17:55:23', '32OyFs6ISu+6s/G', 'T00065', 4, NULL),
(66, '2026-04-08 11:42:40', 'd2RyKmvACYNcMrR', 'T00066', 4, NULL),
(67, '2026-04-08 13:52:02', 'FNeZvLXOBioVIF6', 'T00067', 3, NULL),
(68, '2026-04-09 12:24:00', 'ENy67vtHxkpC9bC', 'T00068', 3, NULL),
(69, '2026-04-09 12:45:17', '4onOtKAEMEycTkP', 'T00069', 2, NULL),
(70, '2026-04-09 13:04:57', 'Em5zRKJJ0cWaAj4', 'T00070', 5, NULL),
(71, '2026-04-09 15:03:03', '/QFvdc8eAQ/f45J', 'T00071', 3, NULL),
(72, '2026-04-09 15:34:17', 'RvniORBtjsoBOiL', 'T00072', 3, NULL),
(73, '2026-04-09 16:32:18', '6hUuTb/blm7kI+D', 'T00073', 4, NULL),
(74, '2026-04-09 16:42:08', 'AW8xiKScE4FY+2z', 'T00074', 2, NULL),
(75, '2026-04-10 11:51:55', 'GGmMb3ToaLJAxPE', 'T00075', 2, NULL),
(76, '2026-04-10 12:17:39', '9Ul2FVDmYtiAGRR', 'T00076', 3, NULL),
(77, '2026-04-10 12:27:17', 'R72rxJNJeookv2j', 'T00077', 3, NULL),
(78, '2026-04-10 16:26:21', 'AiA8QKWkHB28woZ', 'T00078', 3, NULL),
(79, '2026-04-10 16:31:04', '5u6o6UPBjaYTFhu', 'T00079', 2, NULL),
(80, '2026-04-10 17:02:18', '6r2Ob98Rhx/taFt', 'T00080', 2, NULL),
(81, '2026-04-11 10:24:55', 'XEg1g9q4hl3xlxW', 'T00081', 3, NULL),
(82, '2026-04-11 10:42:14', 'a1K/UugmiYNEr5f', 'T00082', 4, NULL),
(83, '2026-04-11 10:48:01', 'nnJpT/WFQJE0leY', 'T00083', 4, NULL),
(84, '2026-04-11 12:08:42', 'Mv/dUYeK7+Lbine', 'T00084', 3, NULL),
(85, '2026-04-11 13:23:18', 'DhrqKjZUgr/HGcy', 'T00085', 5, NULL),
(86, '2026-04-11 13:25:07', 'MFBlynV3ehpc0MY', 'T00086', 3, NULL),
(87, '2026-04-11 13:49:41', 'OMf0YcuSIRkj0r9', 'T00087', 2, NULL),
(88, '2026-04-11 15:39:20', 'z71xlyvcIWyql88', 'T00088', 5, NULL),
(89, '2026-04-11 17:02:18', 'grWu1PneQnWsPrO', 'T00089', 2, NULL),
(90, '2026-04-12 10:10:28', 'ESmjhSz2iRQ+007', 'T00090', 3, NULL),
(91, '2026-04-12 10:29:39', 'c0Ournf1aPxbszx', 'T00091', 2, NULL),
(92, '2026-04-12 10:37:04', 'aI3AgStj7gsukE/', 'T00092', 4, NULL),
(93, '2026-04-12 14:29:28', 'dqdiOaHxftnCU4G', 'T00093', 5, NULL),
(94, '2026-04-12 17:22:37', 'QdseLBnFgZ1kHSW', 'T00094', 5, NULL),
(95, '2026-04-12 17:26:56', '/zqlFS2Fe9nBx5v', 'T00095', 4, NULL),
(96, '2026-04-12 17:38:30', 'zprzYLlXWFjEEU/', 'T00096', 2, NULL),
(97, '2026-04-14 11:46:31', '4nmgDWgYy9iwggJ', 'T00097', 2, NULL),
(98, '2026-04-14 12:04:38', 'oi3h9e6o0wkZYPq', 'T00098', 4, NULL),
(99, '2026-04-14 12:41:55', 'dNUU1tA9AN2OzK6', 'T00099', 5, NULL),
(100, '2026-04-14 14:53:40', 'SwkiMIr/0VGsbn9', 'T00100', 3, NULL),
(101, '2026-04-14 15:14:01', 'mTC+7Vb5EH8Fili', 'T00101', 5, NULL),
(102, '2026-04-14 15:38:09', 'J2aAYjMk9iQYKK7', 'T00102', 2, NULL),
(103, '2026-04-14 15:42:18', 'L7p/imWy8waVLOM', 'T00103', 2, NULL),
(104, '2026-04-14 17:54:23', 'XCm+9E7sD09ZamV', 'T00104', 3, NULL),
(105, '2026-04-15 10:09:10', 'zcXl/X4Qsyb+6Xs', 'T00105', 5, NULL),
(106, '2026-04-15 11:27:06', 'ip0YnDn7il0kM+D', 'T00106', 2, NULL),
(107, '2026-04-15 11:53:46', 'r8xTawLD3QG3NuH', 'T00107', 3, NULL),
(108, '2026-04-15 13:36:33', 'er78sfOW3dqsbwF', 'T00108', 5, NULL),
(109, '2026-04-16 11:08:48', 'JkjMQZ2GMWtVaUM', 'T00109', 5, NULL),
(110, '2026-04-16 13:34:47', 'lQgaUfoNA9tXxVP', 'T00110', 2, NULL),
(111, '2026-04-16 15:35:05', 'zkFGZASPoK9sg1J', 'T00111', 4, NULL),
(112, '2026-04-16 16:07:29', 'qCPeWm7Q551Gg1A', 'T00112', 2, NULL),
(113, '2026-04-16 17:55:07', 'XHFpZjnNGuduRKy', 'T00113', 4, NULL),
(114, '2026-04-17 10:58:14', 'EqvKtregnR5ta+z', 'T00114', 4, NULL),
(115, '2026-04-17 11:00:13', 'SE7TPy0orja1rkB', 'T00115', 5, NULL),
(116, '2026-04-17 13:03:17', '3HHW5OzOzbQsBG2', 'T00116', 5, NULL),
(117, '2026-04-17 14:14:25', '/jjkB+4P6MIfv55', 'T00117', 2, NULL),
(118, '2026-04-17 14:20:47', 'xU/0sRVQbrrTlfF', 'T00118', 5, NULL),
(119, '2026-04-17 16:06:48', 'feNJ9KGRhiBFmpK', 'T00119', 3, NULL),
(120, '2026-04-17 16:29:37', 'Lq1NVZrrMQ8HcnK', 'T00120', 4, NULL),
(121, '2026-04-17 16:32:47', 'k2ebGBfkO9j5L+Q', 'T00121', 5, NULL),
(122, '2026-04-17 17:40:42', '94ttL2CJsxgmzCP', 'T00122', 4, NULL),
(123, '2026-04-18 10:14:13', 'xsJa+iG3G88GA+A', 'T00123', 3, NULL),
(124, '2026-04-18 12:08:30', 'u3Uk1Y5cKCSyTNI', 'T00124', 3, NULL),
(125, '2026-04-18 12:48:50', 'KLAxEKI/a8UsPxd', 'T00125', 5, NULL),
(126, '2026-04-18 15:27:20', 'k2mf0FzIPcZSx46', 'T00126', 4, NULL),
(127, '2026-04-18 15:54:22', '/50Jmg8taWElWw9', 'T00127', 2, NULL),
(128, '2026-04-18 16:18:16', 'gTAth+H9U9PmbjF', 'T00128', 3, NULL),
(129, '2026-04-18 16:22:27', 'q/45xhdfyxhWBx0', 'T00129', 2, NULL),
(130, '2026-04-19 10:28:38', 'G1Z0j/2ZZ3Jo7kg', 'T00130', 5, NULL),
(131, '2026-04-19 10:42:21', 'gOyOcDBIFXcdNUD', 'T00131', 5, NULL),
(132, '2026-04-19 13:40:13', 'MvcQxi6zWKNvy7i', 'T00132', 3, NULL),
(133, '2026-04-19 15:34:57', 'nNjK8qLUcHsxeJ5', 'T00133', 4, NULL),
(134, '2026-04-19 16:17:29', 'X0YGigHI7p1uLXQ', 'T00134', 4, NULL),
(135, '2026-04-21 10:06:16', '2Q+gYdQbURLCy6j', 'T00135', 5, NULL),
(136, '2026-04-21 12:17:18', 'Wr/7QQ0rWPubnVx', 'T00136', 2, NULL),
(137, '2026-04-21 13:12:12', 'lZDwyTgyb0YZE/4', 'T00137', 2, NULL),
(138, '2026-04-21 13:27:37', 'ILkFRCH90HSrOfE', 'T00138', 4, NULL),
(139, '2026-04-21 16:14:11', 'WB3hKm6LYFI3xiu', 'T00139', 3, NULL),
(140, '2026-04-22 11:17:49', 'To0Fz257Tal9eiJ', 'T00140', 4, NULL),
(141, '2026-04-22 12:40:10', 'd/CTopgpPy8Jcjb', 'T00141', 2, NULL),
(142, '2026-04-22 14:43:43', 'd4GtKmMQF7bprsA', 'T00142', 3, NULL),
(143, '2026-04-22 15:10:46', 'It5NoMCNVre0CqY', 'T00143', 5, NULL),
(144, '2026-04-23 10:54:21', 'w42MfEC+rYC8OtD', 'T00144', 5, NULL),
(145, '2026-04-23 12:02:02', 'xNHV3gfLaahhZNU', 'T00145', 2, NULL),
(146, '2026-04-23 12:23:44', 'lKomEWgl1rlgIWL', 'T00146', 3, NULL),
(147, '2026-04-23 13:57:49', 'UalL+/5J5BD1s8A', 'T00147', 5, NULL),
(148, '2026-04-23 17:07:41', 'QQo7mNlkUcpaXLb', 'T00148', 4, NULL),
(149, '2026-04-24 10:21:51', 'IMaZqyZeusBqn2d', 'T00149', 4, NULL),
(150, '2026-04-24 12:34:25', 'xR+LXq5NVwjoTvQ', 'T00150', 2, NULL),
(151, '2026-04-24 14:49:16', 'XKHOz3HtO7L2wz4', 'T00151', 2, NULL),
(152, '2026-04-24 16:38:38', 'NVlwzhfnDf9ATY3', 'T00152', 4, NULL),
(153, '2026-04-24 17:19:10', '4SVxI3FoCCUTgAD', 'T00153', 3, NULL),
(154, '2026-04-25 10:40:38', 'WxkkqhTk+gMJR5G', 'T00154', 3, NULL),
(155, '2026-04-25 16:22:27', 'XjmFSg+xtQYR2dv', 'T00155', 2, NULL),
(156, '2026-04-25 17:23:43', 'Hhu6HEMiD9WGbB+', 'T00156', 2, NULL),
(157, '2026-04-26 10:58:25', 'GIFSQIEnDHt3OzF', 'T00157', 3, NULL),
(158, '2026-04-26 14:46:56', 'oBgheBa8IurnQsi', 'T00158', 2, NULL),
(159, '2026-04-28 11:28:11', 'cSzO2Js3M3jmMbT', 'T00159', 2, NULL),
(160, '2026-04-28 12:04:33', 'Xo5huEHDBsRW9TI', 'T00160', 3, NULL),
(161, '2026-04-28 14:07:56', 'b6nXoiqvKfmMCVR', 'T00161', 4, NULL),
(162, '2026-04-28 14:20:38', 'FdbEJimCjlEm6XH', 'T00162', 3, NULL),
(163, '2026-04-29 10:35:59', 'ZHIbz7p0fubB0pS', 'T00163', 4, NULL),
(164, '2026-04-29 11:00:03', '4BIEbBN8fdsJ9eY', 'T00164', 4, NULL),
(165, '2026-04-29 11:32:47', 'k3yRfpcz/C+INQ9', 'T00165', 3, NULL),
(166, '2026-04-29 13:47:35', 'Srd4pgo1Kv6Q1Vd', 'T00166', 2, NULL),
(167, '2026-04-29 13:50:31', 'zUAgP4MgSpSyuBE', 'T00167', 3, NULL),
(168, '2026-04-29 13:52:13', 'wcALPg6hQFODGYS', 'T00168', 3, NULL),
(169, '2026-04-29 16:27:11', 'NF2xkhA7IWqTtyN', 'T00169', 5, NULL),
(170, '2026-04-29 16:49:52', 'H4NdwbHGrSqixV+', 'T00170', 3, NULL),
(171, '2026-04-29 17:05:48', 'nVk/QI9nyPQWRPX', 'T00171', 3, NULL),
(172, '2026-04-29 17:28:39', 'Pow4p4qWghZZrhq', 'T00172', 2, NULL),
(173, '2026-04-30 11:03:10', 'FjXkgfo1jRDZUXj', 'T00173', 5, NULL),
(174, '2026-04-30 13:26:19', '33d0F/tzOIBP+FW', 'T00174', 4, NULL),
(175, '2026-04-30 13:55:43', '/TyS5E5WDr4aw3+', 'T00175', 4, NULL),
(176, '2026-04-30 15:19:21', 'GNLYAeBS8Y8lwiF', 'T00176', 3, NULL),
(177, '2026-04-30 16:26:38', 'nFjAYfJJf8guTSs', 'T00177', 2, NULL),
(178, '2026-04-30 16:59:04', 'wGcUdiEAV4nEyNW', 'T00178', 3, NULL),
(179, '2026-04-30 17:58:03', '5lvTuimynG49T65', 'T00179', 5, NULL),
(180, '2026-05-01 10:57:48', '5tbUIweCWOO9rV2', 'T00180', 3, NULL),
(181, '2026-05-01 14:12:11', 'mq5LMFGcbKQ3xpg', 'T00181', 3, NULL),
(182, '2026-05-01 16:05:58', 'IcgQwt16eglK+QB', 'T00182', 3, NULL),
(183, '2026-05-02 12:20:54', 'vMgYVdcbLEtpp6G', 'T00183', 4, NULL),
(184, '2026-05-02 12:20:59', 'PolqDcY3RHDtx2f', 'T00184', 5, NULL),
(185, '2026-05-02 17:02:08', '1y4NbpKd0uwZP92', 'T00185', 4, NULL),
(186, '2026-05-03 12:11:53', 'MSumsArvxg2Vs3N', 'T00186', 3, NULL),
(187, '2026-05-03 13:08:30', 'LgSdkUVjUxUzSUV', 'T00187', 3, NULL),
(188, '2026-05-03 13:55:10', 'IKC537N9NMoE8qL', 'T00188', 2, NULL),
(189, '2026-05-03 14:12:59', 'XZRFHtHwlorrKSr', 'T00189', 5, NULL),
(190, '2026-05-03 16:45:50', 'cUzgDe2C8tX/Lew', 'T00190', 5, NULL),
(191, '2026-05-03 16:50:24', 'bZT1Drq6t4sRRWX', 'T00191', 2, NULL),
(192, '2026-05-03 17:47:38', 'WViN24pQvNH4WzI', 'T00192', 5, NULL),
(193, '2026-05-03 17:59:45', 'dFqm7poK/7e0K3p', 'T00193', 2, NULL),
(194, '2026-05-05 10:38:20', 'IDcHEeopakd4v/8', 'T00194', 5, NULL),
(195, '2026-05-05 14:06:37', '/TSbi+UrIqn6YeQ', 'T00195', 4, NULL),
(196, '2026-05-05 14:28:57', '6kLtGOZnFyRE/lI', 'T00196', 4, NULL),
(197, '2026-05-05 15:26:44', '3Q2EHLMMNV3V00t', 'T00197', 3, NULL),
(198, '2026-05-05 15:59:45', '7Frj9ivSym4H9Kw', 'T00198', 3, NULL),
(199, '2026-05-05 17:22:33', '/oylswuvy4FXTXQ', 'T00199', 2, NULL),
(200, '2026-05-05 17:35:45', 'XDtfcWsRAz3QB0c', 'T00200', 5, NULL),
(201, '2026-05-06 10:25:40', 'i7KIE83Sei6PVn7', 'T00201', 5, NULL),
(202, '2026-05-06 11:49:52', '/468hGIs18MzcjH', 'T00202', 3, NULL),
(203, '2026-05-06 13:33:11', '+oKwnY3yZXmRrIc', 'T00203', 4, NULL),
(204, '2026-05-06 15:10:16', 'o+V/6ONB2iHzJZP', 'T00204', 2, NULL),
(205, '2026-05-06 17:22:46', 'HlCPmQcdvGnVwhH', 'T00205', 5, NULL),
(206, '2026-05-06 17:29:20', '2NQ6ieJBrj7idOO', 'T00206', 4, NULL),
(207, '2026-05-07 11:18:32', 'kunwQCdAF39jm4J', 'T00207', 3, NULL),
(208, '2026-05-07 11:32:40', 'lgsXwtBJRgXX/So', 'T00208', 5, NULL),
(209, '2026-05-07 12:10:42', 'rQfGEVvoVEw4Q+A', 'T00209', 4, NULL),
(210, '2026-05-07 13:10:29', 'tJ/mkIh2U3qiF1W', 'T00210', 5, NULL),
(211, '2026-05-07 16:10:08', 'Fa2TZz4aumolrxb', 'T00211', 2, NULL),
(212, '2026-05-08 10:15:45', '6tpZkBeRPN8SdlS', 'T00212', 3, NULL),
(213, '2026-05-08 11:10:00', 'bHlZ7B8XOiComGL', 'T00213', 4, NULL),
(214, '2026-05-08 12:24:34', 'zSMSUc7eRMxdV80', 'T00214', 5, NULL),
(215, '2026-05-08 14:25:35', '5AB1mgzl3Iz8k0E', 'T00215', 3, NULL),
(216, '2026-05-08 16:35:31', 'oCFNU3tnS+wTQn9', 'T00216', 3, NULL),
(217, '2026-05-08 16:56:53', 'sVMhI3xpZaGb6U9', 'T00217', 2, NULL),
(218, '2026-05-08 17:33:41', 'QUG1fc9fLg1OhKG', 'T00218', 2, NULL),
(219, '2026-05-08 17:44:30', 'uKolOY/vBvdzw89', 'T00219', 4, NULL),
(220, '2026-05-09 10:35:51', 'jPWpbtCMBFt+h3I', 'T00220', 3, NULL),
(221, '2026-05-09 10:53:25', '+HHzfUsaxeeZaqU', 'T00221', 5, NULL),
(222, '2026-05-09 11:55:40', 'ASwcEsLPCZMUnm/', 'T00222', 2, NULL),
(223, '2026-05-09 11:58:06', 'ksYMS1xDhhQNxe8', 'T00223', 4, NULL),
(224, '2026-05-09 14:00:45', 'rBZnJ/kl7V29XR8', 'T00224', 3, NULL),
(225, '2026-05-09 16:01:11', 'Yz2Ifm8kXqa5lfV', 'T00225', 4, NULL),
(226, '2026-05-09 16:20:18', 'nu3YKzDmHbSOnuh', 'T00226', 4, NULL),
(227, '2026-05-10 10:16:24', 'I3HiR7UY75/Ey3S', 'T00227', 3, NULL),
(228, '2026-05-10 10:46:29', '5I34Q3ceRcGXzKU', 'T00228', 4, NULL),
(229, '2026-05-10 12:11:05', 'G6pZJyST4n22IjJ', 'T00229', 3, NULL),
(230, '2026-05-10 14:29:15', '8udbmjFuuKQge2Y', 'T00230', 4, NULL),
(231, '2026-05-12 11:47:48', 'Bda7Ws2eBLnWDuj', 'T00231', 5, NULL),
(232, '2026-05-12 13:30:13', 'K4NqLqvL9uBGpfu', 'T00232', 3, NULL),
(233, '2026-05-12 13:36:24', '0gHdOYGkA+RYejH', 'T00233', 2, NULL),
(234, '2026-05-12 14:43:48', '+j8+1CfH1ZofUHx', 'T00234', 4, NULL),
(235, '2026-05-12 15:39:48', 'jbwL6WPzEqUwQGx', 'T00235', 4, NULL),
(236, '2026-05-13 13:08:09', 'JhIw/W1rHbX6vRe', 'T00236', 5, NULL),
(237, '2026-05-13 13:17:35', 'ChVyWXhhvrgqxSW', 'T00237', 3, NULL),
(238, '2026-05-13 14:14:23', 'OjoqdEIYWvsUO74', 'T00238', 2, NULL),
(239, '2026-05-13 15:43:36', '0JnvoN4KIQoQ733', 'T00239', 2, NULL),
(240, '2026-05-13 16:35:32', 'rGXSb1leBiOwRzG', 'T00240', 2, NULL),
(241, '2026-05-14 12:01:02', 'DheN+pE1tw2gQSu', 'T00241', 3, NULL),
(242, '2026-05-14 15:14:24', 'YtGNUcz49NEI7qN', 'T00242', 4, NULL),
(243, '2026-05-14 16:32:02', 'mMcNqG0VpFnzfld', 'T00243', 3, NULL),
(244, '2026-05-14 17:06:08', 'UyVUmDzk0BCtK+x', 'T00244', 4, NULL),
(245, '2026-05-14 17:07:16', '/ea9AZ0jM9vedKr', 'T00245', 5, NULL),
(246, '2026-05-15 10:50:12', 'V+Q/4F31+hOQyf8', 'T00246', 4, NULL),
(247, '2026-05-15 12:55:16', 'Wp1BNbM27lhxkD/', 'T00247', 4, NULL),
(248, '2026-05-15 12:56:41', 'JOC7vZ1td95IXn+', 'T00248', 5, NULL),
(249, '2026-05-15 14:20:18', 'zT0pD3kjvFGeY4M', 'T00249', 5, NULL),
(250, '2026-05-15 14:59:35', 'Rnnpyod8KsI+Xbu', 'T00250', 4, NULL),
(251, '2026-05-16 12:34:20', 'r7iAbWkDAodb70U', 'T00251', 3, NULL),
(252, '2026-05-16 14:32:31', '5HhitX+qhgVJeMp', 'T00252', 5, NULL),
(253, '2026-05-16 14:35:08', 'GNpEgkcR7pnNGq1', 'T00253', 4, NULL),
(254, '2026-05-16 14:48:45', 'dZoqAwyCYSHE+UX', 'T00254', 5, NULL),
(255, '2026-05-16 15:15:16', 'WVQe+H1CiimMEm7', 'T00255', 2, NULL),
(256, '2026-05-16 16:58:15', 'EiB2MZww4DUgNHH', 'T00256', 2, NULL),
(257, '2026-05-16 17:05:57', 'YEX5KQctHagc616', 'T00257', 2, NULL),
(258, '2026-05-17 17:19:29', 'X66qrRHUlRfZdG4', 'T00258', 2, NULL),
(259, '2026-05-19 10:08:32', '+jbso+/rWKqTZl7', 'T00259', 4, NULL),
(260, '2026-05-19 10:37:47', 'EsO0Y+0j4HmrWlk', 'T00260', 2, NULL),
(261, '2026-05-19 11:02:27', 'I99C7Kdb+mja3u+', 'T00261', 3, NULL),
(262, '2026-05-19 11:22:27', 'kIVPx+JobRwzbUz', 'T00262', 2, NULL),
(263, '2026-05-19 12:35:46', '87lh0QThOo/go4S', 'T00263', 3, NULL),
(264, '2026-05-20 10:46:50', '5XUXlqcg+Kuk4Qi', 'T00264', 2, NULL),
(265, '2026-05-20 11:40:52', '4w2K3KGN37n44iy', 'T00265', 3, NULL),
(266, '2026-05-20 12:01:16', 'P9K1YRAfYUFbtWU', 'T00266', 3, NULL),
(267, '2026-05-20 12:12:52', 'k4AuRDwcSlRyWIX', 'T00267', 4, NULL),
(268, '2026-05-20 13:08:30', 'UTjB4lc8SXnTkzN', 'T00268', 5, NULL),
(269, '2026-05-20 13:28:23', 'jXuYMCj+fA9Rh0v', 'T00269', 4, NULL),
(270, '2026-05-20 14:02:17', 'JCErJ4/E7+RdIha', 'T00270', 3, NULL),
(271, '2026-05-20 17:56:22', 'gjE6wzXPJOq0Hdd', 'T00271', 2, NULL),
(272, '2026-05-21 11:21:01', 'tdSka5apBnZUWJF', 'T00272', 3, NULL),
(273, '2026-05-21 14:10:49', 'ozcY5Q2y78XIcmN', 'T00273', 2, NULL),
(274, '2026-05-21 14:54:45', 'ChrUWlW9TySbWh9', 'T00274', 3, NULL),
(275, '2026-05-21 15:33:57', 'dCiR0XrU8voysbu', 'T00275', 4, NULL),
(276, '2026-05-21 17:00:00', '7xql9Q3sdNm72G7', 'T00276', 5, NULL),
(277, '2026-05-22 10:48:43', 'JTbz3kPCZlXsmQd', 'T00277', 5, NULL),
(278, '2026-05-22 13:29:22', 'yg25oK8w9CGR2wL', 'T00278', 2, NULL),
(279, '2026-05-22 15:04:25', 'eeVEeA/Vi1sPwG5', 'T00279', 3, NULL),
(280, '2026-05-22 15:14:40', 'FLrpo4zZ/RyfCxM', 'T00280', 3, NULL),
(281, '2026-05-22 16:05:46', 'o3yOboPgumHZFQo', 'T00281', 5, NULL),
(282, '2026-05-22 16:21:52', 'E7IsOOQqIcMYd/0', 'T00282', 4, NULL),
(283, '2026-05-23 10:35:12', 'bKR9gaS2w0KUmTP', 'T00283', 4, NULL),
(284, '2026-05-23 11:12:08', 'OnPg88dcGvMwEKj', 'T00284', 3, NULL),
(285, '2026-05-23 11:21:38', 'RelpHEtRerpuKfj', 'T00285', 5, NULL),
(286, '2026-05-23 11:45:09', '0ttRGC+/W9uPD9A', 'T00286', 4, NULL),
(287, '2026-05-23 11:46:12', 'vRa/9SQyR8FJiM/', 'T00287', 4, NULL),
(288, '2026-05-23 15:49:09', 'nwC+MAYs+txPr3L', 'T00288', 5, NULL),
(289, '2026-05-23 16:02:20', 'qvV4mvxIZ8dWP2u', 'T00289', 4, NULL),
(290, '2026-05-23 16:44:09', 'sTC8MJndVVY5/0H', 'T00290', 5, NULL),
(291, '2026-05-23 17:01:39', 'Xr6WE/w6QH+er7V', 'T00291', 4, NULL),
(292, '2026-05-24 12:24:29', 'U+mexmdI/FoPAjm', 'T00292', 4, NULL),
(293, '2026-05-24 12:26:31', '9UAuZU9qhuJh0z6', 'T00293', 3, NULL),
(294, '2026-05-24 13:51:47', '8VsXDsb9oOdshrx', 'T00294', 2, NULL),
(295, '2026-05-24 14:14:51', '8yW84vBrrFQKnCn', 'T00295', 3, NULL),
(296, '2026-05-24 14:16:54', 'Nx1G8T9tYOpdL2I', 'T00296', 2, NULL),
(297, '2026-05-24 14:42:31', '3E1HVi8U3IKXQ32', 'T00297', 2, NULL),
(298, '2026-05-24 15:01:11', 'qWCKEHOmtPHBKvu', 'T00298', 3, NULL),
(299, '2026-05-24 17:48:17', 'Hzmys61C7Ua+c48', 'T00299', 3, NULL),
(300, '2026-05-26 11:17:56', 'x4+0EktlyMZOYE5', 'T00300', 2, NULL),
(301, '2026-05-26 15:24:17', 'hvCMSj5aUEXIIO9', 'T00301', 2, NULL),
(302, '2026-05-26 16:36:43', 'uPmhPh6L+ffWU4Q', 'T00302', 5, NULL),
(303, '2026-05-26 17:23:37', 'OBThlqRMi4Cp6oP', 'T00303', 2, NULL),
(304, '2026-05-26 17:35:41', '/8oiXiXNKu7qTZL', 'T00304', 4, NULL),
(305, '2026-05-26 17:39:54', '9zCzeKzBzW5dFHv', 'T00305', 3, NULL),
(306, '2026-05-27 10:16:24', 'VGkDzEM9fJ9XCsK', 'T00306', 3, NULL),
(307, '2026-05-27 10:39:05', '4l7eD7oaTWFiaPm', 'T00307', 4, NULL),
(308, '2026-05-27 11:01:47', 'WyMn2VhMHFhXVRX', 'T00308', 2, NULL),
(309, '2026-05-27 11:22:49', 'zOZ+joHYijWUp68', 'T00309', 2, NULL),
(310, '2026-05-27 11:29:08', 'tvBRuTgJHNQBwz8', 'T00310', 2, NULL),
(311, '2026-05-27 12:06:03', '7TF9PTFIG9/D4zb', 'T00311', 5, NULL),
(312, '2026-05-27 12:45:20', 'Mi+s9WXgOdKEZEC', 'T00312', 5, NULL),
(313, '2026-05-27 13:53:01', '5gBREmQUXtNnSZr', 'T00313', 3, NULL),
(314, '2026-05-27 14:10:50', '+XelwcJHzNLxZGL', 'T00314', 2, NULL),
(315, '2026-05-27 14:49:49', 'opH4YAz441/1Xsi', 'T00315', 3, NULL),
(316, '2026-05-27 15:10:41', 'wZXZzII9tluzGFO', 'T00316', 3, NULL),
(317, '2026-05-27 15:25:32', 'ZM8CJYoV4sawsTv', 'T00317', 3, NULL),
(318, '2026-05-27 16:31:09', 'kksGQRMwNoVMT2o', 'T00318', 4, NULL),
(319, '2026-05-27 16:58:46', 'bnGGHHcivvPGkvG', 'T00319', 3, NULL),
(320, '2026-05-28 10:05:40', '1SRF8fasCtFZJhu', 'T00320', 2, NULL),
(321, '2026-05-28 11:23:42', '0p+9PGbhoh6Cb24', 'T00321', 5, NULL),
(322, '2026-05-28 12:07:42', 'B2njmKtIxzUV6wW', 'T00322', 4, NULL),
(323, '2026-05-28 17:07:52', 'jv41vtEqdxEA71A', 'T00323', 4, NULL),
(324, '2026-05-29 13:21:41', 'tHPIFc0d7K7B2vR', 'T00324', 5, NULL),
(325, '2026-05-29 14:20:07', 'lpc5Imlyu8ZId9Z', 'T00325', 5, NULL),
(326, '2026-05-29 17:51:18', 'asI364df9Z00yaY', 'T00326', 2, NULL),
(327, '2026-05-30 11:01:04', 'JREhCwxONWfSUCX', 'T00327', 2, NULL),
(328, '2026-05-30 12:37:16', '90PCEWpqKt9JthP', 'T00328', 5, NULL),
(329, '2026-05-31 10:08:47', 'SwGlUgetaIv8NaG', 'T00329', 4, NULL),
(330, '2026-05-31 11:05:10', 'EPJ5oWVY26T1ReB', 'T00330', 2, NULL),
(331, '2026-05-31 11:10:15', 'MlOHfhL5jdUbYg0', 'T00331', 5, NULL),
(332, '2026-05-31 11:31:29', 'v+U273xHWapHV0E', 'T00332', 5, NULL),
(333, '2026-05-31 13:27:07', 'LQgaTsOdH8BULOD', 'T00333', 2, NULL),
(334, '2026-05-31 13:46:03', 'cQJLoqBshLKUqim', 'T00334', 2, NULL),
(335, '2026-05-31 15:39:44', 'CsVehP2k72h2rmm', 'T00335', 4, NULL),
(336, '2026-05-31 15:48:25', 'L7Agb7CYlfq6YZ7', 'T00336', 5, NULL),
(337, '2026-06-02 11:08:05', 'YMWTZ+MJ856CYCr', 'T00337', 2, NULL),
(338, '2026-06-02 14:58:21', 'OFfGaMjpynHzwkm', 'T00338', 3, NULL),
(339, '2026-06-02 16:31:01', 'J0jHExBtK1qDG13', 'T00339', 3, NULL),
(340, '2026-06-02 17:28:05', 'TeYbS4tHGvOkzxH', 'T00340', 5, NULL),
(341, '2026-06-02 17:29:27', '/V+Ij85XTVcBJ4e', 'T00341', 2, NULL),
(342, '2026-06-02 17:42:27', 'Q3RwnhrIPInNDZI', 'T00342', 3, NULL),
(343, '2026-06-03 10:22:32', 'rTivR6S8wmjITVI', 'T00343', 2, NULL),
(344, '2026-06-03 10:35:37', 'yQW6DttVUPjZLLj', 'T00344', 2, NULL),
(345, '2026-06-03 11:41:23', '0bMwPK674MVd7qA', 'T00345', 4, NULL),
(346, '2026-06-03 13:07:54', 'Gyso+yfinDC325H', 'T00346', 3, NULL),
(347, '2026-06-03 13:14:08', 'BEVOgFjpGa+bEiM', 'T00347', 4, NULL),
(348, '2026-06-03 16:21:59', 'nwFqlv0LhU7EYzM', 'T00348', 4, NULL),
(349, '2026-06-03 17:04:45', 'vBKzdtfoo82sxOZ', 'T00349', 3, NULL),
(350, '2026-06-04 11:49:17', 'tJhUs1QQ+CzL4VE', 'T00350', 2, NULL),
(351, '2026-06-04 13:51:27', 'TeyZT7hUgsjgxMg', 'T00351', 4, NULL),
(352, '2026-06-04 15:29:31', 'yi4rV2dmwTS/68Q', 'T00352', 5, NULL),
(353, '2026-06-05 11:16:12', 'H30d9kVabNm60Ch', 'T00353', 2, NULL),
(354, '2026-06-05 14:53:37', 'GAJdqfeZVNS1Nx7', 'T00354', 5, NULL),
(355, '2026-06-05 15:35:36', 'nfO5PbCnQI608Ya', 'T00355', 4, NULL),
(356, '2026-06-05 16:26:49', '41lflZNWX1ytORZ', 'T00356', 2, NULL),
(357, '2026-06-05 17:14:34', 'n3eE22uQC3aMIAU', 'T00357', 4, NULL),
(358, '2026-06-05 17:38:56', '/GwytvEiytwkTTW', 'T00358', 3, NULL),
(359, '2026-06-05 17:41:34', '80lERu1JwcNx4fR', 'T00359', 5, NULL),
(360, '2026-06-06 11:22:59', 'dfRlhYicC/GHxyU', 'T00360', 2, NULL),
(361, '2026-06-06 11:24:32', '8aMmkovraAuuM37', 'T00361', 3, NULL),
(362, '2026-06-06 11:41:55', 'rl5tBREybvm0fGw', 'T00362', 5, NULL),
(363, '2026-06-06 13:17:21', 'dxu6N+1O/6iifsJ', 'T00363', 2, NULL),
(364, '2026-06-06 13:19:07', 'p5Z9bWqCqQO4nsD', 'T00364', 4, NULL),
(365, '2026-06-06 13:44:45', '5znJJP3dKPQJTgy', 'T00365', 2, NULL),
(366, '2026-06-06 14:44:55', 'z2wjaFmoeOMMbho', 'T00366', 5, NULL),
(367, '2026-06-06 17:44:53', '5de/bB/Rqmin6NM', 'T00367', 3, NULL),
(368, '2026-06-06 17:56:44', 'skZmcQPR6hFXPco', 'T00368', 4, NULL),
(369, '2026-06-07 10:00:19', 'Z0qOlQ64MsJGJqB', 'T00369', 2, NULL),
(370, '2026-06-07 11:52:54', 'E/8WpMugd0oVs0l', 'T00370', 3, NULL),
(371, '2026-06-07 11:54:14', 'eLLd70O+pvH5ELT', 'T00371', 2, NULL),
(372, '2026-06-07 13:52:58', '40oscjha3+M6YDM', 'T00372', 2, NULL),
(373, '2026-06-07 14:26:53', 'rUUSeRIa0yZ1p/S', 'T00373', 4, NULL),
(374, '2026-06-07 14:36:17', 'Ge4ccgdoyh0Qvb1', 'T00374', 2, NULL),
(375, '2026-06-07 14:47:39', 'Gb4NZBikd8XfmvZ', 'T00375', 3, NULL),
(376, '2026-06-07 14:54:10', 'fVdeLJjBfA38mRF', 'T00376', 4, NULL),
(377, '2026-06-07 16:00:39', 'lZ/N3LJGMWBvanB', 'T00377', 5, NULL),
(378, '2026-06-07 16:55:39', 'E4d6MdAcbQ/0xET', 'T00378', 4, NULL),
(379, '2026-06-09 10:51:45', 'srYKV2xbbiY4FWD', 'T00379', 4, NULL),
(380, '2026-06-09 11:41:54', '5NZXpx0eiEYixvv', 'T00380', 4, NULL),
(381, '2026-06-09 11:43:08', 'SPDQ6IYukY5JIfk', 'T00381', 3, NULL),
(382, '2026-06-09 12:36:15', '6DjgzVQngvV/erb', 'T00382', 2, NULL),
(383, '2026-06-09 13:09:23', 'F1zBk9dFCs1QnEl', 'T00383', 5, NULL),
(384, '2026-06-09 13:19:49', '2SPXLhMcZ9EdbnZ', 'T00384', 5, NULL),
(385, '2026-06-09 14:42:26', 'abGDjvRYGfIhEsN', 'T00385', 2, NULL),
(386, '2026-06-09 14:52:11', 'SMZOQhWrxfZmMdQ', 'T00386', 4, NULL),
(387, '2026-06-09 16:11:48', 'UC3rla5SqVNJQw6', 'T00387', 5, NULL),
(388, '2026-06-09 16:19:36', 'Hubx9qOFsdZucDv', 'T00388', 2, NULL),
(389, '2026-06-09 16:44:16', 'Egmxe23ClkWUbVL', 'T00389', 5, NULL),
(390, '2026-06-09 17:20:59', 'WFiuz4AT63ria/e', 'T00390', 4, NULL),
(391, '2026-06-09 17:52:01', 'kRXwg5vvKdhGXFS', 'T00391', 5, NULL),
(392, '2026-06-10 10:25:21', 'YVLTuXdx0JHpjXN', 'T00392', 2, NULL),
(393, '2026-06-10 11:32:41', 'zXg4BxFZxjIA+JH', 'T00393', 5, NULL),
(394, '2026-06-10 11:50:36', 'zRh/kbPXMAqQxLu', 'T00394', 3, NULL),
(395, '2026-06-10 12:55:59', 'nK4E/fyT+27S08d', 'T00395', 3, NULL),
(396, '2026-06-10 13:16:42', 'CYaLccq4zdWBid0', 'T00396', 5, NULL),
(397, '2026-06-10 13:49:08', 'UXkeX7LStZS4hOf', 'T00397', 5, NULL),
(398, '2026-06-10 14:31:09', 'OtSgcLXuUq+zutc', 'T00398', 3, NULL),
(399, '2026-06-10 17:07:06', 'e7iCFwjTGN+D1Cv', 'T00399', 4, NULL),
(400, '2026-06-11 10:14:25', 'sXFYFcA6hT6CIzs', 'T00400', 4, NULL),
(401, '2026-06-11 13:14:01', 'Sms22t8q9CMSXtV', 'T00401', 4, NULL),
(402, '2026-06-11 13:27:41', 'P8DorYRmTZcMJ4c', 'T00402', 2, NULL),
(403, '2026-06-11 14:28:07', 'Uof/OFaEdCxfgEW', 'T00403', 2, NULL),
(404, '2026-06-11 17:01:05', 'r5cJkzXdmxUeb8K', 'T00404', 4, NULL),
(405, '2026-06-11 17:38:45', 'u2TUUP2oJvUYUZ5', 'T00405', 4, NULL),
(406, '2026-06-12 11:32:58', 'G/OAVTrXh0bRNrD', 'T00406', 2, NULL),
(407, '2026-06-12 12:13:21', 'F6hCynnWnYj8oAc', 'T00407', 3, NULL),
(408, '2026-06-12 15:05:35', 'e0Uiq66zKrDq/wx', 'T00408', 3, NULL),
(409, '2026-06-12 15:06:36', '5HwJH+nW0QmrjBt', 'T00409', 3, NULL),
(410, '2026-06-12 15:14:21', 'Iu4zFJ17Q38fe4i', 'T00410', 3, NULL),
(411, '2026-06-12 15:49:36', 'KD2FZcVFbpKFXRP', 'T00411', 3, NULL),
(412, '2026-06-12 16:08:38', 'FvBJFleqzQk1dHz', 'T00412', 2, NULL),
(413, '2026-06-12 17:57:53', 'IIMAEZL5WYsxYRM', 'T00413', 3, NULL),
(414, '2026-06-13 10:13:37', 'zpCINa2u2RlNeEp', 'T00414', 2, NULL),
(415, '2026-06-13 11:15:19', 'e/AAW2y85OQJFBy', 'T00415', 2, NULL),
(416, '2026-06-13 11:47:34', '/qmWBYtcPZLMkng', 'T00416', 4, NULL),
(417, '2026-06-13 12:15:17', 'J8DxvoAI/swVzYR', 'T00417', 3, NULL),
(418, '2026-06-13 12:28:04', 'nW8Y+ry73wE3Okt', 'T00418', 3, NULL),
(419, '2026-06-13 12:29:58', '6T2LtrSZbY3IxBz', 'T00419', 2, NULL),
(420, '2026-06-13 14:20:07', 'z68DG89RNnWUnYS', 'T00420', 2, NULL),
(421, '2026-06-13 15:56:19', 's/HiXHuHLlikqPf', 'T00421', 2, NULL),
(422, '2026-06-13 16:17:04', 'DXnL/cPkGtEJ/91', 'T00422', 3, NULL),
(423, '2026-06-13 16:36:25', 'Arwad7e6qFzkP4x', 'T00423', 5, NULL),
(424, '2026-06-13 16:39:25', '5FpjCEtyHq5O0U2', 'T00424', 4, NULL),
(425, '2026-06-13 16:44:53', 'qhPzFANhAyurtof', 'T00425', 2, NULL),
(426, '2026-06-13 17:39:03', 'l0mtsN+b2xt6U4u', 'T00426', 3, NULL),
(427, '2026-06-14 11:08:09', 'Vwkh7RyQ3mi6Uor', 'T00427', 3, NULL),
(428, '2026-06-14 11:53:45', 'owqdceuPpo4pMa4', 'T00428', 4, NULL),
(429, '2026-06-14 13:23:20', 'tXIgfumJIH1LXpR', 'T00429', 5, NULL),
(430, '2026-06-14 14:52:04', 'Pl171W6QY4vDCFE', 'T00430', 5, NULL),
(431, '2026-06-14 15:06:05', '3lT82DA7b2TJ7Px', 'T00431', 5, NULL),
(432, '2026-06-14 16:26:09', 'FFQV8P6PVCbLhpY', 'T00432', 4, NULL),
(433, '2026-06-16 10:55:49', 'wQL3qrra6nMbS47', 'T00433', 4, NULL),
(434, '2026-06-16 11:25:42', '7v5FyeByTzncPv7', 'T00434', 2, NULL),
(435, '2026-06-16 12:05:45', 'EdXVR749wYL5zRO', 'T00435', 4, NULL),
(436, '2026-06-16 12:51:39', 'uHy5rIv2EEDHVlX', 'T00436', 3, NULL),
(437, '2026-06-16 13:29:20', 'Ff+Vy75ZH/6l7cV', 'T00437', 5, NULL),
(438, '2026-06-16 15:12:48', 'jbnUeK/OIXIe2be', 'T00438', 5, NULL),
(439, '2026-06-16 15:28:17', 'Wrug9n7VYxpOOuH', 'T00439', 2, NULL),
(440, '2026-06-16 16:44:18', 'bspGdvC7K+lgQF+', 'T00440', 2, NULL),
(441, '2026-06-17 14:37:46', 'Q0c2WLPV+PXr9i7', 'T00441', 2, NULL),
(442, '2026-06-17 17:21:27', 'rVVbwxVHumkVjWN', 'T00442', 5, NULL),
(443, '2026-06-18 12:02:22', 'x9uOSwJfAcbENN9', 'T00443', 5, NULL),
(444, '2026-06-18 12:08:02', 'fkvM17NVIfp3Vvk', 'T00444', 3, NULL),
(445, '2026-06-18 12:40:16', 'vRv0aE09XwTNgGd', 'T00445', 5, NULL),
(446, '2026-06-18 13:08:50', 'lj5CE6E3ZpQnrgs', 'T00446', 3, NULL),
(447, '2026-06-18 14:58:00', 'YbwUjXmg53Oa1V+', 'T00447', 2, NULL),
(448, '2026-06-18 16:51:42', 'KJPBJSqPlOSKSdu', 'T00448', 5, NULL),
(449, '2026-06-18 17:33:29', '5f6raTECa2A3qpt', 'T00449', 3, NULL),
(450, '2026-06-19 10:50:40', 'V/e1raFb5Xai+4k', 'T00450', 4, NULL),
(451, '2026-06-19 11:05:24', 'TPqjw4Fyk2w1b03', 'T00451', 4, NULL),
(452, '2026-06-19 11:29:04', 'JMESf5I8xLmeOuG', 'T00452', 4, NULL),
(453, '2026-06-19 16:17:48', 'CtJXy8zBnLqL9vc', 'T00453', 5, NULL),
(454, '2026-06-20 11:18:27', 'OypuPtWdv1V1D8M', 'T00454', 5, NULL),
(455, '2026-06-20 11:32:41', 'HtmKvkl0jrVS1QW', 'T00455', 2, NULL),
(456, '2026-06-20 12:20:55', 'AfND3m1OMB4JGlE', 'T00456', 3, NULL),
(457, '2026-06-20 14:09:13', 'KtJPd0jJPzeoK7x', 'T00457', 4, NULL),
(458, '2026-06-21 10:06:27', 'cGksax+oh/w71OR', 'T00458', 3, NULL),
(459, '2026-06-21 10:21:00', 'yScoXymXWeos2id', 'T00459', 3, NULL),
(460, '2026-06-21 11:34:03', 'oEm47JpXi6vmSlK', 'T00460', 3, NULL),
(461, '2026-06-21 12:18:02', '7DX4DvGR2NFKeGD', 'T00461', 4, NULL),
(462, '2026-06-21 15:27:38', '+RSvVtoJ0AUb0+y', 'T00462', 4, NULL),
(463, '2026-06-21 16:08:48', 'N2OvmT54dAlQ8K0', 'T00463', 3, NULL),
(464, '2026-06-21 16:50:33', 'lto/IcUvT+XSe5T', 'T00464', 5, NULL),
(465, '2026-06-23 12:08:46', '3q6KApyDuKFWLBs', 'T00465', 3, NULL),
(466, '2026-06-23 13:36:26', 'W/Ek6amPL/t98Xq', 'T00466', 2, NULL),
(467, '2026-06-23 13:42:17', 'mLagBiqoR0BJxZG', 'T00467', 2, NULL),
(468, '2026-06-23 14:21:17', 'aafRe718q22hduP', 'T00468', 3, NULL),
(469, '2026-06-23 14:48:24', 'jo+otaxH8WjNEFV', 'T00469', 3, NULL),
(470, '2026-06-23 16:17:40', 'XbgbHYavV4ZcsSU', 'T00470', 3, NULL),
(471, '2026-06-24 10:31:08', 'xiF1jsuIwpH0hQB', 'T00471', 2, NULL),
(472, '2026-06-24 11:22:15', 'mRyigQp5qN/E1TQ', 'T00472', 4, NULL),
(473, '2026-06-24 14:16:23', 'zt/AhgpBLe0g0xz', 'T00473', 4, NULL),
(474, '2026-06-24 15:27:09', 'm35W2B81HiT+zuT', 'T00474', 2, NULL),
(475, '2026-06-25 11:06:49', 'z7bCeggmgrfmYh8', 'T00475', 2, NULL),
(476, '2026-06-25 13:03:42', '7shIPwtpl7VVEng', 'T00476', 5, NULL),
(477, '2026-06-25 14:15:03', 'rl/CXzEdv82JJ3f', 'T00477', 3, NULL),
(478, '2026-06-25 14:15:46', 'hx0i7+gNz7EIDE/', 'T00478', 5, NULL),
(479, '2026-06-25 17:45:09', 'MuuVG4IgyDuz0AF', 'T00479', 4, NULL),
(480, '2026-06-26 10:25:03', 'm95n0XXQptr+bB8', 'T00480', 2, NULL),
(481, '2026-06-26 12:01:09', 'AKDOcRSy2xrGapA', 'T00481', 2, NULL),
(482, '2026-06-26 14:53:10', 'yFD/capMbfgL0A6', 'T00482', 2, NULL),
(483, '2026-06-26 15:24:36', 'DLuXbBCYFC1J8F0', 'T00483', 2, NULL),
(484, '2026-06-26 16:58:09', 'SpwabH3hatm1bHx', 'T00484', 4, NULL),
(485, '2026-06-27 11:20:15', 'QAIzK07L4C5DBco', 'T00485', 5, NULL),
(486, '2026-06-27 12:27:08', 'MddwfX5A1/4hvY+', 'T00486', 3, NULL),
(487, '2026-06-27 15:28:48', 'chDWokeK2sXsSx5', 'T00487', 3, NULL),
(488, '2026-06-27 15:43:07', 'S5ymyyj73gpGWPI', 'T00488', 3, NULL),
(489, '2026-06-27 16:37:47', '31d8UE1CASlBywc', 'T00489', 3, NULL),
(490, '2026-06-27 16:56:25', 'njVN2HhH3Rkj7Ut', 'T00490', 3, NULL),
(491, '2026-06-27 17:51:35', 'LU4l0G81fPXTazx', 'T00491', 5, NULL),
(492, '2026-06-28 10:39:40', '85qgzPcGU11rdyW', 'T00492', 4, NULL),
(493, '2026-06-28 12:35:03', 'O24HsnYbx6QoPx6', 'T00493', 5, NULL),
(494, '2026-06-28 14:47:01', '5eHMFKytYXnSCLq', 'T00494', 2, NULL),
(495, '2026-06-28 16:44:35', '/zg+Zk89NAVYNYq', 'T00495', 2, NULL),
(496, '2026-06-28 17:47:05', 'nI8gxxGnDxEpqBV', 'T00496', 3, NULL),
(497, '2026-06-30 14:59:40', 'R/KSCP2HJm/PXWr', 'T00497', 5, NULL),
(498, '2026-06-30 16:10:52', 'CD0m4o6dq9cQvxN', 'T00498', 4, NULL),
(499, '2026-06-30 17:34:41', 'qy7jm7wqCxxYdfS', 'T00499', 4, NULL),
(500, '2026-06-30 17:55:58', '1ycbj+ZLEhkmdEs', 'T00500', 5, NULL),
(501, '2026-06-30 17:58:28', 'f2oUsIj4LsiG4Wx', 'T00501', 5, NULL),
(502, '2026-07-01 16:38:29', 'kQux9Hh8f4mZUNk', 'T00502', 4, NULL),
(503, '2026-07-01 17:25:15', 'y8J5vmv7LMlylQH', 'T00503', 4, NULL),
(504, '2026-07-02 14:59:50', '0rqnwhAY13zUJDZ', 'T00504', 3, NULL),
(505, '2026-07-02 15:24:48', 'n8v/OyQn+62r0YU', 'T00505', 4, NULL),
(506, '2026-07-02 15:42:43', 'i/fWBTiVNMazbut', 'T00506', 4, NULL),
(507, '2026-07-02 16:23:34', '9bDUObCVOSUruS2', 'T00507', 5, NULL),
(508, '2026-07-03 11:19:44', 'buwBAMP8BRZjHuE', 'T00508', 5, NULL),
(509, '2026-07-03 15:07:59', '5nJCfg9U41m4JWm', 'T00509', 5, NULL),
(510, '2026-07-03 15:50:21', 'EImufyu0UuOASMf', 'T00510', 3, NULL),
(511, '2026-07-03 17:15:13', 'dPFNtFDUo/AWpOo', 'T00511', 2, NULL),
(512, '2026-07-03 17:49:43', '+7gsRBi/inbCSFW', 'T00512', 2, NULL),
(513, '2026-07-04 10:16:34', '/SBCEsAgpnCaHt2', 'T00513', 4, NULL),
(514, '2026-07-04 11:23:25', '0KV2Z+SwFQFPn0/', 'T00514', 4, NULL),
(515, '2026-07-04 11:54:21', 'sVF4zXpD+IBxITj', 'T00515', 4, NULL),
(516, '2026-07-04 12:42:41', 'hlhd6asHtivLHH/', 'T00516', 3, NULL),
(517, '2026-07-04 13:04:37', 'iD5MFuxZi1QaHSm', 'T00517', 2, NULL),
(518, '2026-07-04 14:52:00', 'PNdYeSjUeBjNaj/', 'T00518', 4, NULL),
(519, '2026-07-04 15:41:17', 'd9xoI3On41RV1iX', 'T00519', 4, NULL),
(520, '2026-07-04 17:16:02', 'lMx7H5vyEOGCbmr', 'T00520', 3, NULL),
(521, '2026-07-04 17:33:26', 'ilWjfwMQT/D5yO6', 'T00521', 2, NULL),
(522, '2026-07-05 11:25:55', 'YZk9g9Po4BZNb+u', 'T00522', 2, NULL),
(523, '2026-07-05 11:40:34', '8iLTX4uBRTaxCmK', 'T00523', 2, NULL),
(524, '2026-07-05 15:28:57', 'VnBycwCAg3oPFQb', 'T00524', 2, NULL),
(525, '2026-07-05 15:43:40', 'NICyksLnipqbeXc', 'T00525', 3, NULL),
(526, '2026-07-05 16:43:06', 'nWtSB/fKA8k9231', 'T00526', 3, NULL),
(527, '2026-07-07 10:14:34', '15GY6Jgdefx2Ka+', 'T00527', 3, NULL),
(528, '2026-07-07 11:08:20', 'malv5l8a7euwBJq', 'T00528', 2, NULL),
(529, '2026-07-07 11:34:22', 'cAvWarVB34AlW74', 'T00529', 4, NULL),
(530, '2026-07-07 12:04:30', 'soNjY00Xu5P/N2l', 'T00530', 2, NULL),
(531, '2026-07-07 12:49:08', 'sE8MMoOrF0W6D4u', 'T00531', 5, NULL),
(532, '2026-07-07 15:20:42', 'E+LU4M6qWiGhnHy', 'T00532', 5, NULL),
(533, '2026-07-07 17:08:40', 'Wi+HJ+C59tbw8iC', 'T00533', 5, NULL),
(534, '2026-07-07 17:30:41', 'Y7I4kpbc5Xlzyqs', 'T00534', 2, NULL),
(535, '2026-07-07 17:44:38', 'daNRdALi7wpkkwY', 'T00535', 5, NULL),
(536, '2026-07-08 10:01:33', 'FucrMjYVDtjELpN', 'T00536', 4, NULL),
(537, '2026-07-08 10:17:55', '4wsNXhhoxK/fn7G', 'T00537', 5, NULL),
(538, '2026-07-08 10:36:55', 'byhZbYZE9Pvfo53', 'T00538', 5, NULL),
(539, '2026-07-08 12:53:40', '+Jm6A8Hh9sqSzcV', 'T00539', 5, NULL),
(540, '2026-07-08 13:26:32', 'KuYCXEte/ZkpO9I', 'T00540', 2, NULL),
(541, '2026-07-08 15:55:42', '5RJBUTRcP/pZMl4', 'T00541', 4, NULL),
(542, '2026-07-08 17:55:46', '8izE1q4xzPq3T7u', 'T00542', 2, NULL),
(543, '2026-07-09 12:12:08', '3NYPQZcwlT3IRvi', 'T00543', 5, NULL),
(544, '2026-07-09 14:50:57', 'yCOLK4iBdk/TPnc', 'T00544', 3, NULL),
(545, '2026-07-09 17:29:13', 'xYb8pOzqCw3miGQ', 'T00545', 5, NULL),
(546, '2026-07-10 11:47:04', 'MxXIyB4J3RdRK6e', 'T00546', 2, NULL),
(547, '2026-07-10 13:31:14', 'wP/v+ehRrkHpd7k', 'T00547', 4, NULL),
(548, '2026-07-10 13:55:57', 'mKfDLKT96QX7Q3C', 'T00548', 2, NULL),
(549, '2026-07-10 14:30:50', 'UOVCxIk7vOVWDfs', 'T00549', 5, NULL),
(550, '2026-07-10 14:53:05', 'NN5jUBMSeTSgL4X', 'T00550', 2, NULL),
(551, '2026-07-10 15:59:16', 'mvvN7f8Fw5HzlXP', 'T00551', 5, NULL),
(552, '2026-07-10 16:57:49', 'FmebmhHGQ7NJSKy', 'T00552', 4, NULL),
(553, '2026-07-10 17:04:07', 'QiC0yt4T2zNTD7I', 'T00553', 3, NULL),
(554, '2026-07-10 17:06:27', 'tn7TOUpxQmuqkze', 'T00554', 4, NULL),
(555, '2026-07-11 10:18:38', 'vLufrzFpsAGrJir', 'T00555', 3, NULL),
(556, '2026-07-11 11:47:53', '1tfeg/CkWMdVbzb', 'T00556', 2, NULL),
(557, '2026-07-11 12:30:04', 'E7/uqBWujgKpv7i', 'T00557', 5, NULL),
(558, '2026-07-11 14:02:00', 'ToaSUfqDjtlb2kz', 'T00558', 4, NULL),
(559, '2026-07-11 15:01:23', 'VdUSxcAK9WZ6IQP', 'T00559', 5, NULL),
(560, '2026-07-12 10:07:04', 'XNsRHpOd2trEdJg', 'T00560', 3, NULL),
(561, '2026-07-12 12:44:28', 'IOi0FScAcwNya+u', 'T00561', 5, NULL),
(562, '2026-07-12 12:55:29', 'xvJxjcpfm0JBaV0', 'T00562', 3, NULL),
(563, '2026-07-12 14:33:04', 'hrGSHR1/TCoqcwb', 'T00563', 2, NULL),
(564, '2026-07-12 16:00:45', 'CDzs8ET99nTFqBL', 'T00564', 3, NULL),
(565, '2026-07-12 16:23:14', '+C/NejmwknrhNFk', 'T00565', 5, NULL),
(566, '2026-07-12 17:14:51', 'PWKJyHDB1HY6yld', 'T00566', 3, NULL),
(567, '2026-07-14 12:46:33', 'ifWaredL+8r0yqj', 'T00567', 2, NULL),
(568, '2026-07-14 13:03:15', 'nd3x5c6p9WhI52i', 'T00568', 4, NULL),
(569, '2026-07-14 15:36:54', '2RWI0sQUogovG1U', 'T00569', 2, NULL),
(570, '2026-07-14 17:05:30', 'vdzHf/vRsYIrgn8', 'T00570', 2, NULL),
(571, '2026-07-15 10:37:23', 'r76dhfxWs94KsEc', 'T00571', 2, NULL),
(572, '2026-07-15 11:33:58', 'F9C+PmlCUl+kKgp', 'T00572', 5, NULL),
(573, '2026-07-15 14:39:51', 'ivgJQLCpwm3HNo5', 'T00573', 3, NULL),
(574, '2026-07-15 15:11:03', 'LDpkwaLaaCMGhnM', 'T00574', 2, NULL),
(575, '2026-07-15 15:26:09', 'rOCTvySzAzAV11R', 'T00575', 3, NULL),
(576, '2026-07-15 16:21:11', '11f3k+yf5UKB2yC', 'T00576', 2, NULL),
(577, '2026-07-15 17:00:27', 'iAC4VBxW0NS2lSt', 'T00577', 3, NULL),
(578, '2026-07-15 17:33:33', '1C3gd6N15+C9XBG', 'T00578', 2, NULL),
(579, '2026-07-15 17:49:18', 'Yi+X7Hj4ZTieiQo', 'T00579', 4, NULL),
(580, '2026-07-16 11:03:41', '1Shtdme2X1Cn6b4', 'T00580', 3, NULL),
(581, '2026-07-16 13:32:30', 'RN5cYpEon/95cQL', 'T00581', 2, NULL),
(582, '2026-07-16 13:54:23', 'PtZAU+nJpnuxJTk', 'T00582', 4, NULL),
(583, '2026-07-16 14:11:37', 'vlipkE1jsr0Dc41', 'T00583', 2, NULL),
(584, '2026-07-16 14:47:30', 'Fwz+AJNHr1UlEpi', 'T00584', 2, NULL),
(585, '2026-07-16 16:53:58', 'UglPxje5iro3U3i', 'T00585', 2, NULL),
(586, '2026-07-16 17:10:05', 'Fxdrps172FKdDKg', 'T00586', 3, NULL),
(587, '2026-07-17 10:46:55', 'xIXYhVCa0Z8N3EK', 'T00587', 3, NULL),
(588, '2026-07-17 13:39:18', 'Vovdr3JV+swDspn', 'T00588', 5, NULL),
(589, '2026-07-17 16:06:01', '72/Hj3/xGks3/+w', 'T00589', 2, NULL),
(590, '2026-07-17 17:22:21', '9YOvkGPErMgQxJd', 'T00590', 5, NULL),
(591, '2026-07-18 11:40:50', 'lDO3eexBI7+vuCN', 'T00591', 4, NULL),
(592, '2026-07-18 13:48:29', 'bsWaNO2wEXcufjM', 'T00592', 5, NULL),
(593, '2026-07-18 14:52:39', 'jCFU800ar3NFrqO', 'T00593', 4, NULL),
(594, '2026-07-19 10:23:12', 'QovhYvJiZWXj2Je', 'T00594', 4, NULL),
(595, '2026-07-19 10:35:29', 'B/9/UufhU3KIkJj', 'T00595', 3, NULL),
(596, '2026-07-19 10:46:09', 'N8U4heJIcL0mt8h', 'T00596', 2, NULL),
(597, '2026-07-19 10:46:56', 'Q2Xv5ceajrqIWlE', 'T00597', 5, NULL),
(598, '2026-07-19 11:42:13', 'xwSesRDN474atBk', 'T00598', 3, NULL),
(599, '2026-07-19 11:43:14', 'lDvIqXlkuZsofcH', 'T00599', 2, NULL),
(600, '2026-07-19 12:32:26', '3HrTCCHfyqLi/Iz', 'T00600', 2, NULL),
(601, '2026-07-19 13:33:30', 'dsmrsBOH9mwuZTU', 'T00601', 3, NULL),
(602, '2026-07-19 14:12:24', 'J2VogLmJzwGibeE', 'T00602', 3, NULL),
(603, '2026-07-19 14:19:16', 'hM3EePZt/Tp1688', 'T00603', 4, NULL),
(604, '2026-07-19 14:27:44', 'iJRp+g+AEDtWlmw', 'T00604', 4, NULL),
(605, '2026-07-19 15:10:23', 'gdKr7sCiq/w2dl7', 'T00605', 5, NULL),
(606, '2026-07-19 16:26:46', 'j6c0NTAmhSuu2RA', 'T00606', 5, NULL),
(607, '2026-07-21 14:41:26', 'O45g9E5m0uTCFvx', 'T00607', 5, NULL),
(608, '2026-07-21 15:48:57', 'O+vPNlONrFGrDk6', 'T00608', 3, NULL),
(609, '2026-07-22 11:17:28', 'Ydibb1/J64JJ8KF', 'T00609', 3, NULL),
(610, '2026-07-22 14:43:34', 'xCVTPwwvZk0CwpZ', 'T00610', 2, NULL),
(611, '2026-07-22 14:44:25', 'iTF5nBOJijFQ9Np', 'T00611', 2, NULL),
(612, '2026-07-22 14:49:23', 'K/FkWe+3XQzwgai', 'T00612', 5, NULL),
(613, '2026-07-22 14:49:54', 'vruf+527dwJ+hRp', 'T00613', 5, NULL),
(614, '2026-07-22 16:03:13', 'yK3XCrFZGVJJbVs', 'T00614', 2, NULL),
(615, '2026-07-23 10:40:24', '0MPmPIxKIxKUDj+', 'T00615', 5, NULL),
(616, '2026-07-23 10:47:34', 'xh8uC2SzM2D+Jk8', 'T00616', 2, NULL),
(617, '2026-07-23 13:48:15', '4js2jfiaTm7vkY1', 'T00617', 3, NULL),
(618, '2026-07-23 14:02:14', 'IaN6EnN1i3WB9zW', 'T00618', 3, NULL),
(619, '2026-07-23 17:40:19', 'YrHHnE9fxIqPsTU', 'T00619', 5, NULL),
(620, '2026-07-24 11:28:46', 'CD+cmc9cMqftYkh', 'T00620', 3, NULL),
(621, '2026-07-24 12:03:28', 'QRncTJkJQJhGUkF', 'T00621', 3, NULL),
(622, '2026-07-24 12:16:33', 'rG3jGM4eeLx9r9k', 'T00622', 2, NULL),
(623, '2026-07-24 16:12:06', 'DZ2x6jiPk4qoi1y', 'T00623', 3, NULL),
(624, '2026-07-24 16:24:42', 'EiCm4QLPBpjJGEB', 'T00624', 5, NULL),
(625, '2026-07-24 17:16:48', 'LYT7tQEdIEOnVtx', 'T00625', 2, NULL),
(626, '2026-07-24 17:49:23', 'NL2JVjZLx0BrXcL', 'T00626', 5, NULL),
(627, '2026-07-25 11:08:37', 'fRjQN2O8NLz7b/f', 'T00627', 5, NULL),
(628, '2026-07-25 13:44:38', 'QD8hyLS0JXF6KUh', 'T00628', 3, NULL),
(629, '2026-07-26 11:15:24', 'nx/bgr9t8esn6P0', 'T00629', 2, NULL),
(630, '2026-07-26 11:18:26', 'QtXZnRKzD21nGYT', 'T00630', 5, NULL),
(631, '2026-07-26 13:51:51', '4E8dP23QiZ21zT8', 'T00631', 5, NULL),
(632, '2026-07-26 13:54:06', 'dhdAF7/H/4OAX97', 'T00632', 3, NULL),
(633, '2026-07-26 13:55:25', 'GMkgs02U9k2VdqG', 'T00633', 3, NULL),
(634, '2026-07-26 14:46:37', 'o69SC6ILM0TpAg2', 'T00634', 3, NULL),
(635, '2026-07-26 17:15:29', 'qfM09TA+bA25gAX', 'T00635', 3, NULL),
(636, '2026-07-28 10:07:59', 'q8+08mSFARJXYyK', 'T00636', 5, NULL),
(637, '2026-07-28 13:22:35', 'ADYDbcwPvEpZtg/', 'T00637', 2, NULL),
(638, '2026-07-28 14:08:11', 'TtIUVA6kTyJ3WPw', 'T00638', 5, NULL),
(639, '2026-07-28 15:30:22', 'Xdh4jwH1ZKHra0w', 'T00639', 4, NULL),
(640, '2026-07-28 16:45:53', 'MBvZd9qGz4muTfA', 'T00640', 4, NULL),
(641, '2026-07-28 17:04:57', 'LYwQzmMw4YyEoIE', 'T00641', 5, NULL),
(642, '2026-07-28 17:29:10', 'Vnjk7MZufvfOsoo', 'T00642', 5, NULL),
(643, '2026-07-28 17:50:01', 'N7xZUHdKmI5zjbK', 'T00643', 4, NULL),
(644, '2026-07-29 12:59:47', 'kqh03yAWVt/hzB4', 'T00644', 2, NULL),
(645, '2026-07-29 13:46:57', 'uxuadderfKPzHWB', 'T00645', 5, NULL),
(646, '2026-07-29 14:20:53', '7/zNE7KE1HMn/Xd', 'T00646', 4, NULL),
(647, '2026-07-29 14:42:25', '9DtKyY/RFOknUR4', 'T00647', 5, NULL),
(648, '2026-07-29 15:11:31', '47pwDIvPSxLTOcc', 'T00648', 4, NULL),
(649, '2026-07-29 16:07:15', '+TylawxoymtE4dZ', 'T00649', 2, NULL),
(650, '2026-07-30 10:40:32', 'chp2veBJr9uLsUJ', 'T00650', 2, NULL),
(651, '2026-07-30 11:33:56', 'wWwQrkc/pwSZR8M', 'T00651', 2, NULL),
(652, '2026-07-30 12:14:29', '0dm20ErATnPiY68', 'T00652', 4, NULL),
(653, '2026-07-30 14:49:51', 'uq0DJh0pOlpRX/o', 'T00653', 4, NULL),
(654, '2026-07-30 16:56:58', '7kvz6rQJufTQee9', 'T00654', 2, NULL),
(655, '2026-07-30 16:58:35', 'NTTmSa0+CLVwJe0', 'T00655', 4, NULL),
(656, '2026-07-30 17:06:51', 'pAPaQ4e5BJlCfJm', 'T00656', 5, NULL),
(657, '2026-07-30 17:23:59', 'R2HrszUSRiWE4GH', 'T00657', 4, NULL),
(658, '2026-07-30 17:31:56', 'rwlf6Tl3aVF5GLG', 'T00658', 2, NULL),
(659, '2026-07-30 17:48:03', 'XSmcfQjDLaOAK5C', 'T00659', 2, NULL),
(660, '2026-07-31 10:53:07', 'ENxrzwdmBKpvJPS', 'T00660', 4, NULL),
(661, '2026-07-31 15:15:24', '4SOW6xjZq3vTo9u', 'T00661', 4, NULL),
(662, '2026-07-31 15:55:06', 'RMp97uD8e3zJE8/', 'T00662', 5, NULL),
(663, '2026-08-01 13:09:42', 'Lm5jK/X6FM663pk', 'T00663', 4, NULL),
(664, '2026-08-01 14:08:59', 'OnjKk4n+3vj9uaj', 'T00664', 2, NULL),
(665, '2026-08-01 14:52:00', 'yKre0AnE1qaiJ1L', 'T00665', 4, NULL),
(666, '2026-08-01 17:17:12', 'PMKCyNfM0fucgPR', 'T00666', 2, NULL),
(667, '2026-08-01 17:45:36', 'kTII0CQHWb/xdWY', 'T00667', 5, NULL),
(668, '2026-08-02 10:02:54', 'MVAHk9HHBQ95qEq', 'T00668', 2, NULL),
(669, '2026-08-02 11:24:57', '3IYiqOZqFD6YgPp', 'T00669', 5, NULL),
(670, '2026-08-02 13:07:12', 'hb0Y9gn2QN+zgJc', 'T00670', 3, NULL),
(671, '2026-08-02 15:03:31', 'JWSMoFBnhAd1uaw', 'T00671', 5, NULL),
(672, '2026-08-02 17:51:03', 'mqi90UtMkkLlV5k', 'T00672', 4, NULL),
(673, '2026-08-04 10:25:04', '9PRkkOpvL24uLxd', 'T00673', 5, NULL),
(674, '2026-08-04 11:18:05', 'tVrWcXVV3wUHKWd', 'T00674', 5, NULL),
(675, '2026-08-04 12:19:10', 'k+guVjqE6QQ93Ca', 'T00675', 5, NULL),
(676, '2026-08-04 13:05:15', '4W9DvUEwbXyEayW', 'T00676', 3, NULL),
(677, '2026-08-04 13:35:20', 'WZRHPMAOP6u7CTq', 'T00677', 2, NULL),
(678, '2026-08-04 14:10:23', 'pCpBHxvpZoA5fF4', 'T00678', 5, NULL),
(679, '2026-08-04 14:51:05', 'WgF11Oipq710S4W', 'T00679', 4, NULL),
(680, '2026-08-04 17:07:15', '+0xuta8TJkzW4Pz', 'T00680', 5, NULL),
(681, '2026-08-05 16:44:57', 'F9s2uaRKfs4g9Ek', 'T00681', 5, NULL),
(682, '2026-08-05 17:07:43', 'RkJUbiPQaRATTnW', 'T00682', 4, NULL),
(683, '2026-08-05 17:40:15', 'SF4j+edWDX5teuK', 'T00683', 3, NULL),
(684, '2026-08-06 12:15:12', 'P1J4pa6jOO8mdV3', 'T00684', 4, NULL),
(685, '2026-08-06 14:06:53', 'JlRocR+zupVGw85', 'T00685', 4, NULL),
(686, '2026-08-06 17:56:08', 'XZonk9FvlOCdOMC', 'T00686', 3, NULL),
(687, '2026-08-07 12:03:32', 'FdWBC2iYOQLJ4wF', 'T00687', 2, NULL),
(688, '2026-08-07 12:24:15', '2lQCX4UrF43XoLB', 'T00688', 3, NULL),
(689, '2026-08-07 12:46:14', 'uiKvulINL+lm/UR', 'T00689', 2, NULL),
(690, '2026-08-07 13:24:26', 'eA7tFp4JkVkLXuu', 'T00690', 2, NULL),
(691, '2026-08-07 13:26:31', 'AyjS6ZpnJ1W9oLJ', 'T00691', 2, NULL),
(692, '2026-08-07 14:29:32', 'j/KAXY32fSYfFCH', 'T00692', 2, NULL),
(693, '2026-08-07 14:35:55', 'X+nJ93twDNEspcE', 'T00693', 3, NULL),
(694, '2026-08-07 15:04:58', '1XCKIv8QrP4w6Em', 'T00694', 2, NULL),
(695, '2026-08-07 15:27:47', 'k7kM1zBpvNHFoM7', 'T00695', 4, NULL),
(696, '2026-08-08 12:17:02', '3jYPnl1/0mhDPlg', 'T00696', 3, NULL),
(697, '2026-08-08 15:34:22', 'vzb45tsEIc2l8ew', 'T00697', 5, NULL),
(698, '2026-08-08 16:13:27', '0a7ckoCW+MxshB7', 'T00698', 2, NULL),
(699, '2026-08-09 12:17:05', '7dvte9sE+57vEUL', 'T00699', 2, NULL),
(700, '2026-08-09 12:20:45', 'aunvYBJ4RIuWbzI', 'T00700', 3, NULL),
(701, '2026-08-09 12:23:20', 'PgPuQ4HrHcw+DTG', 'T00701', 2, NULL),
(702, '2026-08-09 13:23:27', 'VlguT/ZJ/uNnqz7', 'T00702', 5, NULL),
(703, '2026-08-09 14:47:37', 'N7XcsCs71lPlget', 'T00703', 4, NULL),
(704, '2026-08-09 14:49:41', 'X9oSoPFf0PwzKur', 'T00704', 2, NULL),
(705, '2026-08-09 15:01:07', 'EbUBwR2T9yxhML9', 'T00705', 4, NULL),
(706, '2026-08-09 17:08:27', 'Sv89DgbHStZ7gNR', 'T00706', 3, NULL),
(707, '2026-08-09 17:15:54', 'iALtgMcLng8wEbQ', 'T00707', 2, NULL),
(708, '2026-08-11 11:37:27', 'IDWXTFr1aatt0jy', 'T00708', 5, NULL),
(709, '2026-08-11 13:09:00', 'jfE5sV5np0xPCzB', 'T00709', 5, NULL),
(710, '2026-08-11 13:41:09', 'kaQOXyJmG4fpM59', 'T00710', 2, NULL),
(711, '2026-08-11 14:41:19', 'YuUZilsawbpdtlC', 'T00711', 4, NULL),
(712, '2026-08-11 15:34:52', '0BCwpjLPr7K8kMd', 'T00712', 3, NULL),
(713, '2026-08-11 15:52:41', 'tcBD5Pgb6Hhmp2i', 'T00713', 3, NULL),
(714, '2026-08-11 17:11:58', 'l7zBRmI6oc4KwzN', 'T00714', 5, NULL),
(715, '2026-08-12 10:29:05', '4ikdpDK2e2mJ6xc', 'T00715', 3, NULL),
(716, '2026-08-12 13:36:34', 'ybieMYAgHsYMY5u', 'T00716', 3, NULL),
(717, '2026-08-12 15:22:44', '1+42qHCxFw+YeOl', 'T00717', 4, NULL),
(718, '2026-08-12 17:57:10', 'QpRFeBlrQuR8OFD', 'T00718', 2, NULL),
(719, '2026-08-13 10:28:58', 'ymbbGP6c0KckG1o', 'T00719', 5, NULL),
(720, '2026-08-13 11:45:54', 'FaaQ1r1aQ+0Q/BU', 'T00720', 5, NULL),
(721, '2026-08-13 12:12:26', 'dO6YCo0JbG96alG', 'T00721', 3, NULL),
(722, '2026-08-13 12:21:35', 'xTKOwDvWKeusYlc', 'T00722', 2, NULL),
(723, '2026-08-13 12:24:12', 'zsUXtSZo5NzMsdV', 'T00723', 4, NULL),
(724, '2026-08-13 12:49:08', 'IUvByq2eBm7Ie49', 'T00724', 4, NULL),
(725, '2026-08-13 13:27:28', 'MA4c4f6ovoOOsmn', 'T00725', 2, NULL),
(726, '2026-08-13 13:37:13', 'rFCqEea68AF9ii8', 'T00726', 2, NULL),
(727, '2026-08-13 14:59:42', 'DgcbMgGYu0zZQyW', 'T00727', 5, NULL),
(728, '2026-08-13 15:49:18', 'HqE4/SE+MRaKHl1', 'T00728', 2, NULL),
(729, '2026-08-13 16:18:09', 'B9KM95I9ksw7kDz', 'T00729', 5, NULL),
(730, '2026-08-13 16:29:59', 'zZGRcFPK0igZLcU', 'T00730', 2, NULL),
(731, '2026-08-13 17:03:40', 'GIRxd4bHj5YlT8t', 'T00731', 2, NULL),
(732, '2026-08-14 13:06:29', 'TLvOA7Xr6EWUpXg', 'T00732', 4, NULL),
(733, '2026-08-14 15:05:50', 'Y614rn249MJK9yU', 'T00733', 2, NULL),
(734, '2026-08-14 15:07:48', 'O8cihDyktnBGS/F', 'T00734', 3, NULL),
(735, '2026-08-14 15:48:09', 'SXKGEJVf4qw1o/u', 'T00735', 3, NULL),
(736, '2026-08-14 17:09:12', 'C1/74p4XabeiicS', 'T00736', 3, NULL),
(737, '2026-08-15 10:38:59', 'oJ6o+DH/LasaiSA', 'T00737', 5, NULL),
(738, '2026-08-15 13:23:35', '84Xq2hoM35dRgTt', 'T00738', 5, NULL),
(739, '2026-08-15 14:18:07', 'VSVXYky95tQBWGI', 'T00739', 2, NULL),
(740, '2026-08-15 15:58:39', 'HcoeH68ISbx04Ig', 'T00740', 4, NULL),
(741, '2026-08-15 16:26:35', 'wyh9Bzj4VpwFMg2', 'T00741', 2, NULL),
(742, '2026-08-15 16:39:47', '++DtIGMHLm5aNRh', 'T00742', 4, NULL),
(743, '2026-08-16 10:11:59', '0Q8LPE6L4WXQZOD', 'T00743', 3, NULL),
(744, '2026-08-16 10:39:41', 'zT/17KGV5MBN9f4', 'T00744', 2, NULL),
(745, '2026-08-16 10:50:48', 'UNG1Sfk6MM8nthB', 'T00745', 3, NULL),
(746, '2026-08-16 10:52:55', 'tZ6oqYBXzmf1KBn', 'T00746', 5, NULL),
(747, '2026-08-16 10:58:38', 'SCGvbrcjpikAtas', 'T00747', 3, NULL),
(748, '2026-08-16 11:03:53', 'WfAUcpfkRMGu4A7', 'T00748', 2, NULL),
(749, '2026-08-16 11:04:34', 'ILyfNGHCf8zstKI', 'T00749', 3, NULL),
(750, '2026-08-16 13:04:53', 'cNlaeU3JDfscdGd', 'T00750', 5, NULL),
(751, '2026-08-16 13:37:34', 'A32z43e+/mHP2d6', 'T00751', 4, NULL),
(752, '2026-08-16 13:44:14', 'Z4zAGCT2Yjyhz0Y', 'T00752', 5, NULL),
(753, '2026-08-16 14:05:15', 'vTYKwwDt5wD8lnj', 'T00753', 3, NULL),
(754, '2026-08-16 15:55:40', '+b1239yEOBbPWxF', 'T00754', 5, NULL),
(755, '2026-08-16 16:04:09', 'dbo1t5LBP2hHjdk', 'T00755', 2, NULL),
(756, '2026-08-16 17:35:32', '+HMjVKsSYI2HAiJ', 'T00756', 4, NULL),
(757, '2026-08-16 17:43:59', 'G/ifDmpo5N1EaeF', 'T00757', 5, NULL),
(758, '2026-08-16 17:50:21', 'cuDK6SPqDvHotIc', 'T00758', 4, NULL),
(759, '2026-08-18 10:16:41', '0sAVxtBBMzpczUI', 'T00759', 2, NULL),
(760, '2026-08-18 11:14:47', 'ingi17PwMsaOPMa', 'T00760', 4, NULL),
(761, '2026-08-18 12:33:23', 'g5a8v8ghR3g51j6', 'T00761', 3, NULL);
INSERT INTO `t_ticket_tic` (`tic_id`, `tic_date_heure_creation`, `tic_mdp`, `tic_matricule`, `cpt_id`, `vis_id`) VALUES
(762, '2026-08-18 13:20:38', '4/PQwj3HJZRdw8Q', 'T00762', 4, NULL),
(763, '2026-08-18 15:07:32', '1OVVnfPD+gyew72', 'T00763', 2, NULL),
(764, '2026-08-18 15:36:18', 'JJTbcZhwzHyIYJi', 'T00764', 3, NULL),
(765, '2026-08-18 16:39:40', 'Z8p8irZg99/GVqS', 'T00765', 5, NULL),
(766, '2026-08-18 16:57:25', '62BDO3/W0mYE/zi', 'T00766', 5, NULL),
(767, '2026-08-19 10:09:09', 'bIRz8nVYbEcgLlB', 'T00767', 3, NULL),
(768, '2026-08-19 10:48:48', 'LvrZXQCu7irwNt/', 'T00768', 3, NULL),
(769, '2026-08-19 13:16:02', 'j5LCrPfCOOautF5', 'T00769', 4, NULL),
(770, '2026-08-19 13:45:09', 'si1jpZiBXE99qVr', 'T00770', 4, NULL),
(771, '2026-08-19 14:40:26', 'DY6xB3V0iZ3xB4x', 'T00771', 5, NULL),
(772, '2026-08-19 14:41:13', 'e62zzYDb8xHaq+x', 'T00772', 5, NULL),
(773, '2026-08-19 15:36:38', 'Vx/nszxfU4OSBKd', 'T00773', 5, NULL),
(774, '2026-08-19 16:30:00', 'sq5anp5BHWXZVYQ', 'T00774', 4, NULL),
(775, '2026-08-20 11:32:08', 'D7YrteZnwlgH8md', 'T00775', 5, NULL),
(776, '2026-08-20 15:29:28', 'X79j0ru5bZ6fVxu', 'T00776', 3, NULL),
(777, '2026-08-20 15:30:35', 'F6WKddOScPk/aQ5', 'T00777', 4, NULL),
(778, '2026-08-20 17:55:09', 'f1qe1DiU+BOiFzZ', 'T00778', 2, NULL),
(779, '2026-08-21 10:54:56', 'GKImOUUjbyGzfqA', 'T00779', 5, NULL),
(780, '2026-08-21 11:09:06', '6qfmvKAXQfLo1ET', 'T00780', 5, NULL),
(781, '2026-08-21 12:58:22', 'jDVVYT9IRcIlYsv', 'T00781', 3, NULL),
(782, '2026-08-21 15:03:03', 'M8KqGm6tvLdRi++', 'T00782', 3, NULL),
(783, '2026-08-21 16:34:32', 'fet1WA8tnIHnoY1', 'T00783', 3, NULL),
(784, '2026-08-21 17:10:33', 'lxGrZzGzT2sKY2p', 'T00784', 3, NULL),
(785, '2026-08-21 17:32:58', 'G21WX6OqUaxZDkb', 'T00785', 4, NULL),
(786, '2026-08-22 11:22:22', 'x8ygNxKVurvqca6', 'T00786', 5, NULL),
(787, '2026-08-22 12:22:01', 'r9C0jgb8BikJ5vA', 'T00787', 3, NULL),
(788, '2026-08-22 13:37:14', 'ErMhZ9aZ/R7KYz0', 'T00788', 3, NULL),
(789, '2026-08-22 14:51:55', 'uo972xsnkEUbqOS', 'T00789', 2, NULL),
(790, '2026-08-22 15:42:07', '7cgftHzDi2xdRCb', 'T00790', 2, NULL),
(791, '2026-08-22 15:55:45', 'jtFGzyilPg4KXzL', 'T00791', 3, NULL),
(792, '2026-08-23 10:05:41', 'BxJjRq505VpFnBF', 'T00792', 2, NULL),
(793, '2026-08-23 11:28:32', 'DWADXWbFTlpYGt3', 'T00793', 3, NULL),
(794, '2026-08-23 14:20:54', 'F1THyF9w+MFHdJR', 'T00794', 2, NULL),
(795, '2026-08-23 17:33:42', 'xaRfPqQLVBY8Rxy', 'T00795', 3, NULL),
(796, '2026-08-25 10:00:13', 'WfkLgiD0doG4xTL', 'T00796', 3, NULL),
(797, '2026-08-25 10:56:27', 'Cs9xFlv4GQXzDNs', 'T00797', 2, NULL),
(798, '2026-08-25 12:55:04', 'UZfLa9/MqbpiX99', 'T00798', 5, NULL),
(799, '2026-08-25 14:49:44', 'mkWUl2CpucCPdUz', 'T00799', 5, NULL),
(800, '2026-08-25 15:55:24', 'KKEe+6iXK7hgAI8', 'T00800', 3, NULL),
(801, '2026-08-26 11:59:21', '5bMDBR/5Wup9/ej', 'T00801', 3, NULL),
(802, '2026-08-26 12:34:18', 'CRCAFl/nX79dZUN', 'T00802', 2, NULL),
(803, '2026-08-26 12:48:48', '40m2oBf+j4UWFdD', 'T00803', 3, NULL),
(804, '2026-08-26 13:45:21', 'WNKpPBQuRGrAeVF', 'T00804', 4, NULL),
(805, '2026-08-26 14:01:05', 'G+99u+MxwoTWRVK', 'T00805', 5, NULL),
(806, '2026-08-26 14:51:02', 'Hqbi3uD5EnW3yXu', 'T00806', 5, NULL),
(807, '2026-08-26 16:06:50', 'bE8JME8Yxv1Z8+I', 'T00807', 5, NULL),
(808, '2026-08-27 13:47:25', 'AAXq2HPIAidXkdA', 'T00808', 3, NULL),
(809, '2026-08-27 16:07:49', 'rDSKCkICcsBeoWy', 'T00809', 3, NULL),
(810, '2026-08-27 16:13:59', 'e6rUcEA2C09NfvS', 'T00810', 2, NULL),
(811, '2026-08-27 17:02:08', 'lKPbSbg84ASyKhX', 'T00811', 3, NULL),
(812, '2026-08-27 17:26:17', '18lG/9lk7x1upZw', 'T00812', 3, NULL),
(813, '2026-08-28 10:19:42', '5o5JfU/BwbO9/cj', 'T00813', 3, NULL),
(814, '2026-08-28 10:36:41', 'ZKv6jatt4U4ofUF', 'T00814', 5, NULL),
(815, '2026-08-28 11:04:19', 'pSt7dRbpVeBGU5O', 'T00815', 5, NULL),
(816, '2026-08-28 12:23:23', 'mzZDQVazAM92VlM', 'T00816', 3, NULL),
(817, '2026-08-28 15:10:25', 'jXO5wtXsLO9gHfn', 'T00817', 5, NULL),
(818, '2026-08-28 16:10:39', '6B2lyvGt5PdR34F', 'T00818', 2, NULL),
(819, '2026-08-28 16:21:01', 'ZCWBW5dibYqsUTe', 'T00819', 5, NULL),
(820, '2026-08-28 16:39:43', 'TL5nGgZUVGUPR8U', 'T00820', 2, NULL),
(821, '2026-08-28 17:55:54', 'ovPoAX9iNoxwHr4', 'T00821', 4, NULL),
(822, '2026-08-29 13:15:03', '87OU14Yv46DjMki', 'T00822', 4, NULL),
(823, '2026-08-29 13:28:37', 'vPepcyj6lhr3Oux', 'T00823', 2, NULL),
(824, '2026-08-29 14:37:21', 'Ok9R7oNtrC62t85', 'T00824', 3, NULL),
(825, '2026-08-29 16:17:02', 'jL0lASH/OidbPY+', 'T00825', 3, NULL),
(826, '2026-08-29 16:49:20', 'FtT1eJRwOcN2KNL', 'T00826', 2, NULL),
(827, '2026-08-29 17:55:13', '7Bd/wb7Wdmy9wmE', 'T00827', 4, NULL),
(828, '2026-08-30 10:39:47', 'daqml7eV0ac/ssN', 'T00828', 2, NULL),
(829, '2026-08-30 10:43:05', 'VNZEqs/xY5mJEet', 'T00829', 3, NULL),
(830, '2026-08-30 12:38:24', '80R75n2V2HfQTIy', 'T00830', 2, NULL),
(831, '2026-08-30 12:52:43', 'tVLaz1QD+1x3WsI', 'T00831', 3, NULL),
(832, '2026-08-30 13:49:33', 'HC/8P5ugiYmLD9c', 'T00832', 2, NULL),
(833, '2026-08-30 14:51:15', '63cwKAaEj85udgz', 'T00833', 3, NULL),
(834, '2026-08-30 14:52:22', 'IdloOSGu+cg1bNf', 'T00834', 3, NULL),
(835, '2026-08-30 15:36:12', 'q38EYJ5X6iV/qsL', 'T00835', 5, NULL),
(836, '2026-08-30 16:51:55', 'gxAOncWSl6D3SIL', 'T00836', 2, NULL),
(837, '2026-09-01 10:19:50', 'vG3t12yfUw52PvN', 'T00837', 4, NULL),
(838, '2026-09-01 12:58:26', 'AxhQUMHl3CSaKeE', 'T00838', 4, NULL),
(839, '2026-09-01 16:27:44', 'tufnYTm7UKjBHSm', 'T00839', 4, NULL),
(840, '2026-09-01 17:01:07', 'IM0fNw7w61ONPcZ', 'T00840', 3, NULL),
(841, '2026-09-01 17:29:48', 'urHTe1VYRzvoseW', 'T00841', 3, NULL),
(842, '2026-09-01 17:38:39', 'xTL/gu/ZKek2Usr', 'T00842', 3, NULL),
(843, '2026-09-02 12:11:40', 'jTKRvi0HYyTDkxl', 'T00843', 2, NULL),
(844, '2026-09-02 12:51:08', 'CN+8SwjeewNbrVH', 'T00844', 2, NULL),
(845, '2026-09-02 13:45:44', 'W84R6ab3eD7d9yX', 'T00845', 2, NULL),
(846, '2026-09-02 16:09:52', 'mW+Ebc8D/Zv+42v', 'T00846', 2, NULL),
(847, '2026-09-03 10:05:47', '3GLSZ6uUgxe5IrP', 'T00847', 5, NULL),
(848, '2026-09-03 11:28:10', 'Gzv8edTMJxU67b7', 'T00848', 3, NULL),
(849, '2026-09-03 12:35:10', '7xT8riRkQc/uGUc', 'T00849', 2, NULL),
(850, '2026-09-03 12:47:24', 'lnp4blc9dn07QFD', 'T00850', 4, NULL),
(851, '2026-09-03 14:08:40', 'MyM8wgXYQS9nTGZ', 'T00851', 5, NULL),
(852, '2026-09-03 15:10:23', 'ew16u0neCN8+Egy', 'T00852', 2, NULL),
(853, '2026-09-03 15:24:38', 'Baap3eQjs7PUTEG', 'T00853', 5, NULL),
(854, '2026-09-04 11:01:47', 'f4cNtcpvX8jLnYZ', 'T00854', 3, NULL),
(855, '2026-09-04 14:23:39', 'iOWPeFD6JGtncNO', 'T00855', 2, NULL),
(856, '2026-09-04 14:29:16', 'F94ruoNueBzl6A6', 'T00856', 4, NULL),
(857, '2026-09-04 15:06:43', 'b5rw+wo+zesR0lp', 'T00857', 2, NULL),
(858, '2026-09-04 16:04:37', 'FSQiNE44Of1blsX', 'T00858', 3, NULL),
(859, '2026-09-04 16:52:27', 'HOKEo1u9RB8GfSs', 'T00859', 2, NULL),
(860, '2026-09-04 17:06:55', 'Vok1Fj6ys+FAj+D', 'T00860', 5, NULL),
(861, '2026-09-05 10:03:50', '6YU3A/K+StQUWEV', 'T00861', 3, NULL),
(862, '2026-09-05 10:33:02', 'UMs3GnrRXUvvCL8', 'T00862', 2, NULL),
(863, '2026-09-05 11:28:29', 'niMVnwBvF6FMRnK', 'T00863', 3, NULL),
(864, '2026-09-05 15:52:08', 'ENiXBDYUIO+Vcey', 'T00864', 5, NULL),
(865, '2026-09-05 16:23:57', '3CjjiO7xhOvH78L', 'T00865', 5, NULL),
(866, '2026-09-05 16:43:53', 'yiguqzxVbglBxP4', 'T00866', 4, NULL),
(867, '2026-09-05 17:09:16', 'y1mdCGR8HoDgfqU', 'T00867', 3, NULL),
(868, '2026-09-06 10:50:57', 'Wfj3MzbjPq6Fwk6', 'T00868', 2, NULL),
(869, '2026-09-06 10:58:49', '7CqItAkjM3YmREU', 'T00869', 2, NULL),
(870, '2026-09-06 11:15:35', '22F7fE1LnblJ8mM', 'T00870', 5, NULL),
(871, '2026-09-06 11:37:37', 'S7tyP021JFqZ9jc', 'T00871', 4, NULL),
(872, '2026-09-06 11:43:51', 'uYVZQxL+Ecqmi9/', 'T00872', 2, NULL),
(873, '2026-09-06 13:18:22', 'F+D/MqXDdVgJ3gE', 'T00873', 4, NULL),
(874, '2026-09-06 14:45:11', 'oGRMVcr24ARAI7S', 'T00874', 3, NULL),
(875, '2026-09-06 15:00:54', '8FvsJR7aOdzyitD', 'T00875', 3, NULL),
(876, '2026-09-06 15:03:25', 'mtJfJVa7ZIzTHSE', 'T00876', 2, NULL),
(877, '2026-09-06 15:04:21', 'pfdzcTvX4zNML8W', 'T00877', 5, NULL),
(878, '2026-09-06 16:48:21', '1zCgkCIJ0YGtYGg', 'T00878', 2, NULL),
(879, '2026-09-08 10:42:52', 'uq0yhMuNaKwg9uJ', 'T00879', 3, NULL),
(880, '2026-09-08 11:11:49', 'bRwem+TGl6pQtCm', 'T00880', 3, NULL),
(881, '2026-09-08 11:53:31', '9VYiFe5EtfJqvva', 'T00881', 4, NULL),
(882, '2026-09-08 12:44:55', '8FcAz+1OhbuzGZr', 'T00882', 4, NULL),
(883, '2026-09-08 13:19:55', '8Q67N7tTLXuhnNS', 'T00883', 4, NULL),
(884, '2026-09-08 15:17:07', 'OnUs8xavy/r4WtM', 'T00884', 3, NULL),
(885, '2026-09-08 17:18:34', 'bs10XQzyB3zu3R8', 'T00885', 4, NULL),
(886, '2026-09-08 17:26:43', 'Ejpr+rX6KIDbcZ1', 'T00886', 3, NULL),
(887, '2026-09-09 11:49:37', 'cUYu3r/+qu5vJeG', 'T00887', 3, NULL),
(888, '2026-09-09 12:07:00', 'JBqfky6JAglLTzW', 'T00888', 3, NULL),
(889, '2026-09-09 13:25:21', 'I2nePribjcvLpCq', 'T00889', 3, NULL),
(890, '2026-09-09 14:01:11', 'mv4yB8Fz50TXZ0m', 'T00890', 4, NULL),
(891, '2026-09-09 14:29:41', '/wJmPMQ3W5P4Xss', 'T00891', 2, NULL),
(892, '2026-09-09 16:17:00', 'v9a6415lDfV8oMT', 'T00892', 4, NULL),
(893, '2026-09-09 16:25:01', '2r6np2z4sYrWzmW', 'T00893', 4, NULL),
(894, '2026-09-09 16:54:47', '+VYbt1z0vfdry7f', 'T00894', 5, NULL),
(895, '2026-09-10 11:46:57', 'TYMOPAY+tEev3eZ', 'T00895', 5, NULL),
(896, '2026-09-10 15:04:32', 'kOhytNsOoSiOk2L', 'T00896', 3, NULL),
(897, '2026-09-10 15:05:52', 'fqYIDCZVetMbQPv', 'T00897', 4, NULL),
(898, '2026-09-10 16:39:49', 'bO+2QzPOutAoo03', 'T00898', 4, NULL),
(899, '2026-09-10 17:33:24', 'a3WwA6qI9K0hM6V', 'T00899', 3, NULL),
(900, '2026-09-11 10:57:51', 'Ky/nBIciAFLYqAN', 'T00900', 2, NULL),
(901, '2026-09-11 11:33:23', 'VXf090+GWL/OoC3', 'T00901', 2, NULL),
(902, '2026-09-11 14:23:09', 'Ae6VPjr2QkfQA+z', 'T00902', 5, NULL),
(903, '2026-09-11 16:43:47', 'hAt9sPE5PsXzv/8', 'T00903', 2, NULL),
(904, '2026-09-11 17:42:31', 'rGfjysng9yX24DZ', 'T00904', 4, NULL),
(905, '2026-09-12 10:48:00', 'UndmYUTk1WYYVYK', 'T00905', 2, NULL),
(906, '2026-09-12 11:36:13', 'RqYHMNyLRXoRdkf', 'T00906', 3, NULL),
(907, '2026-09-12 11:41:42', 'eV9sF3hIF8+gKf9', 'T00907', 3, NULL),
(908, '2026-09-12 13:40:14', 'VoEif/wy4OdrgRI', 'T00908', 2, NULL),
(909, '2026-09-12 17:33:40', 'GG4MoXYNAL3bzdk', 'T00909', 5, NULL),
(910, '2026-09-13 10:11:14', 'Gi54xohkf3ZnU8n', 'T00910', 2, NULL),
(911, '2026-09-13 10:15:47', 'bu3vs3NwQXoCqoP', 'T00911', 4, NULL),
(912, '2026-09-13 10:55:04', 'xskquN91mEb0H8W', 'T00912', 2, NULL),
(913, '2026-09-13 13:11:39', 'fNZHjVKDKZMAIsG', 'T00913', 5, NULL),
(914, '2026-09-13 14:37:24', 'ABuc4rJBDFEEVqS', 'T00914', 4, NULL),
(915, '2026-09-13 14:46:01', 'S3AUonPJEZ2gQbM', 'T00915', 5, NULL),
(916, '2026-09-13 15:15:19', 'svmbj126w2HNUgQ', 'T00916', 3, NULL),
(917, '2026-09-13 16:20:40', '12dqVqPOaAYqmXX', 'T00917', 2, NULL),
(918, '2026-09-13 16:34:24', 'ASbgfhTu1pqYazB', 'T00918', 5, NULL),
(919, '2026-09-15 10:02:06', 'i3a+hN/DkZ3swB2', 'T00919', 5, NULL),
(920, '2026-09-15 11:08:06', 'fxtOTOsjDVIEKqI', 'T00920', 2, NULL),
(921, '2026-09-15 11:33:28', 'YE+ksT6ZId5BL21', 'T00921', 2, NULL),
(922, '2026-09-15 12:48:30', 'kq2EPUK+3Qf+wss', 'T00922', 4, NULL),
(923, '2026-09-15 13:02:36', 'Q+dIpKwQnkWTbXX', 'T00923', 3, NULL),
(924, '2026-09-15 15:08:56', 'VUUIW2wP5YnKkux', 'T00924', 3, NULL),
(925, '2026-09-15 15:42:22', '7bQtmFUUxj4HWh9', 'T00925', 3, NULL),
(926, '2026-09-15 16:05:49', 'ci/NaYmyEB32Xgi', 'T00926', 4, NULL),
(927, '2026-09-15 16:38:04', 'I74Ck7U8Ti69l4s', 'T00927', 5, NULL),
(928, '2026-09-16 14:14:47', 'GqZP2LkV/1nr6Eh', 'T00928', 2, NULL),
(929, '2026-09-16 14:44:07', 'x4E2eNkK+hOfRnE', 'T00929', 4, NULL),
(930, '2026-09-16 14:52:45', 'RcWDYxZl8JSD9ib', 'T00930', 4, NULL),
(931, '2026-09-16 14:57:34', 'rawj9v5ArGqE8AZ', 'T00931', 5, NULL),
(932, '2026-09-16 15:16:48', 'Az8oTCFdemhGQr+', 'T00932', 3, NULL),
(933, '2026-09-16 16:19:29', 'dXhnxl2eSvPJHSI', 'T00933', 4, NULL),
(934, '2026-09-16 17:04:05', 'bLyZ3l6OSybp32f', 'T00934', 2, NULL),
(935, '2026-09-17 12:12:13', 'SuJas9FrtQpSrZf', 'T00935', 5, NULL),
(936, '2026-09-17 12:34:02', 'ZYLxoH5dKJqRcK/', 'T00936', 3, NULL),
(937, '2026-09-17 13:06:44', 'pF/AnJkDsl8pyzX', 'T00937', 4, NULL),
(938, '2026-09-17 13:43:20', 'TyvuVkQFH/NDr9E', 'T00938', 2, NULL),
(939, '2026-09-17 15:05:27', 'cvbJBamB9XA+1LI', 'T00939', 2, NULL),
(940, '2026-09-17 15:13:28', 'FQQvlLstIz8M8Ul', 'T00940', 2, NULL),
(941, '2026-09-17 17:41:45', 'L8GDs9E+W03XmAo', 'T00941', 4, NULL),
(942, '2026-09-18 12:46:28', '9CglOVlGH/OLr8P', 'T00942', 5, NULL),
(943, '2026-09-18 13:19:42', 'HZn1DQbVoYqcd9k', 'T00943', 4, NULL),
(944, '2026-09-18 13:30:20', 'pmMLr50yPPnMD3b', 'T00944', 4, NULL),
(945, '2026-09-18 14:57:01', '+iV6GyjfZud8Z6A', 'T00945', 3, NULL),
(946, '2026-09-18 16:34:02', 'LdtZHqbVZVft1u2', 'T00946', 4, NULL),
(947, '2026-09-18 17:12:07', 'yJIZj9eIQEkv4FB', 'T00947', 2, NULL),
(948, '2026-09-18 17:17:02', 'XUQ96p1NRXU2REm', 'T00948', 2, NULL),
(949, '2026-09-18 17:36:50', 'FcSrIcGLZiwelZ2', 'T00949', 3, NULL),
(950, '2026-09-19 10:13:53', 'Vi+9J/txYZ2m2St', 'T00950', 5, NULL),
(951, '2026-09-19 14:08:06', 'hf7dMNH0fPaHvMD', 'T00951', 2, NULL),
(952, '2026-09-19 15:52:07', 'zgWRJ5PCnOpss7V', 'T00952', 3, NULL),
(953, '2026-09-19 15:54:04', '0d2HLe9H+Q9JLM6', 'T00953', 3, NULL),
(954, '2026-09-19 17:03:35', '5qCdr5b711isT1M', 'T00954', 2, NULL),
(955, '2026-09-19 17:20:04', '4Zwj0raQuko8JfG', 'T00955', 5, NULL),
(956, '2026-09-20 11:12:01', 'W/X/ccW8EXnrent', 'T00956', 2, NULL),
(957, '2026-09-20 11:24:55', 'YIKdQF+fGZVM09O', 'T00957', 4, NULL),
(958, '2026-09-20 11:38:40', 'ooKFMdfmfea8GU+', 'T00958', 3, NULL),
(959, '2026-09-20 11:54:41', 'h09vrSx5lBv0ci6', 'T00959', 2, NULL),
(960, '2026-09-20 14:01:53', 'BxM264F4TNFIXzP', 'T00960', 5, NULL),
(961, '2026-09-20 14:35:00', 'j90azSTdiqGmxvx', 'T00961', 4, NULL),
(962, '2026-09-22 11:19:35', 'W183XRhv0G+GvFU', 'T00962', 2, NULL),
(963, '2026-09-22 11:35:34', 'rLryjNSFkoQ7NmL', 'T00963', 4, NULL),
(964, '2026-09-22 12:19:35', 'EsViUD3BxFUHKz4', 'T00964', 3, NULL),
(965, '2026-09-22 12:44:00', 'pj5EtpKQ7HSAG4k', 'T00965', 4, NULL),
(966, '2026-09-22 13:28:51', 'SkIw3XvqJDaEKCV', 'T00966', 4, NULL),
(967, '2026-09-22 16:00:33', '1avg68pjU88uUwM', 'T00967', 3, NULL),
(968, '2026-09-22 16:18:07', 'j1TR+4gOGSfgbiY', 'T00968', 5, NULL),
(969, '2026-09-23 11:05:17', 'kpAILM6UocbokK3', 'T00969', 4, NULL),
(970, '2026-09-23 12:50:23', 'LkWt7FN1/PbATBq', 'T00970', 5, NULL),
(971, '2026-09-23 16:14:20', 'IZSif2KkniGMqov', 'T00971', 5, NULL),
(972, '2026-09-23 17:05:51', 'GxvnpXAkkPh3YuR', 'T00972', 5, NULL),
(973, '2026-09-24 15:13:41', 'VEPm1R0F3UOH5QR', 'T00973', 3, NULL),
(974, '2026-09-24 15:46:55', 'kquJMCv58hl7lw6', 'T00974', 5, NULL),
(975, '2026-09-24 16:14:28', 'FP5ShK19xf539D1', 'T00975', 3, NULL),
(976, '2026-09-24 17:06:43', 'IgpmvREErv+mwBd', 'T00976', 3, NULL),
(977, '2026-09-24 17:55:34', 'hE4GKktwGePNk6/', 'T00977', 5, NULL),
(978, '2026-09-25 12:40:06', '2m914ixMa2zKwAW', 'T00978', 2, NULL),
(979, '2026-09-25 13:28:39', 'LaDFX1LSHqdoaGz', 'T00979', 3, NULL),
(980, '2026-09-25 14:32:48', 'hSc4/lX6w4/PSLQ', 'T00980', 3, NULL),
(981, '2026-09-25 14:34:18', 'fafOmF1PuB6mk7L', 'T00981', 2, NULL),
(982, '2026-09-25 14:39:30', 'Rw67/zx8TaeIeeK', 'T00982', 3, NULL),
(983, '2026-09-25 15:53:59', '1MhCQIw7je8sINo', 'T00983', 4, NULL),
(984, '2026-09-25 16:31:35', '8JmMGyEhHGfPaqS', 'T00984', 2, NULL),
(985, '2026-09-25 17:48:53', '2DVqD4GP0Ha2LlV', 'T00985', 2, NULL),
(986, '2026-09-26 10:38:30', 'xtVPx6F7WHXTrnb', 'T00986', 3, NULL),
(987, '2026-09-26 10:58:58', '+BA1SFVB+KGT6/6', 'T00987', 4, NULL),
(988, '2026-09-26 11:02:51', 'mdjSPWkg4vBCD75', 'T00988', 2, NULL),
(989, '2026-09-26 12:21:05', '9EBfOtpt+boJVGD', 'T00989', 2, NULL),
(990, '2026-09-26 12:53:29', 'OnlKLCTm6eilQ8E', 'T00990', 2, NULL),
(991, '2026-09-26 16:54:51', '+u6yk16J3dP4IhH', 'T00991', 3, NULL),
(992, '2026-09-26 17:15:50', 'LunptxEtm/ecZyX', 'T00992', 5, NULL),
(993, '2026-09-27 10:45:08', 'lvS0czUtlllNk7b', 'T00993', 5, NULL),
(994, '2026-09-27 12:15:06', '/J+2U4nNwoz3bpb', 'T00994', 2, NULL),
(995, '2026-09-27 12:56:26', '7D8BAK2wReF/s2B', 'T00995', 3, NULL),
(996, '2026-09-27 13:45:19', 'EWmytrzpXm1i+Jf', 'T00996', 5, NULL),
(997, '2026-10-30 14:06:13', 'oVlQio3X4WSHltJ', 'T00997', 5, 6),
(998, '2026-09-27 15:51:55', 'vCVFY+3JvF0Pvni', 'T00998', 5, NULL),
(999, '2026-09-27 16:05:27', 'YmWeJ/lLXxzizBG', 'T00999', 2, NULL),
(1000, '2026-09-27 17:34:07', '708YMrRD0hYy/hk', 'T01000', 4, NULL),
(1001, '2026-10-29 13:59:10', 'O4g86CHaR3Sq/zU', 'T01001', 2, NULL),
(1002, '2026-11-03 09:29:08', 'GJj1tSN1KHpIJye', 'T01002', 2, NULL),
(1003, '2026-11-03 09:29:08', 'w7VD7TVqnx+pI0/', 'T01003', 3, NULL),
(1004, '2026-11-27 09:27:08', 'cxtowy1MqUcdVw=', 'T01004', 3, NULL),
(1005, '2026-11-27 09:27:25', 'NwvqkKc6LbPsCA=', 'T01005', 3, NULL),
(1006, '2026-11-27 09:27:25', 'SU1iyLH5tV9i3g=', 'T01006', 3, NULL),
(1007, '2026-11-27 09:27:25', '7Oe3/1S+47v4+A=', 'T01007', 3, NULL),
(1013, '2026-11-29 17:12:24', 'S7EAi/ZbfuAecQ=', 'T01013', 17, NULL),
(1016, '2026-11-29 17:13:27', 'TQZSidXpfcVL4A=', 'T01016', 17, NULL),
(1017, '2026-11-29 17:13:27', 'QT/BswaibdPQgQ=', 'T01017', 17, NULL),
(1018, '2026-11-29 17:13:27', 'EWfsTtGMA4+v/g=', 'T01018', 17, NULL),
(1019, '2026-11-29 17:13:27', '+siDiXlLcuN/9Q=', 'T01019', 17, NULL),
(1020, '2026-11-29 17:13:27', 'ZWKi6PC5fbCeqg=', 'T01020', 17, NULL),
(1022, '2026-12-01 08:00:00', 'QlzVwxYKNJhfvQ=', 'T01022', 17, NULL),
(1023, '2026-12-01 08:00:00', 'z6b3iYAbdAoDHQ=', 'T01023', 17, NULL),
(1025, '2026-12-01 09:01:53', 'zoqWCoehzxlCQA=', 'T01025', 17, NULL),
(1026, '2026-12-01 09:01:53', '3OuE9sB2ZOs9yA=', 'T01026', 17, NULL),
(1027, '2026-12-01 09:01:53', 'dZ3JkhLAGkA6xw=', 'T01027', 17, NULL),
(1028, '2026-12-01 09:01:53', 'RbqZzWWNJh3AsA=', 'T01028', 17, NULL),
(1029, '2026-12-01 09:01:53', 'C8PFYXHyeFKwmQ=', 'T01029', 17, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `t_traduction_tra`
--

CREATE TABLE `t_traduction_tra` (
  `oeu_id` int(11) NOT NULL,
  `lan_id` int(11) NOT NULL,
  `tra_traducteur` varchar(80) NOT NULL,
  `tra_traduction` varchar(1000) NOT NULL,
  `tra_date_traduction` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_traduction_tra`
--

INSERT INTO `t_traduction_tra` (`oeu_id`, `lan_id`, `tra_traducteur`, `tra_traduction`, `tra_date_traduction`) VALUES
(1, 1, 'Louise Johnson-Eraste', 'A reconstruction of a Qūjū robe from the Han dynasty (202 BC – AD 220), created by Chen Shiyu. The ensemble consists of an outer robe with a curved hem (the Qūjū), along with an undergarment featuring a cross-over collar and a skirt.', '2026-10-06'),
(1, 2, 'Georgia Eraste', 'Recreación de un vestido Qūjū de la dinastía Han (202 a. C. – 220 d. C.), realizada por Chen Shiyu. El conjunto consta de una prenda exterior con dobladillo curvado (el Qūjū), además de una prenda interior de cuello cruzado y una falda.', '2026-10-06'),
(2, 1, 'Louise Johnson-Eraste', 'A set of royal ceremonial costumes for men and women from the Song Dynasty (960–1279 AD), designed by Chen Shiyu—who served as historical and costume consultant—for the series \"Qingping Yue\" (2020).', '2026-10-06'),
(2, 2, 'Georgia Eraste', 'Conjunto de trajes ceremoniales reales, masculinos y femeninos, de la dinastía Song (960-1279 d. C.), diseñados por Chen Shiyu —quien ejerció como asesor histórico y de vestuario— para la serie «Qingping Yue» (2020).', '2026-10-06'),
(3, 1, 'Louise Johnson-Eraste', 'A reconstruction of a hanfu from the Tang Dynasty (618–907), based on a detail from a mural found in Mogao Cave 9 at Dunhuang. It notably features a qíxiōng rúqún—a skirt designed to be worn at chest height.', '2026-10-06'),
(3, 2, 'Georgia Eraste', 'Reconstrucción de un hanfu de la dinastía Tang (618-907), basada en un detalle de una pintura mural hallada en la cueva número 9 de Mogao, en Dunhuang. Incluye, en particular, un qíxiōng rúqún: una falda diseñada para llevarse a la altura del pecho.', '2026-10-06'),
(4, 1, 'Louise Johnson-Eraste', 'A recreation by the Qing Fen shop of a warrior’s uniform dating from the Han dynasty (202 BC – AD 220), typically worn beneath armor.', '2026-10-06'),
(4, 2, 'Georgia Eraste', 'Recreación, por la tienda Qing Fen, de un uniforme de guerrero de la dinastía Han (202 a. C. – 220 d. C.), que solía llevarse debajo de la armadura.', '2026-10-06'),
(5, 1, 'Louise Johnson-Eraste', 'The Mǎmiàn Qún (\"horse-face\" skirt) was worn historically during the Ming Dynasty (1368–1644). Although its name might suggest a connection to horses, the skirt actually derives its name from its structure, which resembles that of ancient military fortifications known as \"Mǎmiàn\".', '2026-10-06'),
(5, 2, 'Georgia Eraste', 'Falda Mǎmiàn Qún (falda de «cabeza de caballo»), utilizada históricamente durante la dinastía Ming (1368-1644). Aunque su nombre sugiere una relación con los caballos, en realidad deriva de su estructura, que se asemeja a la de antiguas fortificaciones militares llamadas «Mǎmiàn».', '2026-10-06'),
(6, 1, 'Louise Johnson-Eraste', 'Reconstruction of a shenyi (robe with overlapping panels) from the Han dynasty (202 BC – AD 220), created by Chen Shiyu based on textile remains from tombs of that period.', '2026-10-06'),
(6, 2, 'Georgia Eraste', 'Reconstrucción de un Shenyi (túnica de solapas cruzadas) de la dinastía Han (202 a. C. – 220 d. C.), realizada por Chen Shiyu a partir de restos textiles hallados en tumbas de la época.', '2026-10-06'),
(7, 1, 'Louise Johnson-Eraste', 'An illustrated plate from the work of Sun Ji on the material culture of the Han dynasty (202 BC – AD 220), showcasing various types of bronze belt hooks and how they were worn.', '2026-10-06'),
(7, 2, 'Georgia Eraste', 'Lámina ilustrada procedente de los trabajos de Sun Ji sobre la cultura material de la dinastía Han (202 a. C. – 220 d. C.), que presenta diversos tipos de ganchos de cinturón de bronce y la forma en que se llevaban.', '2026-10-06'),
(8, 1, 'Louise Johnson-Eraste', 'A series of research drawings by Sun Ji illustrating women’s hairstyles from the Tang dynasty (618–907), based on frescoes and funerary figurines.', '2026-10-06'),
(8, 2, 'Georgia Eraste', 'Serie de dibujos de investigación de Sun Ji que muestran los peinados femeninos de la dinastía Tang (618-907), a partir de frescos y figurillas funerarias.', '2026-10-06'),
(9, 1, 'Louise Johnson-Eraste', 'An ensemble from the Song dynasty (960–1279), reconstructed based on a detail from a silk painting by Liu Zonggu; it consists of a beizi (long jacket), a strapless top, and a pleated skirt.', '2026-10-06'),
(9, 2, 'Georgia Eraste', 'Conjunto de la dinastía Song (960-1279), reconstruido a partir de un detalle de una pintura sobre seda de Liu Zonggu; consta de un beizi (chaqueta larga), una prenda superior sin tirantes y una falda plisada.', '2026-10-06'),
(10, 1, 'Louise Johnson-Eraste', 'An ǎo (short jacket) featuring pípá xiù (lute-shaped sleeves) in the style of the Ming dynasty (1368–1644), created by Shisanyu and adorned with embroidery of branches and plants on white satin.', '2026-10-06'),
(10, 2, 'Georgia Eraste', 'Aoqun (chaqueta corta y falda) de estilo Ming creado por Shisanyu, decorado con bordados de peonías sobre satén verde jade.Ǎo (chaqueta corta) con mangas pípá xiù (mangas tipo pipa) de estilo Ming (1368-1644), creada por Shisanyu y adornada con bordados de ramas y plantas sobre satén blanco.', '2026-10-06'),
(11, 1, 'Louise Johnson-Eraste', 'Official’s robe from the Ming dynasty, reconstructed by Guichunji Traditional Costumes.', '2026-10-06'),
(11, 2, 'Georgia Eraste', 'Túnica de funcionario de la dinastía Ming, reconstruida por Guichunji Traditional Costumes.', '2026-10-06'),
(12, 1, 'Louise Johnson-Eraste', 'Pifeng (a long coat with a straight collar and wide sleeves) from the Ming Dynasty (1368–1644), created by Guichunji Traditional Costumes.', '2026-10-06'),
(12, 2, 'Georgia Eraste', 'Pifeng (abrigo largo de cuello recto y mangas anchas) de la dinastía Ming (1368-1644), confeccionado por Guichunji Traditional Costumes.', '2026-10-06'),
(13, 1, 'Louise Johnson-Eraste', 'Daopao (long robe with a round collar) belonging to a scholar of the Ming dynasty (1368–1644), made of pale mauve linen.', '2026-10-06'),
(13, 2, 'Georgia Eraste', 'Daopao (túnica larga de cuello redondo) de un letrado de la dinastía Ming (1368-1644), de lino color malva pálido.', '2026-10-06'),
(14, 1, 'Louise Johnson-Eraste', 'Reconstruction, based on a statuette, of a ruqun ensemble dating from the Wei-Jin dynasty (220–420).', '2026-10-06'),
(14, 2, 'Georgia Eraste', 'Reconstrucción, a partir de una estatuilla, de un conjunto ruqun que data de la dinastía Wei-Jin (220-420).', '2026-10-06'),
(16, 1, 'Louise Johnson-Eraste', 'Based on a figurine dating from the Tang dynasty, this reconstruction consists of an open-collared beizi (long jacket), a round-collared blouse, a two-toned skirt, and pointed-toe shoes.', '2026-11-15'),
(16, 2, 'Georgia Eraste', 'Basada en una figurilla que data de la dinastía Tang, esta recreación se compone de un beizi (chaqueta larga) de cuello abierto, una blusa de cuello redondo, una falda bicolor y zapatos de punta.', '2026-11-15');

-- --------------------------------------------------------

--
-- Table structure for table `t_visiteur_vis`
--

CREATE TABLE `t_visiteur_vis` (
  `vis_id` int(11) NOT NULL,
  `vis_email` varchar(300) NOT NULL,
  `vis_nom` varchar(80) DEFAULT NULL,
  `vis_prenom` varchar(80) DEFAULT NULL,
  `vis_departement` varchar(3) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `t_visiteur_vis`
--

INSERT INTO `t_visiteur_vis` (`vis_id`, `vis_email`, `vis_nom`, `vis_prenom`, `vis_departement`) VALUES
(1, 'senggabi@gmail.com', 'Seng', 'Gabrielle', '29'),
(2, 'fab6era@yahoo.fr', 'Eraste', 'Fabrice', '29'),
(3, 'sempai.jinx@gmail.com', NULL, NULL, NULL),
(4, 'justinella@gmail.fr', 'Lelaizant-Ameno', 'Justine', NULL),
(6, 'giajohnson29@mail.com', NULL, 'Gia', '029'),
(7, 'test1@gmail.fr', NULL, NULL, NULL),
(8, 'tester@gmail.com', NULL, NULL, NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  ADD PRIMARY KEY (`act_id`),
  ADD KEY `fk_t_actualite_act_t_compte_cpt1_idx` (`cpt_id`);

--
-- Indexes for table `t_commentaire_com`
--
ALTER TABLE `t_commentaire_com`
  ADD PRIMARY KEY (`com_id`,`tic_id`),
  ADD UNIQUE KEY `tic_id_UNIQUE` (`tic_id`),
  ADD KEY `fk_t_commentaire_com_t_ticket_tic1_idx` (`tic_id`);

--
-- Indexes for table `t_compte_cpt`
--
ALTER TABLE `t_compte_cpt`
  ADD PRIMARY KEY (`cpt_id`),
  ADD UNIQUE KEY `cpt_mail_UNIQUE` (`cpt_pseudo`);

--
-- Indexes for table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  ADD PRIMARY KEY (`exp_id`),
  ADD UNIQUE KEY `exp_code_UNIQUE` (`exp_code`),
  ADD KEY `fk_t_exposant_exp_t_compte_cpt1_idx` (`cpt_id`);

--
-- Indexes for table `t_exposition_exo`
--
ALTER TABLE `t_exposition_exo`
  ADD PRIMARY KEY (`exp_id`,`oeu_id`),
  ADD KEY `fk_t_exposant_exp_has_t_oeuvre_oeu_t_oeuvre_oeu1_idx` (`oeu_id`),
  ADD KEY `fk_t_exposant_exp_has_t_oeuvre_oeu_t_exposant_exp1_idx` (`exp_id`);

--
-- Indexes for table `t_langue_lan`
--
ALTER TABLE `t_langue_lan`
  ADD PRIMARY KEY (`lan_id`);

--
-- Indexes for table `t_oeuvre_catalogue_cat`
--
ALTER TABLE `t_oeuvre_catalogue_cat`
  ADD PRIMARY KEY (`cat_id`),
  ADD KEY `fk_t_oeuvre_catalogue_cat_t_exposant_exp1_idx` (`exp_id`);

--
-- Indexes for table `t_oeuvre_oeu`
--
ALTER TABLE `t_oeuvre_oeu`
  ADD PRIMARY KEY (`oeu_id`),
  ADD UNIQUE KEY `oeu_code_UNIQUE` (`oeu_code`);

--
-- Indexes for table `t_presentation_pre`
--
ALTER TABLE `t_presentation_pre`
  ADD PRIMARY KEY (`pre_id`);

--
-- Indexes for table `t_profil_pfl`
--
ALTER TABLE `t_profil_pfl`
  ADD PRIMARY KEY (`pfl_id`,`cpt_id`),
  ADD UNIQUE KEY `cpt_id_UNIQUE` (`cpt_id`),
  ADD KEY `fk_t_profil_pfl_t_compte_cpt1_idx` (`cpt_id`);

--
-- Indexes for table `t_ticket_tic`
--
ALTER TABLE `t_ticket_tic`
  ADD PRIMARY KEY (`tic_id`),
  ADD KEY `fk_t_ticket_tic_t_compte_cpt_idx` (`cpt_id`),
  ADD KEY `fk_t_ticket_tic_t_visiteur_vis1_idx` (`vis_id`);

--
-- Indexes for table `t_traduction_tra`
--
ALTER TABLE `t_traduction_tra`
  ADD PRIMARY KEY (`oeu_id`,`lan_id`),
  ADD KEY `fk_t_oeuvre_oeu_has_t_langue_lan_t_langue_lan1_idx` (`lan_id`),
  ADD KEY `fk_t_oeuvre_oeu_has_t_langue_lan_t_oeuvre_oeu1_idx` (`oeu_id`);

--
-- Indexes for table `t_visiteur_vis`
--
ALTER TABLE `t_visiteur_vis`
  ADD PRIMARY KEY (`vis_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  MODIFY `act_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `t_commentaire_com`
--
ALTER TABLE `t_commentaire_com`
  MODIFY `com_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `t_compte_cpt`
--
ALTER TABLE `t_compte_cpt`
  MODIFY `cpt_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  MODIFY `exp_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `t_langue_lan`
--
ALTER TABLE `t_langue_lan`
  MODIFY `lan_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `t_oeuvre_catalogue_cat`
--
ALTER TABLE `t_oeuvre_catalogue_cat`
  MODIFY `cat_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `t_oeuvre_oeu`
--
ALTER TABLE `t_oeuvre_oeu`
  MODIFY `oeu_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `t_presentation_pre`
--
ALTER TABLE `t_presentation_pre`
  MODIFY `pre_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `t_profil_pfl`
--
ALTER TABLE `t_profil_pfl`
  MODIFY `pfl_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `t_ticket_tic`
--
ALTER TABLE `t_ticket_tic`
  MODIFY `tic_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1030;

--
-- AUTO_INCREMENT for table `t_visiteur_vis`
--
ALTER TABLE `t_visiteur_vis`
  MODIFY `vis_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

-- --------------------------------------------------------

--
-- Structure for view `commentaires_visiteurs`
--
DROP TABLE IF EXISTS `commentaires_visiteurs`;

CREATE ALGORITHM=UNDEFINED DEFINER=`e22400857sql`@`%` SQL SECURITY DEFINER VIEW `commentaires_visiteurs`  AS SELECT `t_commentaire_com`.`com_id` AS `com_id`, `t_commentaire_com`.`com_texte` AS `com_texte`, `t_commentaire_com`.`com_date_ajout` AS `com_date_ajout`, `t_commentaire_com`.`com_etat` AS `com_etat`, `t_visiteur_vis`.`vis_nom` AS `vis_nom`, `t_visiteur_vis`.`vis_prenom` AS `vis_prenom`, `t_visiteur_vis`.`vis_email` AS `vis_email` FROM ((`t_commentaire_com` join `t_ticket_tic` on(`t_commentaire_com`.`tic_id` = `t_ticket_tic`.`tic_id`)) left join `t_visiteur_vis` on(`t_ticket_tic`.`vis_id` = `t_visiteur_vis`.`vis_id`)) ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  ADD CONSTRAINT `fk_t_actualite_act_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_commentaire_com`
--
ALTER TABLE `t_commentaire_com`
  ADD CONSTRAINT `fk_t_commentaire_com_t_ticket_tic1` FOREIGN KEY (`tic_id`) REFERENCES `t_ticket_tic` (`tic_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  ADD CONSTRAINT `fk_t_exposant_exp_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_exposition_exo`
--
ALTER TABLE `t_exposition_exo`
  ADD CONSTRAINT `fk_t_exposant_exp_has_t_oeuvre_oeu_t_exposant_exp1` FOREIGN KEY (`exp_id`) REFERENCES `t_exposant_exp` (`exp_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_exposant_exp_has_t_oeuvre_oeu_t_oeuvre_oeu1` FOREIGN KEY (`oeu_id`) REFERENCES `t_oeuvre_oeu` (`oeu_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_oeuvre_catalogue_cat`
--
ALTER TABLE `t_oeuvre_catalogue_cat`
  ADD CONSTRAINT `fk_t_oeuvre_catalogue_cat_t_exposant_exp1` FOREIGN KEY (`exp_id`) REFERENCES `t_exposant_exp` (`exp_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_profil_pfl`
--
ALTER TABLE `t_profil_pfl`
  ADD CONSTRAINT `fk_t_profil_pfl_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_ticket_tic`
--
ALTER TABLE `t_ticket_tic`
  ADD CONSTRAINT `fk_t_ticket_tic_t_compte_cpt` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_ticket_tic_t_visiteur_vis1` FOREIGN KEY (`vis_id`) REFERENCES `t_visiteur_vis` (`vis_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Constraints for table `t_traduction_tra`
--
ALTER TABLE `t_traduction_tra`
  ADD CONSTRAINT `fk_t_oeuvre_oeu_has_t_langue_lan_t_langue_lan1` FOREIGN KEY (`lan_id`) REFERENCES `t_langue_lan` (`lan_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_oeuvre_oeu_has_t_langue_lan_t_oeuvre_oeu1` FOREIGN KEY (`oeu_id`) REFERENCES `t_oeuvre_oeu` (`oeu_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
