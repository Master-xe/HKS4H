
1.- Verificación de diferencias y homologación de ambientes:

2.- Clonación/Resplado de la Base de Datos en Producción:

    2.1- Estrcutura y Procedimientos Almacenados:

        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --routines --skip-triggers --skip-add-drop-table --no-data --databases portalcfdi --user root -p > TablesStructureAndStoredProcedures.sql

    2.2- Datos/Información segmentados por tabla

        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi cancellations --user root -p > cancellations.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi ccfdirequests --user root -p > ccfdirequests.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi companies --user root -p > companies.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi crequests --user root -p > crequests.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi cresponses --user root -p > cresponses.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi crones --user root -p > crones.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi cronesexec --user root -p > cronesexec.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi downloads --user root -p > downloads.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi koneshdata --user root -p > koneshdata.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi koneshrequests --user root -p > koneshrequests.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi metadata --user root -p > metadata.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi passwords --user root -p > passwords.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi profiles --user root -p > profiles.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi saparchived --user root -p > saparchived.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi sapdocuments --user root -p > sapdocuments.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi settings --user root -p > settings.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi users --user root -p > users.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi uuidrequests --user root -p > uuidrequests.sql
        mysqldump --host=localhost --port=3306 --default-character-set=utf8 --column-statistics=FALSE --no-create-info=TRUE --skip-triggers --skip-comments --verbose portalcfdi verifications --user root -p > verifications.sql

    2.3- Ejecución del respaldo en el siguiente órden:

        SET GLOBAL log_bin_trust_function_creators = 1;
        -- Lo anterior es para que permita agregar correctamente las funciones: fn_getNewStatus, fn_SAPEval, fn_KoneshEval, fn_KoneshAndSAPEval.
        source TablesStructureAndStoredProcedures.sql

        source profiles.sql
        source users.sql
        source passwords.sql


        source companies.sql
        source crequests.sql
        source cancellations.sql
        source cresponses.sql
        source downloads.sql
        source metadata.sql
        source settings.sql


        source saparchived.sql
        source sapdocuments.sql


        source crones.sql
        source cronesexec.sql
        source uuidrequests.sql
        source ccfdirequests.sql
        source koneshrequests.sql
        source koneshdata.sql
        source verifications.sql

