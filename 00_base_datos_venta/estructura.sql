/*
SQLyog Community v13.3.1 (64 bit)
MySQL - 12.3.2-MariaDB : Database - dyjdb
*********************************************************************
*/

/*!40101 SET NAMES utf8 */;

/*!40101 SET SQL_MODE=''*/;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
CREATE DATABASE /*!32312 IF NOT EXISTS*/`dyjdb` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `dyjdb`;

/*Table structure for table `actividad` */

DROP TABLE IF EXISTS `actividad`;

CREATE TABLE `actividad` (
  `idActividad` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) DEFAULT NULL,
  `descripcion` varchar(500) DEFAULT NULL,
  `padre` int(11) DEFAULT NULL,
  `mescierre` int(11) DEFAULT NULL,
  `dia` tinyint(4) DEFAULT NULL,
  PRIMARY KEY (`idActividad`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `activos` */

DROP TABLE IF EXISTS `activos`;

CREATE TABLE `activos` (
  `idactivos` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `idclaActivos` int(11) NOT NULL,
  `iddistamb` int(11) NOT NULL,
  `idarea` int(11) NOT NULL,
  `clase` varchar(45) NOT NULL,
  `codigo` varchar(45) NOT NULL,
  `descripcion` varchar(45) NOT NULL,
  `unidad` varchar(45) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `responsable` varchar(45) NOT NULL,
  `fechaCompra` datetime NOT NULL,
  `ufv` decimal(5,3) NOT NULL,
  `costoTotal` decimal(18,3) NOT NULL,
  `costoNeto` decimal(18,3) NOT NULL,
  `tipoRegistro` varchar(45) NOT NULL,
  `estado` varchar(45) NOT NULL,
  `garantia` varchar(10) NOT NULL,
  `bienDepresiable` varchar(10) NOT NULL,
  `numeroComponentes` int(11) NOT NULL,
  `datosAdicionales` text NOT NULL,
  PRIMARY KEY (`idactivos`),
  KEY `idempresa` (`idempresa`),
  CONSTRAINT `activos_ibfk_1` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_activofijo` */

DROP TABLE IF EXISTS `af_activofijo`;

CREATE TABLE `af_activofijo` (
  `idaf` int(11) NOT NULL AUTO_INCREMENT,
  `idpersonal` int(11) DEFAULT NULL,
  `idequipo` int(11) DEFAULT NULL,
  `cant` int(11) DEFAULT NULL,
  `fechaAsig` date DEFAULT NULL,
  `idunidad` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `baja` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idaf`),
  KEY `FK_af_activofijo_personal` (`idpersonal`),
  KEY `FK_af_activofijo_equipo` (`idequipo`),
  KEY `FK_af_activofijo:_ambien` (`idunidad`),
  CONSTRAINT `FK_af_activofijo:_ambien` FOREIGN KEY (`idunidad`) REFERENCES `af_ambientes` (`idarea`),
  CONSTRAINT `FK_af_activofijo_equipo` FOREIGN KEY (`idequipo`) REFERENCES `af_equipo` (`idequipo`),
  CONSTRAINT `FK_af_activofijo_personal` FOREIGN KEY (`idpersonal`) REFERENCES `af_personal` (`idpersonal`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_ambientes` */

DROP TABLE IF EXISTS `af_ambientes`;

CREATE TABLE `af_ambientes` (
  `idarea` int(11) NOT NULL AUTO_INCREMENT,
  `idpadre` int(11) DEFAULT NULL,
  `codigo` varchar(15) DEFAULT NULL,
  `ambiente` varchar(150) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  PRIMARY KEY (`idarea`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_area` */

DROP TABLE IF EXISTS `af_area`;

CREATE TABLE `af_area` (
  `idarea` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(50) DEFAULT NULL,
  `descripcion` varchar(50) DEFAULT NULL,
  `direccion` varchar(150) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  PRIMARY KEY (`idarea`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_cargo` */

DROP TABLE IF EXISTS `af_cargo`;

CREATE TABLE `af_cargo` (
  `idcargo` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(50) DEFAULT NULL,
  `nivel` int(11) DEFAULT NULL,
  `catergoria` int(11) DEFAULT NULL,
  `tipopago` int(11) DEFAULT NULL,
  `monto` decimal(18,2) DEFAULT NULL,
  `dependencia` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idcargo`),
  KEY `FK_af_cargo` (`catergoria`),
  KEY `FK_af_cargo_tipopago` (`tipopago`),
  KEY `FK_af_cargo_cargo` (`dependencia`),
  CONSTRAINT `FK_af_cargo` FOREIGN KEY (`catergoria`) REFERENCES `af_categoria` (`idcategoria`),
  CONSTRAINT `FK_af_cargo_cargo` FOREIGN KEY (`dependencia`) REFERENCES `af_cargo` (`idcargo`),
  CONSTRAINT `FK_af_cargo_tipopago` FOREIGN KEY (`tipopago`) REFERENCES `af_tipopago` (`idtipopago`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_categoria` */

DROP TABLE IF EXISTS `af_categoria`;

CREATE TABLE `af_categoria` (
  `idcategoria` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(50) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT 1,
  PRIMARY KEY (`idcategoria`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_cuentas` */

DROP TABLE IF EXISTS `af_cuentas`;

CREATE TABLE `af_cuentas` (
  `idcuenta` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(10) DEFAULT NULL,
  `decripcion` varchar(250) DEFAULT NULL,
  `vidautil` float DEFAULT NULL,
  `pdep` float DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idcuenta`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_equipo` */

DROP TABLE IF EXISTS `af_equipo`;

CREATE TABLE `af_equipo` (
  `idequipo` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(40) DEFAULT NULL,
  `descripcion` varchar(150) DEFAULT NULL,
  `unidad` int(11) DEFAULT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `fechaing` date DEFAULT NULL,
  `costoUni` decimal(18,2) DEFAULT NULL,
  `estadofis` int(11) DEFAULT NULL,
  `numserie` varchar(30) DEFAULT NULL,
  `marca` varchar(50) DEFAULT NULL,
  `modelo` varchar(50) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idequipo`),
  KEY `FK_af_equipo_cuentas` (`idcuenta`),
  KEY `FK_af_equipo_estado` (`estadofis`),
  KEY `FK_af_equipo_unidad` (`unidad`),
  CONSTRAINT `FK_af_equipo_cuentas` FOREIGN KEY (`idcuenta`) REFERENCES `af_cuentas` (`idcuenta`),
  CONSTRAINT `FK_af_equipo_estado` FOREIGN KEY (`estadofis`) REFERENCES `af_estadofis` (`idestadofis`),
  CONSTRAINT `FK_af_equipo_unidad` FOREIGN KEY (`unidad`) REFERENCES `af_unidad` (`idunidad`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_estadofis` */

DROP TABLE IF EXISTS `af_estadofis`;

CREATE TABLE `af_estadofis` (
  `idestadofis` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(80) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  PRIMARY KEY (`idestadofis`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_laboral` */

DROP TABLE IF EXISTS `af_laboral`;

CREATE TABLE `af_laboral` (
  `idlaboral` int(11) NOT NULL AUTO_INCREMENT,
  `laboral` varchar(50) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idlaboral`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_nacionalidades` */

DROP TABLE IF EXISTS `af_nacionalidades`;

CREATE TABLE `af_nacionalidades` (
  `idnac` int(11) NOT NULL AUTO_INCREMENT,
  `pais` varchar(100) DEFAULT NULL,
  `padre` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idnac`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_personal` */

DROP TABLE IF EXISTS `af_personal`;

CREATE TABLE `af_personal` (
  `idpersonal` int(11) NOT NULL,
  `sexo` bit(1) DEFAULT NULL,
  `fechanac` date DEFAULT NULL,
  `nacionalidad` int(11) DEFAULT NULL,
  `cargo` int(11) DEFAULT NULL,
  `fechaingreso` date DEFAULT NULL,
  `area` int(11) DEFAULT NULL,
  `relacionlab` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idpersonal`),
  KEY `FK_af_personal_cargo` (`cargo`),
  KEY `FK_af_personal_nac` (`nacionalidad`),
  KEY `FK_af_personal_labo` (`relacionlab`),
  KEY `FK_af_personal_AREA` (`area`),
  CONSTRAINT `FK_af_personal_AREA` FOREIGN KEY (`area`) REFERENCES `af_area` (`idarea`),
  CONSTRAINT `FK_af_personal_cargo` FOREIGN KEY (`cargo`) REFERENCES `af_cargo` (`idcargo`),
  CONSTRAINT `FK_af_personal_labo` FOREIGN KEY (`relacionlab`) REFERENCES `af_laboral` (`idlaboral`),
  CONSTRAINT `FK_af_personal_nac` FOREIGN KEY (`nacionalidad`) REFERENCES `af_nacionalidades` (`idnac`),
  CONSTRAINT `FK_af_personal_persona` FOREIGN KEY (`idpersonal`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_tipopago` */

DROP TABLE IF EXISTS `af_tipopago`;

CREATE TABLE `af_tipopago` (
  `idtipopago` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(50) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idtipopago`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `af_unidad` */

DROP TABLE IF EXISTS `af_unidad`;

CREATE TABLE `af_unidad` (
  `idunidad` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(50) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idunidad`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `area` */

DROP TABLE IF EXISTS `area`;

CREATE TABLE `area` (
  `idarea` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `cod` varchar(45) NOT NULL,
  `nombreArea` varchar(45) NOT NULL,
  `responsable` varchar(45) NOT NULL,
  `descripcion` varchar(45) NOT NULL,
  PRIMARY KEY (`idarea`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `areaact` */

DROP TABLE IF EXISTS `areaact`;

CREATE TABLE `areaact` (
  `idareaAct` int(11) NOT NULL AUTO_INCREMENT,
  `codArea` varchar(50) NOT NULL,
  `descripcion` text NOT NULL,
  PRIMARY KEY (`idareaAct`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `areainter` */

DROP TABLE IF EXISTS `areainter`;

CREATE TABLE `areainter` (
  `idarea_inter` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(200) DEFAULT NULL,
  `cod` varchar(100) DEFAULT NULL,
  `iduser` int(11) DEFAULT NULL,
  PRIMARY KEY (`idarea_inter`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `bancarizacion` */

DROP TABLE IF EXISTS `bancarizacion`;

CREATE TABLE `bancarizacion` (
  `idbancarizacion` int(11) NOT NULL AUTO_INCREMENT,
  `modalidadTrans` int(11) DEFAULT NULL,
  `fechaFac` date DEFAULT NULL,
  `tipoTrancaccion` int(11) DEFAULT NULL,
  `nit` varchar(15) DEFAULT NULL,
  `razonSocial` varchar(60) DEFAULT NULL,
  `numFactura` varchar(25) DEFAULT NULL,
  `numAutorizacion` bigint(20) DEFAULT NULL,
  `monto` decimal(18,2) DEFAULT NULL,
  `numCuenta` mediumtext DEFAULT NULL,
  `montoPago` decimal(18,2) DEFAULT NULL,
  `montoAcumulado` decimal(18,2) DEFAULT NULL,
  `fechaDoc` date DEFAULT NULL,
  `nitEntidadFinan` mediumtext DEFAULT NULL,
  `numDocp` mediumtext DEFAULT NULL,
  `tipoDocPago` int(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  `idcv` int(11) DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  `anio` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idbancarizacion`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `bancarizacion_detalle` */

DROP TABLE IF EXISTS `bancarizacion_detalle`;

CREATE TABLE `bancarizacion_detalle` (
  `iddetalle` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `mes` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `idventa` int(11) DEFAULT NULL,
  `idcompra` int(11) DEFAULT NULL,
  `nro_secuencial` int(11) NOT NULL,
  `tipo_transaccion` varchar(5) DEFAULT NULL,
  `forma_pago` varchar(5) DEFAULT NULL,
  `tipo_doc_respaldo` varchar(5) DEFAULT NULL,
  `num_doc_respaldo` varchar(100) DEFAULT NULL,
  `num_contrato` varchar(100) DEFAULT NULL,
  `tipo_doc_pago` varchar(5) DEFAULT NULL,
  `fecha_doc_pago` varchar(20) DEFAULT NULL,
  `num_cuenta_proveedor` varchar(100) DEFAULT NULL,
  `nit_entidad_financiera` varchar(20) DEFAULT NULL,
  `num_transaccion` varchar(100) DEFAULT NULL,
  `monto_percibido` decimal(14,2) DEFAULT NULL,
  `idusuario_creador` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  `excluido` tinyint(1) DEFAULT 0,
  `motivo_exclusion` varchar(255) DEFAULT NULL,
  `num_cuenta_comprador` varchar(100) DEFAULT NULL,
  `nit_entidad_financiera_abono` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`iddetalle`),
  KEY `idx_emp_mes_anio` (`idempresa`,`mes`,`anio`)
) ENGINE=InnoDB AUTO_INCREMENT=96 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `bancarizacion_entidades_financieras` */

DROP TABLE IF EXISTS `bancarizacion_entidades_financieras`;

CREATE TABLE `bancarizacion_entidades_financieras` (
  `identidad` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(200) NOT NULL,
  `sigla` varchar(20) NOT NULL,
  `nit` varchar(20) NOT NULL,
  PRIMARY KEY (`identidad`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `bancarizacion_registro` */

DROP TABLE IF EXISTS `bancarizacion_registro`;

CREATE TABLE `bancarizacion_registro` (
  `idregistro` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `mes` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `tipo` enum('venta','compra') NOT NULL,
  `nit` varchar(20) NOT NULL,
  `razon_social` varchar(500) DEFAULT NULL,
  `num_factura` varchar(20) DEFAULT NULL,
  `fecha` varchar(20) DEFAULT NULL,
  `importe` decimal(14,2) DEFAULT 0.00,
  `acumulado` decimal(14,2) DEFAULT 0.00,
  `estado_bancarizacion` varchar(30) DEFAULT 'PENDIENTE',
  `observaciones` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`idregistro`),
  KEY `idx_emp_mes_anio` (`idempresa`,`mes`,`anio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `bitacora` */

DROP TABLE IF EXISTS `bitacora`;

CREATE TABLE `bitacora` (
  `idbitacora` int(11) NOT NULL AUTO_INCREMENT,
  `idresTemp` int(11) DEFAULT NULL,
  `idresponsable` int(11) NOT NULL,
  `iddocumento` int(11) NOT NULL,
  `idarea` int(11) NOT NULL COMMENT 'Area actual\n',
  `idresponsableAnterior` int(11) DEFAULT NULL COMMENT 'Area Anterior\n',
  `idproceso` int(11) NOT NULL,
  `fechaRecepcion` datetime NOT NULL,
  `fechaAceptar` datetime DEFAULT NULL,
  `estado` int(11) NOT NULL,
  `confirmacion` tinyint(1) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`idbitacora`),
  KEY `idarea` (`idarea`),
  KEY `iddocumento` (`iddocumento`),
  KEY `idproceso` (`idproceso`),
  KEY `idresponsable` (`idresponsable`),
  KEY `idresTemp` (`idresTemp`),
  KEY `FK_bitacora_empresa` (`idempresa`),
  KEY `FK_bitacora_persona_ant` (`idresponsableAnterior`),
  CONSTRAINT `FK_bitacora_bita` FOREIGN KEY (`idarea`) REFERENCES `areainter` (`idarea_inter`),
  CONSTRAINT `FK_bitacora_empresa` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `FK_bitacora_persona` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `FK_bitacora_persona_ant` FOREIGN KEY (`idresponsableAnterior`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `bitacora_ibfk_3` FOREIGN KEY (`idproceso`) REFERENCES `proceso` (`idproceso`),
  CONSTRAINT `bitacora_ibfk_6` FOREIGN KEY (`idresTemp`) REFERENCES `origen` (`idorigen`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `chat` */

DROP TABLE IF EXISTS `chat`;

CREATE TABLE `chat` (
  `id` varchar(50) NOT NULL,
  `name` varchar(500) NOT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `claactivos` */

DROP TABLE IF EXISTS `claactivos`;

CREATE TABLE `claactivos` (
  `idclaActivos` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(45) NOT NULL,
  `vidaUtil` decimal(18,3) NOT NULL,
  `coefDepreciacion` decimal(18,3) NOT NULL,
  PRIMARY KEY (`idclaActivos`),
  CONSTRAINT `claactivos_ibfk_1` FOREIGN KEY (`idclaActivos`) REFERENCES `activos` (`idactivos`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `cobalance_apoyo` */

DROP TABLE IF EXISTS `cobalance_apoyo`;

CREATE TABLE `cobalance_apoyo` (
  `idapoyo` int(11) NOT NULL AUTO_INCREMENT,
  `digito` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `iduser_apoyo` int(11) NOT NULL,
  PRIMARY KEY (`idapoyo`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Table structure for table `cobalance_estado` */

DROP TABLE IF EXISTS `cobalance_estado`;

CREATE TABLE `cobalance_estado` (
  `idregistro` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `estado` varchar(50) NOT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `fecha` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`idregistro`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Table structure for table `cobalance_grupo` */

DROP TABLE IF EXISTS `cobalance_grupo`;

CREATE TABLE `cobalance_grupo` (
  `idgrupo` int(11) NOT NULL AUTO_INCREMENT,
  `digito` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `iduser_cabeza` int(11) DEFAULT NULL,
  PRIMARY KEY (`idgrupo`),
  UNIQUE KEY `uk_digito_anio` (`digito`,`anio`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Table structure for table `compra` */

DROP TABLE IF EXISTS `compra`;

CREATE TABLE `compra` (
  `idcompra` int(11) NOT NULL AUTO_INCREMENT,
  `idPuntoVenta` int(11) NOT NULL,
  `nitProv` bigint(20) NOT NULL,
  `razonSocialProv` varchar(100) NOT NULL,
  `numfact` bigint(20) NOT NULL,
  `fechaProv` date NOT NULL,
  `totalFact` decimal(18,2) NOT NULL,
  `totalIce` decimal(18,2) NOT NULL,
  `importexecto` decimal(18,2) NOT NULL,
  `importeNeto` decimal(18,2) NOT NULL,
  `creditoFiscal` decimal(18,2) NOT NULL,
  `codigoControl` varchar(45) NOT NULL,
  `Mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `idrubro` int(11) NOT NULL,
  `tipo` int(11) DEFAULT NULL,
  `responsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idcuenta` int(11) DEFAULT NULL,
  `polizaImp` bigint(20) DEFAULT 0,
  `numAut` bigint(20) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num_dui` varchar(16) DEFAULT '0',
  `tipocompra` int(11) DEFAULT NULL,
  `idnit` int(11) DEFAULT NULL,
  `descuentos` decimal(18,2) DEFAULT 0.00,
  PRIMARY KEY (`idcompra`),
  KEY `idPuntoVenta` (`idPuntoVenta`),
  KEY `FK_compra_tipofactura` (`tipo`),
  KEY `FK_compra_cuenta` (`idcuenta`),
  KEY `FK_compra_tipocompra` (`tipocompra`),
  CONSTRAINT `FK_compra_cuenta` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_compra_tipocompra` FOREIGN KEY (`tipocompra`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `FK_compra_tipofactura` FOREIGN KEY (`tipo`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `compra_ibfk_1` FOREIGN KEY (`idPuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB AUTO_INCREMENT=7789 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `compradebito` */

DROP TABLE IF EXISTS `compradebito`;

CREATE TABLE `compradebito` (
  `idcompra` int(11) NOT NULL,
  `idPuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechadebito` date NOT NULL,
  `numdebito` bigint(20) NOT NULL,
  `numAutdebito` bigint(20) NOT NULL,
  `estadotipo` int(11) DEFAULT NULL,
  `nitProv` bigint(20) NOT NULL,
  `razonSocialProv` varchar(100) NOT NULL,
  `importetotaldebito` decimal(18,2) NOT NULL,
  `creditoFiscal` decimal(18,2) NOT NULL,
  `codigoControl` varchar(45) NOT NULL,
  `fechafact` date NOT NULL,
  `numfact` bigint(20) NOT NULL,
  `numAutfact` varchar(64) NOT NULL,
  `importetotalfact` decimal(18,2) NOT NULL,
  `Mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `responsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idcuenta` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `compraestandar` */

DROP TABLE IF EXISTS `compraestandar`;

CREATE TABLE `compraestandar` (
  `idcompra` int(11) NOT NULL AUTO_INCREMENT,
  `idPuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT 1,
  `num` int(11) DEFAULT 0,
  `fechaProv` date NOT NULL,
  `nitProv` bigint(20) NOT NULL,
  `razonSocialProv` varchar(240) DEFAULT NULL,
  `numfact` bigint(20) NOT NULL,
  `num_dui` varchar(16) DEFAULT '0',
  `numAut` varchar(100) NOT NULL,
  `importetotal` decimal(18,5) NOT NULL,
  `importenocredito` decimal(18,5) NOT NULL,
  `subtotal` decimal(18,5) NOT NULL,
  `descuentos` decimal(18,5) DEFAULT 0.00000,
  `importecredito` decimal(18,5) NOT NULL,
  `creditoFiscal` decimal(18,5) NOT NULL,
  `codigoControl` varchar(45) NOT NULL,
  `tipo` int(11) DEFAULT NULL,
  `Mes` int(11) NOT NULL,
  `ano` int(11) NOT NULL,
  `responsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idcuenta` int(11) DEFAULT NULL,
  `complemento` char(2) DEFAULT NULL,
  `importecard` decimal(18,3) DEFAULT 0.000,
  `importeICE` decimal(18,5) DEFAULT 0.00000,
  `importeIEHD` decimal(18,5) DEFAULT 0.00000,
  `importeIPJ` decimal(18,5) DEFAULT 0.00000,
  `tasas` decimal(18,5) DEFAULT 0.00000,
  `importeexentos` decimal(18,5) DEFAULT 0.00000,
  `importetasacero` decimal(18,5) DEFAULT 0.00000,
  `tipoCompra` varchar(100) DEFAULT NULL,
  `conSinderecho` varchar(4) DEFAULT 'SI',
  `estadoConsolidado` varchar(30) DEFAULT NULL,
  `importebase` decimal(18,5) DEFAULT 0.00000,
  PRIMARY KEY (`idcompra`),
  UNIQUE KEY `control_num_fact_auto` (`numfact`,`numAut`,`num_dui`),
  KEY `puntoventa` (`idPuntoVenta`),
  KEY `num_aut_fact_dui` (`numAut`),
  KEY `fecha` (`fechaProv`),
  KEY `nit` (`nitProv`),
  KEY `num_fact` (`numfact`),
  KEY `num_dui` (`num_dui`),
  KEY `mes` (`Mes`),
  KEY `anio` (`ano`),
  KEY `razon_so` (`razonSocialProv`)
) ENGINE=InnoDB AUTO_INCREMENT=1729872 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Table structure for table `contratos` */

DROP TABLE IF EXISTS `contratos`;

CREATE TABLE `contratos` (
  `idcontrato` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` date DEFAULT NULL,
  `inicio` date DEFAULT NULL,
  `fin` date DEFAULT NULL,
  `HB` decimal(10,0) DEFAULT NULL,
  `HT` int(11) DEFAULT NULL,
  `idcargo` int(11) DEFAULT NULL,
  `profesion` varchar(50) DEFAULT NULL,
  `idpersona` int(11) DEFAULT NULL,
  `idusuario` int(11) DEFAULT NULL,
  PRIMARY KEY (`idcontrato`),
  KEY `FK_contratos` (`idusuario`),
  KEY `FK_contratos_per` (`idpersona`),
  CONSTRAINT `FK_contratos` FOREIGN KEY (`idusuario`) REFERENCES `cruge_user` (`iduser`),
  CONSTRAINT `FK_contratos_per` FOREIGN KEY (`idpersona`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `control_aprobaciones` */

DROP TABLE IF EXISTS `control_aprobaciones`;

CREATE TABLE `control_aprobaciones` (
  `idaprobacion` bigint(20) NOT NULL AUTO_INCREMENT,
  `idregistro` bigint(20) NOT NULL,
  `idaprobador` int(11) NOT NULL,
  `accion` enum('enviado','aprobado','rechazado','solicitado_cambio') NOT NULL,
  `comentario` text DEFAULT NULL,
  `fecha_accion` timestamp NOT NULL DEFAULT current_timestamp(),
  `nivel_aprobacion` tinyint(4) DEFAULT 1 COMMENT '1=Supervisor, 2=Gerente, 3=Director',
  PRIMARY KEY (`idaprobacion`),
  KEY `idx_registro` (`idregistro`),
  KEY `idx_aprobador` (`idaprobador`),
  KEY `idx_accion` (`accion`),
  KEY `idx_fecha` (`fecha_accion`),
  CONSTRAINT `fk_control_aprobaciones_persona` FOREIGN KEY (`idaprobador`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_control_aprobaciones_registro` FOREIGN KEY (`idregistro`) REFERENCES `control_registros` (`idregistro`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Flujo de trabajo de aprobaciones';

/*Table structure for table `control_archivos` */

DROP TABLE IF EXISTS `control_archivos`;

CREATE TABLE `control_archivos` (
  `idarchivo` bigint(20) NOT NULL AUTO_INCREMENT,
  `idregistro` bigint(20) NOT NULL,
  `nombre_archivo` varchar(255) NOT NULL,
  `ruta_archivo` varchar(500) NOT NULL,
  `tipo_mime` varchar(100) DEFAULT NULL,
  `tamano_bytes` bigint(20) DEFAULT NULL,
  `tipo_documento` enum('factura','comprobante','reporte','otro') DEFAULT 'otro',
  `descripcion` varchar(500) DEFAULT NULL,
  `subido_por` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idarchivo`),
  KEY `idx_registro` (`idregistro`),
  KEY `idx_tipo` (`tipo_documento`),
  KEY `idx_subido_por` (`subido_por`),
  CONSTRAINT `fk_control_archivos_persona` FOREIGN KEY (`subido_por`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_control_archivos_registro` FOREIGN KEY (`idregistro`) REFERENCES `control_registros` (`idregistro`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Archivos adjuntos a registros';

/*Table structure for table `control_auditoria` */

DROP TABLE IF EXISTS `control_auditoria`;

CREATE TABLE `control_auditoria` (
  `idauditoria` bigint(20) NOT NULL AUTO_INCREMENT,
  `tabla` varchar(100) NOT NULL,
  `id_registro` bigint(20) NOT NULL,
  `accion` enum('create','update','delete') NOT NULL,
  `datos_anteriores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_anteriores`)),
  `datos_nuevos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`datos_nuevos`)),
  `idusuario` int(11) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idauditoria`),
  KEY `idx_tabla_registro` (`tabla`,`id_registro`),
  KEY `idx_usuario` (`idusuario`),
  KEY `idx_accion` (`accion`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_control_auditoria_persona` FOREIGN KEY (`idusuario`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Auditoría de cambios';

/*Table structure for table `control_configuracion` */

DROP TABLE IF EXISTS `control_configuracion`;

CREATE TABLE `control_configuracion` (
  `idconfig` int(11) NOT NULL AUTO_INCREMENT,
  `clave` varchar(100) NOT NULL,
  `valor` text DEFAULT NULL,
  `tipo` enum('string','number','boolean','json') DEFAULT 'string',
  `descripcion` varchar(500) DEFAULT NULL,
  `grupo` varchar(50) DEFAULT 'general',
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`idconfig`),
  UNIQUE KEY `uk_clave` (`clave`),
  KEY `idx_grupo` (`grupo`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Configuración del sistema';

/*Table structure for table `control_detalles` */

DROP TABLE IF EXISTS `control_detalles`;

CREATE TABLE `control_detalles` (
  `iddetalle` bigint(20) NOT NULL AUTO_INCREMENT,
  `idregistro` bigint(20) NOT NULL,
  `concepto` varchar(200) NOT NULL,
  `categoria` enum('venta','compra','impuesto','comision','otro') NOT NULL,
  `monto` decimal(18,5) NOT NULL DEFAULT 0.00000,
  `fecha_operacion` date DEFAULT NULL,
  `referencia` varchar(100) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`iddetalle`),
  KEY `idx_registro` (`idregistro`),
  KEY `idx_categoria` (`categoria`),
  KEY `idx_fecha` (`fecha_operacion`),
  CONSTRAINT `fk_control_detalles_registro` FOREIGN KEY (`idregistro`) REFERENCES `control_registros` (`idregistro`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Desglose detallado de operaciones por registro';

/*Table structure for table `control_notificaciones` */

DROP TABLE IF EXISTS `control_notificaciones`;

CREATE TABLE `control_notificaciones` (
  `idnotificacion` bigint(20) NOT NULL AUTO_INCREMENT,
  `iddestinatario` int(11) NOT NULL,
  `tipo` enum('info','warning','error','success') DEFAULT 'info',
  `titulo` varchar(200) NOT NULL,
  `mensaje` text NOT NULL,
  `enlace` varchar(500) DEFAULT NULL,
  `leido` tinyint(1) DEFAULT 0,
  `fecha_leido` datetime DEFAULT NULL,
  `idregistro` bigint(20) DEFAULT NULL COMMENT 'Referencia opcional',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idnotificacion`),
  KEY `idx_destinatario` (`iddestinatario`),
  KEY `idx_leido` (`leido`),
  KEY `idx_tipo` (`tipo`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_registro` (`idregistro`),
  CONSTRAINT `fk_control_notif_persona` FOREIGN KEY (`iddestinatario`) REFERENCES `persona` (`idpersona`) ON DELETE CASCADE,
  CONSTRAINT `fk_control_notif_registro` FOREIGN KEY (`idregistro`) REFERENCES `control_registros` (`idregistro`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Notificaciones del sistema';

/*Table structure for table `control_periodos` */

DROP TABLE IF EXISTS `control_periodos`;

CREATE TABLE `control_periodos` (
  `idperiodo` int(11) NOT NULL AUTO_INCREMENT,
  `gestion` int(11) NOT NULL COMMENT 'Año fiscal',
  `mes` int(11) NOT NULL COMMENT '1-12',
  `nombre_mes` varchar(20) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('abierto','cerrado','proceso') DEFAULT 'abierto',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  PRIMARY KEY (`idperiodo`),
  UNIQUE KEY `uk_gestion_mes` (`gestion`,`mes`),
  KEY `idx_estado` (`estado`),
  KEY `idx_gestion` (`gestion`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Períodos fiscales del sistema';

/*Table structure for table `control_registros` */

DROP TABLE IF EXISTS `control_registros`;

CREATE TABLE `control_registros` (
  `idregistro` bigint(20) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `idperiodo` int(11) NOT NULL,
  `idresponsable` int(11) NOT NULL,
  `ventas` decimal(18,5) DEFAULT 0.00000,
  `compras` decimal(18,5) DEFAULT 0.00000,
  `iva` decimal(18,5) DEFAULT 0.00000,
  `it` decimal(18,5) DEFAULT 0.00000,
  `saldo_iva` decimal(18,5) DEFAULT 0.00000,
  `saldo_iue` decimal(18,5) DEFAULT 0.00000,
  `comision` decimal(18,5) DEFAULT 0.00000,
  `total` decimal(18,5) DEFAULT 0.00000,
  `observaciones` text DEFAULT NULL,
  `estado` enum('borrador','enviado','aprobado','rechazado') DEFAULT 'borrador',
  `fecha_envio` datetime DEFAULT NULL,
  `fecha_aprobacion` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `created_by` int(11) DEFAULT NULL,
  `updated_by` int(11) DEFAULT NULL,
  PRIMARY KEY (`idregistro`),
  UNIQUE KEY `uk_empresa_periodo` (`idempresa`,`idperiodo`),
  KEY `idx_empresa` (`idempresa`),
  KEY `idx_periodo` (`idperiodo`),
  KEY `idx_responsable` (`idresponsable`),
  KEY `idx_estado` (`estado`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_registros_busqueda` (`idempresa`,`estado`,`created_at`),
  KEY `idx_registros_reportes` (`idperiodo`,`estado`,`total`),
  FULLTEXT KEY `ft_observaciones` (`observaciones`),
  CONSTRAINT `fk_control_registros_empresa` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`) ON DELETE CASCADE,
  CONSTRAINT `fk_control_registros_periodo` FOREIGN KEY (`idperiodo`) REFERENCES `control_periodos` (`idperiodo`) ON DELETE CASCADE,
  CONSTRAINT `fk_control_registros_responsable` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci COMMENT='Tabla principal de registros de control fiscal mensual';

/*Table structure for table `cp_cierre` */

DROP TABLE IF EXISTS `cp_cierre`;

CREATE TABLE `cp_cierre` (
  `id_cierre` int(11) NOT NULL AUTO_INCREMENT,
  `fecha_cierre` date DEFAULT NULL,
  `fecha_inicio` date DEFAULT NULL,
  `saldo` decimal(18,5) DEFAULT NULL,
  `id_empresa` int(11) DEFAULT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `activo` int(11) DEFAULT 1,
  `gestion` int(11) DEFAULT NULL,
  `saldo_be_so` decimal(18,5) DEFAULT 0.00000,
  `saldo_su_sa_pa` decimal(18,5) DEFAULT 0.00000,
  `saldo_su_sa` decimal(18,5) DEFAULT 0.00000,
  `saldo_ap_la_pa` decimal(18,5) DEFAULT 0.00000,
  `saldo_ap_pa` decimal(18,5) DEFAULT 0.00000,
  `saldo_ca_so` decimal(18,5) DEFAULT 0.00000,
  `saldo_pre_agui` decimal(18,5) DEFAULT 0.00000,
  `saldo_pre_be_so` decimal(18,5) DEFAULT 0.00000,
  `saldo_apo_pa_pa` decimal(18,5) DEFAULT 0.00000,
  `saldo_do_agui` decimal(18,5) DEFAULT 0.00000,
  PRIMARY KEY (`id_cierre`),
  KEY `FK_cp_cierre_personal` (`id_usuario`),
  KEY `FK_cp_cierre_empresa` (`id_empresa`),
  CONSTRAINT `FK_cp_cierre_personal` FOREIGN KEY (`id_usuario`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_empresa_cp_cierre` FOREIGN KEY (`id_empresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `cp_sueldos_salarios` */

DROP TABLE IF EXISTS `cp_sueldos_salarios`;

CREATE TABLE `cp_sueldos_salarios` (
  `id_salario` int(11) NOT NULL AUTO_INCREMENT,
  `mes` int(11) DEFAULT NULL,
  `sueldo` decimal(18,2) DEFAULT NULL,
  `cns` decimal(18,2) DEFAULT NULL,
  `afp` decimal(18,2) DEFAULT NULL,
  `aguinaldo` decimal(18,2) DEFAULT NULL,
  `indeminizacion` decimal(18,2) DEFAULT NULL,
  `haberbasico` decimal(18,2) DEFAULT NULL,
  `afp_patronal` decimal(18,2) DEFAULT NULL,
  `fecha_dev` date DEFAULT NULL,
  `fecha_pago` date DEFAULT NULL,
  `id_empresa` int(11) DEFAULT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `fecha_mod` date DEFAULT NULL,
  `anio` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `num` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_salario`),
  KEY `FK_cp_sueldos_salarios_empresa` (`id_empresa`),
  KEY `FK_cp_sueldos_salarios_persona` (`id_usuario`),
  CONSTRAINT `FK_cp_sueldos_salarios_empresa` FOREIGN KEY (`id_empresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `FK_cp_sueldos_salarios_persona` FOREIGN KEY (`id_usuario`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `cp_texto_comprobantes` */

DROP TABLE IF EXISTS `cp_texto_comprobantes`;

CREATE TABLE `cp_texto_comprobantes` (
  `id_texto` int(11) NOT NULL AUTO_INCREMENT,
  `texto` varchar(250) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  PRIMARY KEY (`id_texto`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `cp_valores` */

DROP TABLE IF EXISTS `cp_valores`;

CREATE TABLE `cp_valores` (
  `id_valorsalarios` int(11) NOT NULL AUTO_INCREMENT,
  `cns` decimal(18,5) DEFAULT 10.00000,
  `afp` decimal(18,5) DEFAULT 12.21000,
  `aguinaldo` decimal(18,5) DEFAULT 8.33000,
  `indeminizacion` decimal(18,5) DEFAULT 8.33000,
  `afp_patronal` decimal(18,5) DEFAULT 3.71000,
  `id_empresa` int(11) DEFAULT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  PRIMARY KEY (`id_valorsalarios`),
  KEY `FK_cp_valores_empresa` (`id_empresa`),
  KEY `FK_cp_valores_persona` (`id_usuario`),
  CONSTRAINT `FK_cp_valores_empresa` FOREIGN KEY (`id_empresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `FK_cp_valores_persona` FOREIGN KEY (`id_usuario`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `cruge_authassignment` */

DROP TABLE IF EXISTS `cruge_authassignment`;

CREATE TABLE `cruge_authassignment` (
  `userid` int(11) NOT NULL,
  `bizrule` text DEFAULT NULL,
  `data` text DEFAULT NULL,
  `itemname` varchar(64) NOT NULL,
  PRIMARY KEY (`userid`,`itemname`),
  KEY `fk_cruge_authassignment_cruge_authitem1` (`itemname`),
  KEY `fk_cruge_authassignment_user` (`userid`),
  CONSTRAINT `fk_cruge_authassignment_cruge_authitem1` FOREIGN KEY (`itemname`) REFERENCES `cruge_authitem` (`name`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT `fk_cruge_authassignment_user` FOREIGN KEY (`userid`) REFERENCES `cruge_user` (`iduser`) ON DELETE CASCADE ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_authitem` */

DROP TABLE IF EXISTS `cruge_authitem`;

CREATE TABLE `cruge_authitem` (
  `name` varchar(64) NOT NULL,
  `type` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `bizrule` text DEFAULT NULL,
  `data` text DEFAULT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_authitemchild` */

DROP TABLE IF EXISTS `cruge_authitemchild`;

CREATE TABLE `cruge_authitemchild` (
  `parent` varchar(64) NOT NULL,
  `child` varchar(64) NOT NULL,
  PRIMARY KEY (`parent`,`child`),
  KEY `child` (`child`),
  CONSTRAINT `crugeauthitemchild_ibfk_1` FOREIGN KEY (`parent`) REFERENCES `cruge_authitem` (`name`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `crugeauthitemchild_ibfk_2` FOREIGN KEY (`child`) REFERENCES `cruge_authitem` (`name`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_field` */

DROP TABLE IF EXISTS `cruge_field`;

CREATE TABLE `cruge_field` (
  `idfield` int(11) NOT NULL AUTO_INCREMENT,
  `fieldname` varchar(20) NOT NULL,
  `longname` varchar(50) DEFAULT NULL,
  `position` int(11) DEFAULT 0,
  `required` int(11) DEFAULT 0,
  `fieldtype` int(11) DEFAULT 0,
  `fieldsize` int(11) DEFAULT 20,
  `maxlength` int(11) DEFAULT 45,
  `showinreports` int(11) DEFAULT 0,
  `useregexp` varchar(512) DEFAULT NULL,
  `useregexpmsg` varchar(512) DEFAULT NULL,
  `predetvalue` mediumblob DEFAULT NULL,
  PRIMARY KEY (`idfield`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_fieldvalue` */

DROP TABLE IF EXISTS `cruge_fieldvalue`;

CREATE TABLE `cruge_fieldvalue` (
  `idfieldvalue` int(11) NOT NULL AUTO_INCREMENT,
  `iduser` int(11) NOT NULL,
  `idfield` int(11) NOT NULL,
  `value` blob DEFAULT NULL,
  PRIMARY KEY (`idfieldvalue`),
  KEY `fk_cruge_fieldvalue_cruge_user1` (`iduser`),
  KEY `fk_cruge_fieldvalue_cruge_field1` (`idfield`),
  CONSTRAINT `fk_cruge_fieldvalue_cruge_field1` FOREIGN KEY (`idfield`) REFERENCES `cruge_field` (`idfield`) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT `fk_cruge_fieldvalue_cruge_user1` FOREIGN KEY (`iduser`) REFERENCES `cruge_user` (`iduser`) ON DELETE CASCADE ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_session` */

DROP TABLE IF EXISTS `cruge_session`;

CREATE TABLE `cruge_session` (
  `idsession` int(11) NOT NULL AUTO_INCREMENT,
  `iduser` int(11) NOT NULL,
  `created` bigint(30) DEFAULT NULL,
  `expire` bigint(30) DEFAULT NULL,
  `status` int(11) DEFAULT 0,
  `ipaddress` varchar(45) DEFAULT NULL,
  `usagecount` int(11) DEFAULT 0,
  `lastusage` bigint(30) DEFAULT NULL,
  `logoutdate` bigint(30) DEFAULT NULL,
  `ipaddressout` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`idsession`),
  KEY `crugesession_iduser` (`iduser`)
) ENGINE=InnoDB AUTO_INCREMENT=3414 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_system` */

DROP TABLE IF EXISTS `cruge_system`;

CREATE TABLE `cruge_system` (
  `idsystem` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(45) DEFAULT NULL,
  `largename` varchar(45) DEFAULT NULL,
  `sessionmaxdurationmins` int(11) DEFAULT 30,
  `sessionmaxsameipconnections` int(11) DEFAULT 10,
  `sessionreusesessions` int(11) DEFAULT 1 COMMENT '1yes 0no',
  `sessionmaxsessionsperday` int(11) DEFAULT -1,
  `sessionmaxsessionsperuser` int(11) DEFAULT -1,
  `systemnonewsessions` int(11) DEFAULT 0 COMMENT '1yes 0no',
  `systemdown` int(11) DEFAULT 0,
  `registerusingcaptcha` int(11) DEFAULT 0,
  `registerusingterms` int(11) DEFAULT 0,
  `terms` blob DEFAULT NULL,
  `registerusingactivation` int(11) DEFAULT 1,
  `defaultroleforregistration` varchar(64) DEFAULT NULL,
  `registerusingtermslabel` varchar(100) DEFAULT NULL,
  `registrationonlogin` int(11) DEFAULT 1,
  PRIMARY KEY (`idsystem`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cruge_user` */

DROP TABLE IF EXISTS `cruge_user`;

CREATE TABLE `cruge_user` (
  `iduser` int(11) NOT NULL AUTO_INCREMENT,
  `regdate` bigint(30) DEFAULT NULL,
  `actdate` bigint(30) DEFAULT NULL,
  `logondate` bigint(30) DEFAULT NULL,
  `username` varchar(64) DEFAULT NULL,
  `email` varchar(45) DEFAULT NULL,
  `password` varchar(64) DEFAULT NULL COMMENT 'Hashed password',
  `authkey` varchar(100) DEFAULT NULL COMMENT 'llave de autentificacion',
  `state` int(11) DEFAULT 0,
  `totalsessioncounter` int(11) DEFAULT 0,
  `currentsessioncounter` int(11) DEFAULT 0,
  PRIMARY KEY (`iduser`)
) ENGINE=InnoDB AUTO_INCREMENT=106 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `cuenta` */

DROP TABLE IF EXISTS `cuenta`;

CREATE TABLE `cuenta` (
  `idcuenta` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(60) DEFAULT NULL,
  `cod` varchar(30) DEFAULT NULL,
  `pertenece` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `nivel` int(11) DEFAULT NULL,
  `tipo` varchar(2) DEFAULT NULL,
  PRIMARY KEY (`idcuenta`)
) ENGINE=InnoDB AUTO_INCREMENT=158 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `datosfactura` */

DROP TABLE IF EXISTS `datosfactura`;

CREATE TABLE `datosfactura` (
  `idpersona` int(11) DEFAULT NULL,
  `nitci` varchar(30) NOT NULL,
  `razonsocial` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`nitci`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `detalledocumento` */

DROP TABLE IF EXISTS `detalledocumento`;

CREATE TABLE `detalledocumento` (
  `iddet` int(11) NOT NULL AUTO_INCREMENT,
  `iddocumento` int(11) DEFAULT NULL,
  `idbitacora` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  `fechaaceptar` date DEFAULT NULL,
  PRIMARY KEY (`iddet`),
  KEY `FK_detalledocumento` (`iddocumento`),
  KEY `FK_detalledocumento_bi` (`idbitacora`),
  CONSTRAINT `FK_detalledocumento` FOREIGN KEY (`iddocumento`) REFERENCES `documento` (`iddocumento`),
  CONSTRAINT `FK_detalledocumento_bi` FOREIGN KEY (`idbitacora`) REFERENCES `bitacora` (`idbitacora`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `deudas` */

DROP TABLE IF EXISTS `deudas`;

CREATE TABLE `deudas` (
  `iddeudas` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` date NOT NULL,
  `monto` decimal(18,2) NOT NULL,
  `estado` int(11) NOT NULL,
  `idempresa` int(11) NOT NULL,
  `idusuario` int(11) NOT NULL,
  PRIMARY KEY (`iddeudas`),
  KEY `fk_empresa_deudas` (`idempresa`),
  KEY `fk_deudas_persona` (`idusuario`),
  CONSTRAINT `fk_deudas_persona` FOREIGN KEY (`idusuario`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_empresa_deudas` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=525 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `distamb` */

DROP TABLE IF EXISTS `distamb`;

CREATE TABLE `distamb` (
  `intdistAmb` int(11) NOT NULL AUTO_INCREMENT,
  `idarea` int(11) NOT NULL,
  `descripcion` text NOT NULL,
  PRIMARY KEY (`intdistAmb`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `documento` */

DROP TABLE IF EXISTS `documento`;

CREATE TABLE `documento` (
  `iddocumento` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `nombre` varchar(45) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `idbitacora` int(11) NOT NULL,
  `tipo` varchar(45) DEFAULT NULL,
  `ruta` varchar(100) NOT NULL,
  `formato` char(1) DEFAULT 'd',
  `estado` int(11) DEFAULT 1,
  PRIMARY KEY (`iddocumento`),
  KEY `idempresa` (`idempresa`),
  KEY `FK_documento_bit_` (`idbitacora`),
  KEY `FK_documento_persona` (`idresponsable`),
  CONSTRAINT `FK_documento_persona` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `documento_ibfk_1` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `dosificacion` */

DROP TABLE IF EXISTS `dosificacion`;

CREATE TABLE `dosificacion` (
  `iddosificar` int(11) NOT NULL AUTO_INCREMENT,
  `fechatramite` date DEFAULT NULL,
  `numfact` bigint(20) DEFAULT NULL,
  `numAut` bigint(20) DEFAULT NULL,
  `responsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `llave` varchar(300) DEFAULT NULL,
  `fechalimite` date DEFAULT NULL,
  `numTramite` int(11) DEFAULT NULL,
  `idpuntoventa` int(11) DEFAULT NULL,
  `cant` int(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  PRIMARY KEY (`iddosificar`),
  KEY `FK_dosificacion_puntoventa` (`idpuntoventa`),
  KEY `dosificacion_persona` (`responsable`),
  KEY `tipo` (`tipo`),
  CONSTRAINT `FK_dosificacion_puntoventa` FOREIGN KEY (`idpuntoventa`) REFERENCES `puntoventa` (`idPuntoVenta`),
  CONSTRAINT `dosificacion_ibfk_1` FOREIGN KEY (`tipo`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `dosificacion_persona` FOREIGN KEY (`responsable`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `empresa` */

DROP TABLE IF EXISTS `empresa`;

CREATE TABLE `empresa` (
  `idempresa` int(11) NOT NULL AUTO_INCREMENT,
  `razonSocial` varchar(200) NOT NULL,
  `nit` bigint(20) NOT NULL,
  `num_empresa` bigint(20) NOT NULL,
  `ter_cliente` int(11) NOT NULL,
  `mesCierre` varchar(45) NOT NULL,
  `direccionFiscal` varchar(45) NOT NULL,
  `telefonoFiscal` bigint(20) NOT NULL,
  `idResponsable` int(11) NOT NULL,
  `actividad` varchar(500) DEFAULT NULL,
  `usuario_OfV` varchar(45) DEFAULT NULL,
  `pass_OfV` varchar(45) DEFAULT NULL,
  `tarjeta_galileo` varchar(45) DEFAULT NULL,
  `pin_galileo` varchar(45) DEFAULT NULL,
  `database` varchar(100) DEFAULT NULL,
  `comision` decimal(18,3) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `obs` varchar(200) DEFAULT NULL,
  `correoAsignado` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`idempresa`),
  KEY `idResponsable` (`idResponsable`),
  CONSTRAINT `empresa_ibfk_1` FOREIGN KEY (`idResponsable`) REFERENCES `responsable` (`idresponsable`)
) ENGINE=InnoDB AUTO_INCREMENT=2591 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `empresaactividad` */

DROP TABLE IF EXISTS `empresaactividad`;

CREATE TABLE `empresaactividad` (
  `idea` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) DEFAULT NULL,
  `idactividad` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idea`),
  KEY `idempresa` (`idempresa`),
  KEY `idactividad` (`idactividad`),
  CONSTRAINT `empresaactividad_ibfk_1` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `empresaactividad_ibfk_2` FOREIGN KEY (`idactividad`) REFERENCES `actividad` (`idActividad`)
) ENGINE=InnoDB AUTO_INCREMENT=1061 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `empresatemp` */

DROP TABLE IF EXISTS `empresatemp`;

CREATE TABLE `empresatemp` (
  `idempresa` int(11) NOT NULL AUTO_INCREMENT,
  `numfact` bigint(20) DEFAULT NULL,
  `numaut` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`idempresa`),
  CONSTRAINT `FK_empresatemp_empresa` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=2591 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `hotelera_actividad` */

DROP TABLE IF EXISTS `hotelera_actividad`;

CREATE TABLE `hotelera_actividad` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `nit` bigint(20) DEFAULT NULL,
  `casamatriz` varchar(200) DEFAULT NULL,
  `razonsocial` varchar(200) DEFAULT NULL,
  `nombrecomercial` varchar(200) DEFAULT NULL,
  `direccion` varchar(250) DEFAULT NULL,
  `tipoestablecimiento` int(11) DEFAULT NULL,
  `descripciontipoestablecimiento` varchar(50) DEFAULT NULL,
  `categoria` int(11) DEFAULT NULL,
  `nthabitaciones` int(11) DEFAULT NULL,
  `nhabitacionessim` int(11) DEFAULT NULL,
  `nhabitacionesdob` int(11) DEFAULT NULL,
  `nhabitacionestri` int(11) DEFAULT NULL,
  `nhabitacionescua` int(11) DEFAULT NULL,
  `nhabitacionesmat` int(11) DEFAULT NULL,
  `nsuites` int(11) DEFAULT NULL,
  `ndepartamentos` int(11) DEFAULT NULL,
  `ncabanas` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `idusuario` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `kardex_registro` */

DROP TABLE IF EXISTS `kardex_registro`;

CREATE TABLE `kardex_registro` (
  `idkardex` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `gestion` int(11) NOT NULL,
  `mes` int(11) NOT NULL,
  `compras` float NOT NULL DEFAULT 0,
  `ventas` float NOT NULL DEFAULT 0,
  `it` float NOT NULL DEFAULT 0,
  `ivas` float NOT NULL DEFAULT 0,
  `saldo_mes_anterior` float NOT NULL DEFAULT 0,
  `saldo_it` float NOT NULL DEFAULT 0,
  `comision` float NOT NULL DEFAULT 0,
  `observaciones` text DEFAULT NULL,
  `notas_celdas` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`notas_celdas`)),
  `constancia_it` varchar(255) DEFAULT NULL,
  `constancia_ivas` varchar(255) DEFAULT NULL,
  `idusuario_creador` int(11) DEFAULT NULL,
  `fecha` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idkardex`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `kardex_sumas` */

DROP TABLE IF EXISTS `kardex_sumas`;

CREATE TABLE `kardex_sumas` (
  `idsuma` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) NOT NULL,
  `mes` int(11) NOT NULL,
  `anio` int(11) NOT NULL,
  `total_ventas` decimal(14,5) DEFAULT 0.00000,
  `compras_total1` decimal(14,5) DEFAULT 0.00000,
  `compras_no_sujeto` decimal(14,5) DEFAULT 0.00000,
  `compras_subtotal` decimal(14,5) DEFAULT 0.00000,
  `compras_descuentos` decimal(14,5) DEFAULT 0.00000,
  `otros_gastos` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT 0,
  `iva_anterior` decimal(14,5) DEFAULT 0.00000,
  `iue` decimal(14,5) DEFAULT 0.00000,
  `comision` decimal(14,5) DEFAULT 0.00000,
  `nota_debito` decimal(14,5) DEFAULT NULL,
  `idusuario_creador` int(11) DEFAULT 0,
  `fecha` timestamp NULL DEFAULT current_timestamp(),
  `permitir_edicion` tinyint(4) DEFAULT 0,
  `tipo_calculo` varchar(50) DEFAULT 'con_iva',
  `observaciones_ventas` varchar(255) DEFAULT NULL,
  `observaciones_sucursales` text DEFAULT NULL,
  `observaciones_compras` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`idsuma`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Table structure for table `kardex_sumas_compras` */

DROP TABLE IF EXISTS `kardex_sumas_compras`;

CREATE TABLE `kardex_sumas_compras` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idsuma` int(11) NOT NULL,
  `fila_index` int(11) NOT NULL,
  `numFactura` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `importe100` decimal(14,5) DEFAULT 0.00000,
  `importeGasolina` decimal(14,5) DEFAULT 0.00000,
  `importeIce100` decimal(14,5) DEFAULT 0.00000,
  `importeIceCredito` decimal(14,5) DEFAULT 0.00000,
  `descuento` decimal(14,5) DEFAULT 0.00000,
  PRIMARY KEY (`id`),
  KEY `idsuma` (`idsuma`),
  CONSTRAINT `kardex_sumas_compras_ibfk_1` FOREIGN KEY (`idsuma`) REFERENCES `kardex_sumas` (`idsuma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Table structure for table `kardex_sumas_pagos` */

DROP TABLE IF EXISTS `kardex_sumas_pagos`;

CREATE TABLE `kardex_sumas_pagos` (
  `idpago` int(11) NOT NULL AUTO_INCREMENT,
  `idsuma` int(11) NOT NULL,
  `monto` decimal(14,2) NOT NULL,
  `fecha_pago` timestamp NULL DEFAULT current_timestamp(),
  `observaciones` varchar(255) DEFAULT NULL,
  `idusuario_creador` int(11) DEFAULT NULL,
  PRIMARY KEY (`idpago`),
  KEY `idsuma` (`idsuma`),
  CONSTRAINT `kardex_sumas_pagos_ibfk_1` FOREIGN KEY (`idsuma`) REFERENCES `kardex_sumas` (`idsuma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

/*Table structure for table `kardex_sumas_ventas` */

DROP TABLE IF EXISTS `kardex_sumas_ventas`;

CREATE TABLE `kardex_sumas_ventas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idsuma` int(11) NOT NULL,
  `idpuntoVenta` int(11) NOT NULL,
  `fila_index` int(11) NOT NULL,
  `numFactura` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `importe` decimal(14,5) DEFAULT 0.00000,
  `importe_digital` decimal(14,5) DEFAULT 0.00000,
  `descuento_digital` decimal(14,5) DEFAULT 0.00000,
  `ice_digital` decimal(14,5) DEFAULT 0.00000,
  PRIMARY KEY (`id`),
  KEY `idsuma` (`idsuma`),
  CONSTRAINT `kardex_sumas_ventas_ibfk_1` FOREIGN KEY (`idsuma`) REFERENCES `kardex_sumas` (`idsuma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

/*Table structure for table `kardex_ventas_detalle` */

DROP TABLE IF EXISTS `kardex_ventas_detalle`;

CREATE TABLE `kardex_ventas_detalle` (
  `iddetalle` int(11) NOT NULL AUTO_INCREMENT,
  `idkardex` int(11) NOT NULL,
  `idpuntoventa` int(11) NOT NULL,
  `manuales` float DEFAULT 0,
  `digitales` float DEFAULT 0,
  PRIMARY KEY (`iddetalle`),
  KEY `idkardex` (`idkardex`),
  KEY `idpuntoventa` (`idpuntoventa`),
  CONSTRAINT `kardex_ventas_detalle_ibfk_1` FOREIGN KEY (`idkardex`) REFERENCES `kardex_registro` (`idkardex`) ON DELETE CASCADE,
  CONSTRAINT `kardex_ventas_detalle_ibfk_2` FOREIGN KEY (`idpuntoventa`) REFERENCES `puntoventa` (`idPuntoVenta`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Table structure for table `mese` */

DROP TABLE IF EXISTS `mese`;

CREATE TABLE `mese` (
  `idmes` int(11) NOT NULL AUTO_INCREMENT,
  `mesl` varchar(50) DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  PRIMARY KEY (`idmes`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `message` */

DROP TABLE IF EXISTS `message`;

CREATE TABLE `message` (
  `id` varchar(50) NOT NULL,
  `remoteId` varchar(200) DEFAULT NULL,
  `from` varchar(50) DEFAULT NULL,
  `to` varchar(50) DEFAULT NULL,
  `body` text DEFAULT NULL,
  `fromMe` tinyint(1) DEFAULT 0,
  `createdAt` datetime DEFAULT NULL,
  `seen` tinyint(1) DEFAULT 0,
  `chatId` varchar(50) DEFAULT NULL,
  `priority` enum('low','normal','high') NOT NULL DEFAULT 'normal',
  PRIMARY KEY (`id`),
  KEY `idx_message_priority_created` (`priority`,`createdAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish2_ci;

/*Table structure for table `mycuentaempresa` */

DROP TABLE IF EXISTS `mycuentaempresa`;

CREATE TABLE `mycuentaempresa` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `folio` int(11) DEFAULT NULL,
  `parcial` varchar(50) DEFAULT NULL,
  `debe` decimal(18,5) DEFAULT 0.00000,
  `haber` decimal(18,5) DEFAULT 0.00000,
  `gestion` int(11) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK_mycuentaempresa` (`idempresa`),
  KEY `FK_mycuentaempresa_cuenta` (`idcuenta`),
  CONSTRAINT `FK_mycuentaempresa` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `FK_mycuentaempresa_cuenta` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `myingresosegresos` */

DROP TABLE IF EXISTS `myingresosegresos`;

CREATE TABLE `myingresosegresos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) DEFAULT NULL,
  `gestion` int(11) DEFAULT NULL,
  `ingresobruto` decimal(18,5) DEFAULT NULL,
  `egreso` decimal(18,5) DEFAULT NULL,
  `pagodebito` decimal(18,5) DEFAULT NULL,
  `gastosbrutos` decimal(18,5) DEFAULT NULL,
  `comprascfiva` decimal(18,5) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  `fechames` date DEFAULT NULL,
  `fechaimpuestos` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK_myingresosegresos` (`idempresa`),
  CONSTRAINT `FK_myingresosegresos` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `nit` */

DROP TABLE IF EXISTS `nit`;

CREATE TABLE `nit` (
  `nit` varchar(20) DEFAULT NULL,
  `razonsocial` text DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `responsable` int(11) DEFAULT NULL,
  `ci` varchar(20) DEFAULT NULL,
  `idpersona` int(11) DEFAULT NULL,
  `numaut` varchar(64) DEFAULT NULL,
  `id` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id`),
  KEY `nit_created_at_index` (`nit`),
  FULLTEXT KEY `nitRazon` (`razonsocial`)
) ENGINE=InnoDB AUTO_INCREMENT=812563 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `nit_temp` */

DROP TABLE IF EXISTS `nit_temp`;

CREATE TABLE `nit_temp` (
  `nit` varchar(20) DEFAULT NULL,
  `razonsocial` varchar(200) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `responsable` int(11) DEFAULT NULL,
  `ci` varchar(20) DEFAULT NULL,
  `idpersona` int(11) DEFAULT NULL,
  `numaut` varchar(64) DEFAULT NULL,
  `id` int(11) NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=580105 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `origen` */

DROP TABLE IF EXISTS `origen`;

CREATE TABLE `origen` (
  `idorigen` int(11) NOT NULL AUTO_INCREMENT,
  `tipo` varchar(50) DEFAULT NULL,
  `idpersona` int(11) NOT NULL,
  PRIMARY KEY (`idorigen`),
  UNIQUE KEY `idpersona` (`idpersona`),
  CONSTRAINT `origen_ibfk_1` FOREIGN KEY (`idpersona`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `otrosservicios` */

DROP TABLE IF EXISTS `otrosservicios`;

CREATE TABLE `otrosservicios` (
  `idotro` int(11) NOT NULL AUTO_INCREMENT,
  `idservicio` int(11) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `precio` decimal(18,3) DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `ano` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  PRIMARY KEY (`idotro`),
  KEY `FK_otrosServicios_servicios` (`idservicio`),
  KEY `FK_otroservi_empre` (`idempresa`),
  CONSTRAINT `FK_otrosServicios_servicios` FOREIGN KEY (`idservicio`) REFERENCES `servicios` (`idservicio`),
  CONSTRAINT `FK_otroservi_empre` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `pagos` */

DROP TABLE IF EXISTS `pagos`;

CREATE TABLE `pagos` (
  `idpago` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` date DEFAULT NULL,
  `monto` decimal(18,3) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `observacion` varchar(200) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `saldo` decimal(18,3) DEFAULT 0.000,
  `deuda` decimal(18,3) DEFAULT 0.000,
  PRIMARY KEY (`idpago`),
  KEY `Fk_empresa_pagos` (`idempresa`),
  KEY `fk_pagos_res` (`idresponsable`),
  CONSTRAINT `Fk_empresa_pagos` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `fk_pagos_res` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB AUTO_INCREMENT=88 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `persona` */

DROP TABLE IF EXISTS `persona`;

CREATE TABLE `persona` (
  `idpersona` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(45) NOT NULL,
  `paterno` varchar(45) NOT NULL,
  `materno` varchar(45) DEFAULT NULL,
  `ci` varchar(45) NOT NULL,
  `direccion` varchar(45) DEFAULT NULL,
  `telefono` varchar(45) DEFAULT NULL,
  `fullname` varchar(200) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `user` int(11) DEFAULT NULL,
  PRIMARY KEY (`idpersona`),
  UNIQUE KEY `unicos_persona` (`ci`),
  KEY `FK_persona` (`user`),
  CONSTRAINT `FK_persona` FOREIGN KEY (`user`) REFERENCES `cruge_user` (`iduser`)
) ENGINE=InnoDB AUTO_INCREMENT=4754 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci CHECKSUM=1 DELAY_KEY_WRITE=1 ROW_FORMAT=DYNAMIC;

/*Table structure for table `proceso` */

DROP TABLE IF EXISTS `proceso`;

CREATE TABLE `proceso` (
  `idproceso` int(11) NOT NULL AUTO_INCREMENT,
  `nombreProceso` varchar(45) DEFAULT NULL,
  `descripcion` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`idproceso`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `ps_pagos` */

DROP TABLE IF EXISTS `ps_pagos`;

CREATE TABLE `ps_pagos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `mes` int(11) DEFAULT NULL,
  `gestion` int(11) DEFAULT NULL,
  `sueldo` decimal(18,5) DEFAULT NULL,
  `cns` decimal(18,5) DEFAULT NULL,
  `afp` decimal(18,5) DEFAULT NULL,
  `aguinaldo` decimal(18,5) DEFAULT NULL,
  `indeminizacion` decimal(18,5) DEFAULT NULL,
  `haberbasico` decimal(18,5) DEFAULT NULL,
  `afppatronal` decimal(18,5) DEFAULT NULL,
  `fechadev` date DEFAULT NULL,
  `fechapago` date DEFAULT NULL,
  `concepto` varchar(200) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `iduse` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `puntoventa` */

DROP TABLE IF EXISTS `puntoventa`;

CREATE TABLE `puntoventa` (
  `idPuntoVenta` int(11) NOT NULL AUTO_INCREMENT,
  `idEmpresa` int(11) NOT NULL,
  `num_sucursall` int(11) NOT NULL,
  `direccion_suc` varchar(45) DEFAULT NULL,
  `nombre` varchar(55) DEFAULT NULL,
  PRIMARY KEY (`idPuntoVenta`),
  KEY `idEmpresa` (`idEmpresa`),
  CONSTRAINT `puntoventa_ibfk_1` FOREIGN KEY (`idEmpresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=2928 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `responsable` */

DROP TABLE IF EXISTS `responsable`;

CREATE TABLE `responsable` (
  `idresponsable` int(11) NOT NULL AUTO_INCREMENT,
  `tipoResponsable` varchar(45) NOT NULL,
  `idPersona` int(11) NOT NULL,
  PRIMARY KEY (`idresponsable`),
  KEY `FK_responsable` (`idPersona`),
  CONSTRAINT `FK_responsable` FOREIGN KEY (`idPersona`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB AUTO_INCREMENT=2539 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci CHECKSUM=1 DELAY_KEY_WRITE=1 ROW_FORMAT=DYNAMIC;

/*Table structure for table `resumenbalance` */

DROP TABLE IF EXISTS `resumenbalance`;

CREATE TABLE `resumenbalance` (
  `idbalance` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) DEFAULT NULL,
  `balanceiue` decimal(18,3) DEFAULT NULL,
  `total` decimal(18,3) DEFAULT NULL,
  `cierre` int(11) DEFAULT NULL,
  `idusuario` int(11) DEFAULT NULL,
  PRIMARY KEY (`idbalance`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `seguimiento` */

DROP TABLE IF EXISTS `seguimiento`;

CREATE TABLE `seguimiento` (
  `idsgto` int(11) NOT NULL AUTO_INCREMENT,
  `idempresa` int(11) DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  `ventas` decimal(18,2) DEFAULT NULL,
  `compras` decimal(18,2) DEFAULT NULL,
  `iva` decimal(18,2) DEFAULT NULL,
  `it` decimal(18,2) DEFAULT NULL,
  `saldoiva` decimal(18,2) DEFAULT NULL,
  `saldoiue` decimal(18,2) DEFAULT NULL,
  `comision` decimal(18,2) DEFAULT NULL,
  `total` decimal(18,2) DEFAULT NULL,
  `observacion` varchar(500) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `pago` decimal(18,2) DEFAULT NULL,
  `cancelado` tinyint(1) DEFAULT 0,
  `ano` int(11) DEFAULT NULL,
  `otro` decimal(18,2) DEFAULT 0.00,
  `combustiblescompra` decimal(18,2) DEFAULT 0.00,
  `ley111770` decimal(18,2) DEFAULT NULL,
  `comprasreales` decimal(18,2) DEFAULT NULL,
  `ntalonarios` int(11) DEFAULT NULL,
  `exento` decimal(18,2) DEFAULT NULL,
  `saldoiva_ant` decimal(18,2) DEFAULT NULL,
  `saldoiue_ant` decimal(18,2) DEFAULT NULL,
  PRIMARY KEY (`idsgto`),
  UNIQUE KEY `mes` (`mes`,`ano`,`idempresa`),
  KEY `FK_seguimiento_emp` (`idempresa`),
  CONSTRAINT `FK_seguimiento_emp` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`)
) ENGINE=InnoDB AUTO_INCREMENT=1050 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `servicios` */

DROP TABLE IF EXISTS `servicios`;

CREATE TABLE `servicios` (
  `idservicio` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(200) DEFAULT NULL,
  `precio` decimal(18,3) DEFAULT NULL,
  `descripcion` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`idservicio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `suma` */

DROP TABLE IF EXISTS `suma`;

CREATE TABLE `suma` (
  `idsuma` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` date DEFAULT NULL,
  `it` decimal(18,2) DEFAULT NULL,
  `iva` decimal(18,2) DEFAULT NULL,
  `saldoiva` decimal(18,2) DEFAULT NULL,
  `saldoit` decimal(18,2) DEFAULT NULL,
  `totalventas` decimal(18,2) DEFAULT NULL,
  `totalcompras` decimal(18,2) DEFAULT NULL,
  `combustiblescompra` decimal(18,2) DEFAULT NULL,
  `ley111770` decimal(18,2) DEFAULT NULL,
  `mes` int(11) DEFAULT NULL,
  `anio` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  PRIMARY KEY (`idsuma`),
  KEY `FK_suma_empresa` (`idempresa`),
  KEY `FK_suma_persona` (`idresponsable`),
  CONSTRAINT `FK_suma_empresa` FOREIGN KEY (`idempresa`) REFERENCES `empresa` (`idempresa`),
  CONSTRAINT `FK_suma_persona` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `sumacomprasdetalle` */

DROP TABLE IF EXISTS `sumacomprasdetalle`;

CREATE TABLE `sumacomprasdetalle` (
  `iddetallesuma` int(11) NOT NULL AUTO_INCREMENT,
  `monto` decimal(18,2) DEFAULT NULL,
  `obs` varchar(50) DEFAULT NULL,
  `idsgto` int(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  `talonario` int(11) DEFAULT NULL,
  PRIMARY KEY (`iddetallesuma`),
  KEY `tipo` (`tipo`),
  KEY `idsgto` (`idsgto`),
  CONSTRAINT `sumacomprasdetalle_ibfk_1` FOREIGN KEY (`tipo`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `sumacomprasdetalle_ibfk_2` FOREIGN KEY (`idsgto`) REFERENCES `seguimiento` (`idsgto`)
) ENGINE=InnoDB AUTO_INCREMENT=80642 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `sumadetalle` */

DROP TABLE IF EXISTS `sumadetalle`;

CREATE TABLE `sumadetalle` (
  `iddetallesuma` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoventa` int(20) DEFAULT NULL,
  `monto` decimal(18,2) DEFAULT NULL,
  `obs` varchar(50) DEFAULT NULL,
  `idsgto` int(11) DEFAULT NULL,
  `talonario` int(11) DEFAULT NULL,
  `electronicas` decimal(18,2) DEFAULT NULL,
  PRIMARY KEY (`iddetallesuma`),
  KEY `FK_sumadetalle_tipofactura` (`talonario`),
  KEY `FK_sumadetalle_seguimiento` (`idsgto`),
  KEY `idpuntoventa` (`idpuntoventa`),
  CONSTRAINT `sumadetalle_ibfk_1` FOREIGN KEY (`idpuntoventa`) REFERENCES `puntoventa` (`idPuntoVenta`),
  CONSTRAINT `sumadetalle_ibfk_2` FOREIGN KEY (`idsgto`) REFERENCES `seguimiento` (`idsgto`)
) ENGINE=InnoDB AUTO_INCREMENT=3588 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `sumatalonarios` */

DROP TABLE IF EXISTS `sumatalonarios`;

CREATE TABLE `sumatalonarios` (
  `idtalonarios` bigint(20) NOT NULL AUTO_INCREMENT,
  `factini` int(11) DEFAULT NULL,
  `factfin` int(11) DEFAULT NULL,
  `talonario` int(11) DEFAULT NULL,
  `numAut` varchar(20) DEFAULT NULL,
  `idsumadetalle` int(11) DEFAULT NULL,
  `monto` decimal(18,2) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  PRIMARY KEY (`idtalonarios`),
  KEY `FK_sumatalonarios_sumadetalle` (`idsumadetalle`),
  CONSTRAINT `FK_sumatalonarios_sumadetalle` FOREIGN KEY (`idsumadetalle`) REFERENCES `sumadetalle` (`iddetallesuma`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9962 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `sumaventassdetalle` */

DROP TABLE IF EXISTS `sumaventassdetalle`;

CREATE TABLE `sumaventassdetalle` (
  `iddetallesuma` bigint(11) NOT NULL AUTO_INCREMENT,
  `nfact` bigint(20) DEFAULT NULL,
  `monto` decimal(18,2) DEFAULT NULL,
  `obs` varchar(50) DEFAULT NULL,
  `idtalonario` bigint(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  PRIMARY KEY (`iddetallesuma`),
  KEY `tipo` (`tipo`),
  KEY `idsumadetallesuma` (`idtalonario`),
  CONSTRAINT `FK_sumaventassdetalle_talonarios` FOREIGN KEY (`idtalonario`) REFERENCES `sumatalonarios` (`idtalonarios`) ON DELETE CASCADE,
  CONSTRAINT `sumaventassdetalle_ibfk_1` FOREIGN KEY (`tipo`) REFERENCES `tipofactura` (`idtipo`)
) ENGINE=InnoDB AUTO_INCREMENT=292452 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `talonario` */

DROP TABLE IF EXISTS `talonario`;

CREATE TABLE `talonario` (
  `idtalonario` int(11) NOT NULL AUTO_INCREMENT,
  `fecha` date DEFAULT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `ini` int(11) DEFAULT NULL,
  `fin` int(11) DEFAULT NULL,
  `iddosificacion` int(11) DEFAULT NULL,
  PRIMARY KEY (`idtalonario`),
  KEY `dosificaion_talonario` (`iddosificacion`),
  CONSTRAINT `dosificaion_talonario` FOREIGN KEY (`iddosificacion`) REFERENCES `dosificacion` (`iddosificar`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `tbaux` */

DROP TABLE IF EXISTS `tbaux`;

CREATE TABLE `tbaux` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `idusu` int(11) DEFAULT NULL,
  `empresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `tipofactura` */

DROP TABLE IF EXISTS `tipofactura`;

CREATE TABLE `tipofactura` (
  `idtipo` int(11) NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) DEFAULT NULL,
  `abr` varchar(3) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `cat` int(11) DEFAULT 1,
  `valor` varchar(3) DEFAULT NULL,
  PRIMARY KEY (`idtipo`)
) ENGINE=InnoDB AUTO_INCREMENT=85 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `trabajo` */

DROP TABLE IF EXISTS `trabajo`;

CREATE TABLE `trabajo` (
  `idtrabajo` int(11) NOT NULL AUTO_INCREMENT,
  `idservicio` int(11) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `descripcion` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`idtrabajo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `trans_construccion` */

DROP TABLE IF EXISTS `trans_construccion`;

CREATE TABLE `trans_construccion` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `nit` bigint(20) DEFAULT NULL,
  `sociedadaccidentada` int(11) DEFAULT NULL,
  `numtestimonio` varchar(20) DEFAULT NULL,
  `fechasuscripcion` date DEFAULT NULL,
  `razonsocial` varchar(100) DEFAULT NULL,
  `nitsocios` bigint(20) DEFAULT NULL,
  `nidentificacion` int(11) DEFAULT NULL,
  `ncontrato` varchar(20) DEFAULT NULL,
  `fechacontrato` date DEFAULT NULL,
  `importetotal` decimal(14,2) DEFAULT NULL,
  `ncontratomod` varchar(20) DEFAULT NULL,
  `fechacontratomod` date DEFAULT NULL,
  `importetotalmod` decimal(14,2) DEFAULT NULL,
  `tipoconstruccion` int(11) DEFAULT NULL,
  `destino` int(11) DEFAULT NULL,
  `tiempo` int(11) DEFAULT NULL,
  `periodoplanilla` int(11) DEFAULT NULL,
  `descripcionperiodo` varchar(15) DEFAULT NULL,
  `financiamiento` int(11) DEFAULT NULL,
  `nombreentidad` varchar(100) DEFAULT NULL,
  `nombrepropietario` varchar(100) DEFAULT NULL,
  `nitpro` varchar(14) DEFAULT NULL,
  `nombreinmueble` varchar(100) DEFAULT NULL,
  `departmento` varchar(50) DEFAULT NULL,
  `municipio` varchar(50) DEFAULT NULL,
  `ciudad` varchar(50) DEFAULT NULL,
  `direccion` varchar(100) DEFAULT NULL,
  `permiso` varchar(50) DEFAULT NULL,
  `fechaaprobacion` date DEFAULT NULL,
  `totalmetros2` varchar(50) DEFAULT NULL,
  `costou` decimal(14,2) DEFAULT NULL,
  `costototalmate` decimal(14,2) DEFAULT NULL,
  `costototalmano` decimal(14,2) DEFAULT NULL,
  `costototalgasto` decimal(14,2) DEFAULT NULL,
  `costototalbien` decimal(14,2) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `user` int(11) DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  `created_at` date DEFAULT NULL,
  `updated_at` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `tipoconstruccion` (`tipoconstruccion`),
  KEY `destino` (`destino`),
  KEY `financiamiento` (`financiamiento`),
  KEY `periodoplanilla` (`periodoplanilla`),
  KEY `sociedadaccidentada` (`sociedadaccidentada`),
  CONSTRAINT `trans_construccion_ibfk_1` FOREIGN KEY (`tipoconstruccion`) REFERENCES `trans_tipo` (`id`),
  CONSTRAINT `trans_construccion_ibfk_3` FOREIGN KEY (`destino`) REFERENCES `trans_tipo` (`id`),
  CONSTRAINT `trans_construccion_ibfk_4` FOREIGN KEY (`financiamiento`) REFERENCES `trans_tipo` (`id`),
  CONSTRAINT `trans_construccion_ibfk_5` FOREIGN KEY (`periodoplanilla`) REFERENCES `trans_tipo` (`id`),
  CONSTRAINT `trans_construccion_ibfk_6` FOREIGN KEY (`sociedadaccidentada`) REFERENCES `trans_tipo` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `trans_inmueble` */

DROP TABLE IF EXISTS `trans_inmueble`;

CREATE TABLE `trans_inmueble` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `nidentificacion` int(11) DEFAULT NULL,
  `nit` bigint(20) DEFAULT NULL,
  `nombre` varchar(100) DEFAULT NULL,
  `periodoplanillaIni` date DEFAULT NULL,
  `periodoplanillafin` date DEFAULT NULL,
  `nplanilla` varchar(50) DEFAULT NULL,
  `descripcion` varchar(50) DEFAULT NULL,
  `unidad` varchar(10) DEFAULT NULL,
  `cantacu` decimal(10,2) DEFAULT NULL,
  `cantconsp` decimal(10,2) DEFAULT NULL,
  `cantconsa` decimal(10,2) DEFAULT NULL,
  `costomatacuant` decimal(10,2) DEFAULT NULL,
  `costomatper` decimal(10,2) DEFAULT NULL,
  `costomatacu` decimal(10,2) DEFAULT NULL,
  `costomanoper` decimal(10,2) DEFAULT NULL,
  `costomanoactper` decimal(10,2) DEFAULT NULL,
  `costomanoacuact` decimal(10,2) DEFAULT NULL,
  `gastoindirectoperant` decimal(10,2) DEFAULT NULL,
  `gastoindirectoperact` decimal(10,2) DEFAULT NULL,
  `gastoindirectoacu_h_peract` decimal(10,2) DEFAULT NULL,
  `costototal` decimal(10,2) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `user` int(11) DEFAULT NULL,
  `created_at` date DEFAULT NULL,
  `updated_at` date DEFAULT NULL,
  `idempresa` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `trans_tipo` */

DROP TABLE IF EXISTS `trans_tipo`;

CREATE TABLE `trans_tipo` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `descripcion` varchar(60) DEFAULT NULL,
  `cod` tinyint(4) DEFAULT NULL,
  `estado` int(11) DEFAULT 1,
  `grupo` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

/*Table structure for table `valor` */

DROP TABLE IF EXISTS `valor`;

CREATE TABLE `valor` (
  `idpocentaje` int(11) DEFAULT NULL,
  `nombre` varchar(60) NOT NULL,
  `valor` varchar(30) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `responsable` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  PRIMARY KEY (`nombre`),
  KEY `FK_porcentaje_porcentaje` (`responsable`),
  CONSTRAINT `FK_porcentaje_porcentaje` FOREIGN KEY (`responsable`) REFERENCES `persona` (`idpersona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `venta` */

DROP TABLE IF EXISTS `venta`;

CREATE TABLE `venta` (
  `idventa` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `nitCliente` bigint(20) NOT NULL,
  `razonSocial` varchar(500) NOT NULL,
  `numFact` bigint(20) NOT NULL,
  `numAut` decimal(18,0) NOT NULL,
  `fechaCliente` date NOT NULL,
  `totalFact` decimal(18,3) NOT NULL,
  `importeIce` decimal(18,3) NOT NULL,
  `importeExento` decimal(18,3) NOT NULL,
  `importeNeto` decimal(18,3) NOT NULL,
  `debitoFiscal` decimal(18,3) NOT NULL,
  `codigoControl` varchar(45) NOT NULL,
  `mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `idrubro` int(11) NOT NULL,
  `tipo` int(11) DEFAULT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  PRIMARY KEY (`idventa`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta` (`tipo`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_nit` (`nitCliente`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  CONSTRAINT `FK_venta_cuenta` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `FK_venta_tipo_` FOREIGN KEY (`tipo`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `venta_ibfk_1` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB AUTO_INCREMENT=97735 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `ventaagrupadas` */

DROP TABLE IF EXISTS `ventaagrupadas`;

CREATE TABLE `ventaagrupadas` (
  `idventa` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechaCliente` date NOT NULL,
  `numFactini` bigint(20) NOT NULL,
  `numFactfin` bigint(20) NOT NULL,
  `numAut` varchar(70) NOT NULL,
  `tipoestado` int(11) DEFAULT NULL,
  `importeTotal` decimal(18,5) NOT NULL,
  `importeice` decimal(18,5) NOT NULL,
  `importetotalexentas` decimal(18,5) NOT NULL,
  `importetotalgravadas` decimal(18,5) NOT NULL,
  `importedebito` decimal(18,5) NOT NULL,
  `debitofiscal` decimal(18,5) NOT NULL,
  `mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  `fechaClientefin` date DEFAULT NULL,
  `cantidad` int(11) DEFAULT 0,
  `derechoFiscal` varchar(10) DEFAULT 'SI',
  `estadoConsolidado` varchar(20) DEFAULT 'CONSOLIDADO',
  `detalle` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`idventa`),
  UNIQUE KEY `duplicados_fact` (`numFactini`,`numFactfin`,`numAut`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta` (`tipoestado`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  CONSTRAINT `FK_venta_cuenta_a` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_a` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona_a` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `FK_venta_tipo_a` FOREIGN KEY (`tipoestado`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `fk_venta_puntoventa_a` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB AUTO_INCREMENT=53109 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `ventacreditodebito` */

DROP TABLE IF EXISTS `ventacreditodebito`;

CREATE TABLE `ventacreditodebito` (
  `idventa` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechanota` date NOT NULL,
  `numnota` bigint(20) NOT NULL,
  `numAutnota` decimal(18,0) NOT NULL,
  `nitCliente` bigint(13) NOT NULL,
  `razonSocial` varchar(500) NOT NULL,
  `importeTotaldevolucion` decimal(18,2) NOT NULL,
  `debitofiscal` decimal(18,2) NOT NULL,
  `codigoControl` varchar(17) NOT NULL,
  `fechafactura` date NOT NULL,
  `numFact` bigint(20) NOT NULL,
  `numAut` varchar(64) NOT NULL,
  `importeTotalfact` decimal(18,2) NOT NULL,
  `mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idventa`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  CONSTRAINT `FK_venta_cuenta_dc` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_dc` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona_dc` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_venta_puntoventa_dc` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `ventaestaciones` */

DROP TABLE IF EXISTS `ventaestaciones`;

CREATE TABLE `ventaestaciones` (
  `idventa` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechaCliente` date NOT NULL,
  `numFact` bigint(20) NOT NULL,
  `numAut` varchar(64) NOT NULL,
  `tipoestado` int(11) DEFAULT NULL,
  `nitCliente` varchar(20) NOT NULL,
  `razonSocial` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci NOT NULL,
  `importeTotal` decimal(18,5) NOT NULL,
  `descuento` decimal(18,5) NOT NULL,
  `importedebito` decimal(18,5) NOT NULL,
  `debitofiscal` decimal(18,5) NOT NULL,
  `codigoControl` varchar(17) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci NOT NULL,
  `placa` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `pais` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `tipoenvase` varchar(2) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `tipoproducto` varchar(2) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci DEFAULT NULL,
  `autorizacion` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci DEFAULT '0',
  `mes` varchar(45) CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci NOT NULL,
  `ano` int(11) NOT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idventa`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta` (`tipoestado`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  CONSTRAINT `FK_venta_cuenta_e` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_e` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona_e` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `FK_venta_tipo_e` FOREIGN KEY (`tipoestado`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `fk_venta_puntoventa_e` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB AUTO_INCREMENT=1604483 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*Table structure for table `ventaestandar` */

DROP TABLE IF EXISTS `ventaestandar`;

CREATE TABLE `ventaestandar` (
  `idventa` bigint(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechaCliente` date NOT NULL,
  `numFact` bigint(20) NOT NULL,
  `numAut` varchar(64) NOT NULL,
  `tipoestado` int(11) DEFAULT NULL,
  `nitCliente` varchar(20) NOT NULL,
  `razonSocial` varchar(255) NOT NULL,
  `importeTotal` decimal(18,5) NOT NULL,
  `importeICETasa` decimal(18,5) NOT NULL,
  `exportacionexentos` decimal(18,5) NOT NULL,
  `ventastasa` decimal(18,5) NOT NULL,
  `subtotal` decimal(18,5) NOT NULL,
  `descuento` decimal(18,5) NOT NULL,
  `importedebito` decimal(18,5) NOT NULL,
  `debitofiscal` decimal(18,5) NOT NULL,
  `codigoControl` varchar(17) NOT NULL,
  `mes` int(11) NOT NULL,
  `ano` int(11) NOT NULL,
  `estado` int(11) DEFAULT 1,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  `complemento` varchar(2) DEFAULT NULL,
  `importecard` decimal(18,5) DEFAULT 0.00000,
  `importeIEHD` decimal(18,5) DEFAULT 0.00000,
  `importeIPJ` decimal(18,5) DEFAULT 0.00000,
  `tasas` decimal(18,5) DEFAULT 0.00000,
  `noiva` decimal(18,5) DEFAULT 0.00000,
  `tipoventa` tinyint(4) DEFAULT 0,
  `derecho` varchar(4) DEFAULT NULL,
  `consolidado` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`idventa`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta` (`tipoestado`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  KEY `num_aut_fac_` (`numAut`),
  KEY `fechas` (`fechaCliente`),
  KEY `nit` (`nitCliente`),
  KEY `num_fact` (`numFact`),
  KEY `razon` (`razonSocial`),
  KEY `mes` (`mes`),
  KEY `anio` (`ano`),
  CONSTRAINT `FK_venta_cuenta_n` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_n` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona_n` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `FK_venta_tipo_n` FOREIGN KEY (`tipoestado`) REFERENCES `tipofactura` (`idtipo`),
  CONSTRAINT `fk_venta_puntoventa_n` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB AUTO_INCREMENT=4455576 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `ventareintegros` */

DROP TABLE IF EXISTS `ventareintegros`;

CREATE TABLE `ventareintegros` (
  `idventa` int(11) NOT NULL AUTO_INCREMENT,
  `idpuntoVenta` int(11) NOT NULL,
  `especificacion` int(11) DEFAULT NULL,
  `num` bigint(20) NOT NULL,
  `fechaCliente` date NOT NULL,
  `importeTotal` decimal(18,2) NOT NULL,
  `debitofiscal` decimal(18,2) NOT NULL,
  `mes` varchar(45) NOT NULL,
  `ano` int(11) NOT NULL,
  `estado` int(11) DEFAULT NULL,
  `idresponsable` int(11) DEFAULT NULL,
  `idcuenta` int(11) DEFAULT NULL,
  `idrazonsocial` int(11) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`idventa`),
  KEY `idpuntoVenta` (`idpuntoVenta`),
  KEY `FK_venta_persona` (`idresponsable`),
  KEY `FK_venta_cuenta` (`idcuenta`),
  KEY `FK_venta_nit_` (`idrazonsocial`),
  CONSTRAINT `FK_venta_cuenta_r` FOREIGN KEY (`idcuenta`) REFERENCES `cuenta` (`idcuenta`),
  CONSTRAINT `FK_venta_nit_r` FOREIGN KEY (`idrazonsocial`) REFERENCES `nit` (`id`),
  CONSTRAINT `FK_venta_persona_r` FOREIGN KEY (`idresponsable`) REFERENCES `persona` (`idpersona`),
  CONSTRAINT `fk_venta_puntoventa_r` FOREIGN KEY (`idpuntoVenta`) REFERENCES `puntoventa` (`idPuntoVenta`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

/*Table structure for table `vw_control_resumen` */

DROP TABLE IF EXISTS `vw_control_resumen`;

/*!50001 DROP VIEW IF EXISTS `vw_control_resumen` */;
/*!50001 DROP TABLE IF EXISTS `vw_control_resumen` */;

/*!50001 CREATE TABLE  `vw_control_resumen`(
 `idregistro` bigint(20) ,
 `razonSocial` varchar(200) ,
 `nit` bigint(20) ,
 `gestion` int(11) ,
 `nombre_mes` varchar(20) ,
 `ventas` decimal(18,5) ,
 `compras` decimal(18,5) ,
 `iva` decimal(18,5) ,
 `it` decimal(18,5) ,
 `saldo_iva` decimal(18,5) ,
 `saldo_iue` decimal(18,5) ,
 `comision` decimal(18,5) ,
 `total` decimal(18,5) ,
 `estado` enum('borrador','enviado','aprobado','rechazado') ,
 `responsable` varchar(91) ,
 `created_at` timestamp 
)*/;

/*Table structure for table `vw_control_pendientes` */

DROP TABLE IF EXISTS `vw_control_pendientes`;

/*!50001 DROP VIEW IF EXISTS `vw_control_pendientes` */;
/*!50001 DROP TABLE IF EXISTS `vw_control_pendientes` */;

/*!50001 CREATE TABLE  `vw_control_pendientes`(
 `idregistro` bigint(20) ,
 `razonSocial` varchar(200) ,
 `nombre_mes` varchar(20) ,
 `gestion` int(11) ,
 `total` decimal(18,5) ,
 `estado` enum('borrador','enviado','aprobado','rechazado') ,
 `fecha_envio` datetime ,
 `dias_pendiente` int(8) 
)*/;

/*View structure for view vw_control_resumen */

/*!50001 DROP TABLE IF EXISTS `vw_control_resumen` */;
/*!50001 DROP VIEW IF EXISTS `vw_control_resumen` */;

/*!50001 CREATE ALGORITHM=UNDEFINED DEFINER=`daniel`@`%` SQL SECURITY DEFINER VIEW `vw_control_resumen` AS select `r`.`idregistro` AS `idregistro`,`e`.`razonSocial` AS `razonSocial`,`e`.`nit` AS `nit`,`p`.`gestion` AS `gestion`,`p`.`nombre_mes` AS `nombre_mes`,`r`.`ventas` AS `ventas`,`r`.`compras` AS `compras`,`r`.`iva` AS `iva`,`r`.`it` AS `it`,`r`.`saldo_iva` AS `saldo_iva`,`r`.`saldo_iue` AS `saldo_iue`,`r`.`comision` AS `comision`,`r`.`total` AS `total`,`r`.`estado` AS `estado`,concat(`per`.`nombre`,' ',`per`.`paterno`) AS `responsable`,`r`.`created_at` AS `created_at` from (((`control_registros` `r` join `empresa` `e` on(`r`.`idempresa` = `e`.`idempresa`)) join `control_periodos` `p` on(`r`.`idperiodo` = `p`.`idperiodo`)) join `persona` `per` on(`r`.`idresponsable` = `per`.`idpersona`)) */;

/*View structure for view vw_control_pendientes */

/*!50001 DROP TABLE IF EXISTS `vw_control_pendientes` */;
/*!50001 DROP VIEW IF EXISTS `vw_control_pendientes` */;

/*!50001 CREATE ALGORITHM=UNDEFINED DEFINER=`daniel`@`%` SQL SECURITY DEFINER VIEW `vw_control_pendientes` AS select `r`.`idregistro` AS `idregistro`,`e`.`razonSocial` AS `razonSocial`,`p`.`nombre_mes` AS `nombre_mes`,`p`.`gestion` AS `gestion`,`r`.`total` AS `total`,`r`.`estado` AS `estado`,`r`.`fecha_envio` AS `fecha_envio`,to_days(current_timestamp()) - to_days(`r`.`fecha_envio`) AS `dias_pendiente` from ((`control_registros` `r` join `empresa` `e` on(`r`.`idempresa` = `e`.`idempresa`)) join `control_periodos` `p` on(`r`.`idperiodo` = `p`.`idperiodo`)) where `r`.`estado` = 'enviado' order by `r`.`fecha_envio` */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