3.- Solución:

    Se agregó un campo adicional a la tabla portalcfdi.companies para clasificar cada sociedad en qué versión del ERP/SAP está implementada.
    De esta forma facilitará del lado de CanPro cambiar el flujo para las demás entidades, cuando sean migradas a la nueva versión de SAP S4/Hana, siempre y cuando se mantengan exactamente las mismas condiciones de este requerimiento.
    No se agregará esta opción a nivel de interfaz de usuario, debido a que debe ser un cambio controlado. Para el caso de dar de alta una nueva sociedad, se asignará por default ECC.
    Valdría la pena la negociación para dar de alta nuevas entidades/sociedades, por el consumo de las peticiones con el PAC/Connexial.

    ALTER TABLE portalcfdi.companies ADD COLUMN sapversion ENUM('ECC','S4H') NOT NULL DEFAULT 'ECC';

    UPDATE portalcfdi.companies SET sapversion = 'S4H' WHERE crfc = 'CNC820428674';

    * Actualizar procedimiento almacenado company_insert para agregar por default ECC al dar de alta una nueva empresa.
    * Actulizar script companies.sql correspondiente a la creación de la tabla de empresas con el nuevo campo sapversion.

    Procedimiento Almacenado Actual y Adaptación:
    * Solicitaron considerar y permitir la convivencia entre ERPs. De esta manera se resuelve casos en los que la información aún exista en ECC.
    - Se mantiene el flujo y condiciones iniciales. El cambio o adaptación es a partir de recibir la información de ECC.
    - Siempre debe responder con almenos el UUID y el estatus/resultado de búsqueda.
    - Si no existe o no encuentra registros,  el valor debe ser N.
    - Única y exclusivamente para SIX/169 se buscará en ECC.

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE cancellations_viewsap()
    BEGIN

        SELECT
            cfdiuuid,
            IF( ISNULL(koneshdata.docDate) OR (LENGTH(TRIM(koneshdata.docDate)) = 0), metadata.issueDate, koneshdata.docDate) AS issueDate,
            IF( ISNULL(koneshdata.docType) OR (LENGTH(TRIM(koneshdata.docType)) = 0), metadata.cfditype, koneshdata.docType) AS cfditype,
            IF( ISNULL(koneshdata.emiRFC) OR (LENGTH(TRIM(koneshdata.emiRFC)) = 0), metadata.rfcEmitter, koneshdata.emiRFC) AS rfcEmitter,
            IF( ISNULL(koneshdata.recRFC) OR (LENGTH(TRIM(koneshdata.recRFC)) = 0), metadata.rfcReceiver, koneshdata.recRFC) AS rfcReceiver,
            IF( ISNULL(koneshdata.folio) OR (LENGTH(TRIM(koneshdata.folio)) = 0), metadata.folio, koneshdata.folio) AS folio,
            IF( ISNULL(koneshdata.serie) OR (LENGTH(TRIM(koneshdata.serie)) = 0), metadata.serie, koneshdata.serie) AS serie,
            IF( koneshdata.total > 0, koneshdata.total, metadata.amount ) AS amount
        FROM
            cancellations
        LEFT JOIN
            koneshdata ON koneshdata.uuid = cfdiuuid
        LEFT JOIN
            metadata ON metadata.uuid = cfdiuuid
        WHERE
            response = 'Pendiente'
        AND
            curstage = 'PAC'
        AND
            cancellations.status IN(1,12);

    END $$
    DELIMITER ;

-- SELECT document, cfdiuuid, curstage, receipt, updated, elapsed, status, usernameid FROM cancellations WHERE response = 'Pendiente' AND curstage = 'PAC' AND status IN(1,12);

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE cancellations_viewsap()
    BEGIN

        SELECT
            c.cfdiuuid,
            k.docDate   AS issueDate,
            k.docType   AS cfditype,
            k.emiRFC    AS rfcEmitter,
            k.recRFC    AS rfcReceiver,
            k.folio,
            k.serie,
            k.total     AS amount
        FROM
            cancellations c
        INNER JOIN
            koneshdata k ON k.uuid = c.cfdiuuid
        WHERE
            c.response = 'Pendiente'
        AND
            c.curstage = 'PAC'
        AND
            c.status IN(1,12)

        UNION ALL

        SELECT
            c.cfdiuuid,
            m.issueDate,
            m.cfditype,
            m.rfcEmitter,
            m.rfcReceiver,
            m.folio,
            m.serie,
            m.amount
        FROM
            cancellations c
        INNER JOIN
            metadata m ON m.uuid = c.cfdiuuid
        LEFT JOIN
            koneshdata k ON k.uuid = c.cfdiuuid
        WHERE
            c.response = 'Pendiente'
        AND
            c.curstage = 'PAC'
        AND
            c.status IN(1,12);

    END $$
    DELIMITER ;

    -----------

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE sapdocument_insert
    (
        IN yuud     VARCHAR(36),
        IN augbl    VARCHAR(10),
        IN belnr    VARCHAR(10),
        IN blart    VARCHAR(2),
        IN bstat    VARCHAR(2),
        IN budat    VARCHAR(8),
        IN bukrs    VARCHAR(4),
        IN ibelnr   VARCHAR(12),
        IN iblart   VARCHAR(10),
        IN isgtxt   VARCHAR(80),
        IN ktokk    VARCHAR(4),
        IN lifnr    VARCHAR(10),
        IN sgtxt    VARCHAR(50),
        IN sstat    VARCHAR(1),
        IN waers    VARCHAR(5),
        IN xblnr    VARCHAR(16),
        IN zlsch    VARCHAR(1)
    )
    BEGIN

        SET @xbelnr := (SELECT IF(belnr IS NULL, '_', belnr));
        SET @xktokk := (SELECT IF(ktokk IS NULL, '_', ktokk));
        SET @xlifnr := (SELECT IF(lifnr IS NULL, '0', lifnr));
        SET @xwaers := (SELECT IF(waers IS NULL, 'XXX', waers));
        SET @xibelnr := (SELECT IF(ibelnr IS NULL, '_', ibelnr));

        SELECT document, status INTO @docid, @estatus FROM cancellations WHERE cfdiuuid = yuud AND response = 'Pendiente' ORDER BY document DESC LIMIT 1;

        IF sstat = 'M' THEN

            INSERT INTO saparchived VALUES(0, '_', yuud, augbl, @xbelnr, blart, bstat, budat, bukrs, @xibelnr, iblart, isgtxt, @xktokk, @xlifnr, sgtxt, sstat, @xwaers, xblnr, zlsch, now());
            UPDATE cancellations SET curstage = 'SAP', updated = now() WHERE document = @docid;

        ELSEIF sstat = 'N' THEN

            SET @cid := (SELECT cmpnyid FROM crequests INNER JOIN cancellations ON request = requestp WHERE document = @docid);

            IF @cid = 3 THEN
                UPDATE cancellations SET curstage = 'SAP', status = (@estatus + 100), updated = now() WHERE document = @docid;
            ELSE
                UPDATE cancellations SET response = 'Manual', curstage = 'USR', status = 14, updated = now() WHERE document = @docid;
                INSERT INTO sapdocuments VALUES(yuud, augbl, @xbelnr, blart, bstat, budat, bukrs, @xibelnr, iblart, isgtxt, @xktokk, @xlifnr, sgtxt, sstat, @xwaers, xblnr, zlsch, now());
            END IF;

        ELSE

            INSERT INTO sapdocuments VALUES(yuud, augbl, @xbelnr, blart, bstat, budat, bukrs, @xibelnr, iblart, isgtxt, @xktokk, @xlifnr, sgtxt, sstat, @xwaers, xblnr, zlsch, now());
            SET @result := 0;

            IF @estatus = 1 THEN
                SET @result := fn_KoneshAndSAPEval(yuud, sstat, bstat, augbl);
            ELSEIF @estatus = 12 THEN
                SET @result := fn_SAPEval(sstat, bstat, augbl);
            END IF;

            UPDATE cancellations SET response =
            CASE
                WHEN @result = 1 THEN 'Aceptacion'
                WHEN @result = 2 THEN 'Rechazo'
                ELSE 'Manual'
            END,
            curstage = 'SAP', status = 14, updated = now()
            WHERE document = @docid;

        END IF;

    END $$
    DELIMITER ;

    ----------

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE cancellations_viewsaps4()
    BEGIN

        SELECT
            c.cfdiuuid,
            k.docDate   AS issueDate,
            k.docType   AS cfditype,
            k.emiRFC    AS rfcEmitter,
            k.recRFC    AS rfcReceiver,
            k.folio,
            k.serie,
            k.total     AS amount
        FROM
            cancellations c
        INNER JOIN
            koneshdata k ON k.uuid = c.cfdiuuid
        WHERE
            c.response = 'Pendiente'
        AND
            c.status IN(101,112)
        AND
            k.recRFC = 'CNC820428674'

        UNION ALL

        SELECT
            c.cfdiuuid,
            m.issueDate,
            m.cfditype,
            m.rfcEmitter,
            m.rfcReceiver,
            m.folio,
            m.serie,
            m.amount
        FROM
            cancellations c
        INNER JOIN
            metadata m ON m.uuid = c.cfdiuuid
        LEFT JOIN
            koneshdata k ON k.uuid = c.cfdiuuid
        WHERE
            c.response = 'Pendiente'
        AND
            c.status IN(101,112)
        AND
            m.rfcReceiver = 'CNC820428674';

    END $$
    DELIMITER ;

    ----------

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE saps4document_insert
    (
        IN yuud     VARCHAR(36),
        IN augbl    VARCHAR(10),
        IN belnr    VARCHAR(10),
        IN blart    VARCHAR(2),
        IN bstat    VARCHAR(2),
        IN budat    VARCHAR(8),
        IN bukrs    VARCHAR(4),
        IN ibelnr   VARCHAR(12),
        IN iblart   VARCHAR(10),
        IN isgtxt   VARCHAR(80),
        IN ktokk    VARCHAR(4),
        IN lifnr    VARCHAR(10),
        IN sgtxt    VARCHAR(50),
        IN sstat    VARCHAR(1),
        IN waers    VARCHAR(5),
        IN xblnr    VARCHAR(16),
        IN zlsch    VARCHAR(1)
    )
    BEGIN

        SET @xbelnr := (SELECT IF(belnr IS NULL, '_', belnr));
        SET @xktokk := (SELECT IF(ktokk IS NULL, '_', ktokk));
        SET @xlifnr := (SELECT IF(lifnr IS NULL, '0', lifnr));
        SET @xwaers := (SELECT IF(waers IS NULL, 'XXX', waers));
        SET @xibelnr := (SELECT IF(ibelnr IS NULL, '_', ibelnr));

        SELECT document, status INTO @docid, @estatus FROM cancellations WHERE cfdiuuid = yuud AND response = 'Pendiente' ORDER BY document DESC LIMIT 1;

        IF sstat = 'M' THEN

            INSERT INTO saparchived VALUES(0, '_', yuud, augbl, @xbelnr, blart, bstat, budat, bukrs, @xibelnr, iblart, isgtxt, @xktokk, @xlifnr, sgtxt, sstat, @xwaers, xblnr, zlsch, now());
            UPDATE cancellations SET curstage = 'SAP', updated = now() WHERE document = @docid;

        ELSE

            INSERT INTO sapdocuments VALUES(yuud, augbl, @xbelnr, blart, bstat, budat, bukrs, @xibelnr, iblart, isgtxt, @xktokk, @xlifnr, sgtxt, sstat, @xwaers, xblnr, zlsch, now());
            SET @result := 0;

            IF @estatus = 101 THEN
                SET @result := fn_KoneshAndSAPEval(yuud, sstat, bstat, augbl);
            ELSEIF @estatus = 112 THEN
                SET @result := fn_SAPEval(sstat, bstat, augbl);
            END IF;

            UPDATE cancellations SET response =
            CASE
                WHEN @result = 1 THEN 'Aceptacion'
                WHEN @result = 2 THEN 'Rechazo'
                ELSE 'Manual'
            END,
            curstage = 'SAP', status = 14, updated = now()
            WHERE document = @docid;

        END IF;

    END $$
    DELIMITER ;

    ----------

    DELIMITER $$
    CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE saparchived_select
    (
        IN document INTEGER UNSIGNED,
        IN uuid     VARCHAR(36)
    )
    BEGIN

        UPDATE saparchived SET chosed = '-' WHERE yuud = uuid;
        UPDATE saparchived SET chosed = 'X' WHERE docid = document;

        INSERT INTO
            sapdocuments(yuud, augbl, belnr, blart, bstat, budat, bukrs, ibelnr, iblart, isgtxt, ktokk, lifnr, sgtxt, sstat, waers, xblnr, zlsch, dated)
        SELECT
            yuud, augbl, belnr, blart, bstat, budat, bukrs, ibelnr, iblart, isgtxt, ktokk, lifnr, sgtxt, sstat, waers, xblnr, zlsch, now()
        FROM
            saparchived
        WHERE
            docid = document;

        SELECT document, status INTO @docidcan, @estatus FROM cancellations WHERE cfdiuuid = uuid AND response = 'Pendiente';
        SELECT sstat, bstat, augbl INTO @_sstat, @_bstat, @_augbl FROM sapdocuments WHERE yuud = uuid;

        IF @docidcan IS NOT NULL THEN

            IF @estatus = 1 OR @estatus = 101 THEN
                SET @result := fn_KoneshAndSAPEval(uuid, @_sstat, @_bstat, @_augbl);
            ELSEIF @estatus = 12 OR @estatus = 112 THEN
                SET @result := fn_SAPEval(@_sstat, @_bstat, @_augbl);
            END IF;

            UPDATE cancellations SET response =
            CASE
                WHEN @result = 1 THEN 'Aceptacion'
                WHEN @result = 2 THEN 'Rechazo'
                ELSE 'Manual'
            END,
            curstage = 'USR', status = 15, updated = now()
            WHERE document = @docidcan;

        END IF;

    END $$
    DELIMITER ;

    ----------

    Replicación:

    DROP PROCEDURE IF EXISTS cancellations_viewsap;
    DROP PROCEDURE IF EXISTS sapdocument_insert;
    DROP PROCEDURE IF EXISTS cancellations_viewsaps4;
    DROP PROCEDURE IF EXISTS saps4document_insert;
    DROP PROCEDURE IF EXISTS saparchived_select;

    source cancellations_updates_sp4.sql

DELIMITER $$
CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE unzip_downloads()
BEGIN

    SELECT verificationId, package FROM downloads WHERE unzipped = 'N';
--  SELECT cfdiuuid, cfdi FROM uuidsentreq WHERE processing_status = 'DOWNLOADED';

END $$
DELIMITER ;

    ----------

DELIMITER $$
CREATE DEFINER = 'portaluser'@'localhost' PROCEDURE metadata_insert
(
    IN download     INTEGER UNSIGNED,
    IN estatus      TINYINT UNSIGNED,
    IN uuid         VARCHAR(36),
    IN emitter      VARCHAR(99),
    IN receiver     VARCHAR(99),
    IN rfcEmitter   VARCHAR(13),
    IN rfcReceiver  VARCHAR(13),
    IN satCertDate  DATETIME,
    IN issueDate    DATETIME,
    IN amount       DECIMAL(19,2),
    IN seal         VARCHAR(8),
    IN serie        VARCHAR(25),
    IN folio        VARCHAR(40),
    IN currency     VARCHAR(5),
    IN cfditype     VARCHAR(1),
    IN cancelled    DATETIME
)
BEGIN

    SET @flag := (SELECT IF(uuid = 'X', 'X', 'Y'));

    IF @flag = 'Y' THEN
        INSERT INTO
            metadata
        VALUES
            (uuid, emitter, receiver, rfcEmitter, rfcReceiver, satCertDate, issueDate, amount, seal, serie, folio, currency, cfditype, estatus, cancelled, now());
    END IF;

    UPDATE downloads SET unzipped = @flag WHERE verificationId = download;

    IF estatus = 1 THEN
        UPDATE cancellations SET status = 12 WHERE cfdiuuid = uuid;
    END IF;

END $$
DELIMITER ;

5.- Mejoras

    Proceso de Comunicación con Konesh
    Implementar Nuevos Procedimientos Almacenados

    source konesh.sql

    cancellation_save_complete
    konesh_claim_pending_uuid
    konesh_request_complete
    konesh_claim_uuid

    application.properties

    https://heinekenqa.cfdinova.com.mx/axis2/services/KWSInformacionComplementariaSAPECC
    http://beans.kwservice.heineken.mx.konesh.com/xsd,http://pool2.db.mx.konesh.com/xsd

X.- Deploy

    Establecer variable de entorno de java.
    Detener Servicio de Servidor de Aplicaciones Tomcat
    Iniciar Servicio de Servidor de Aplicaciones Tomcat
    Limpiar logs
