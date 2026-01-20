------------------------------------------------------------
-- PRY2206 - Programación de Bases de Datos
-- Bloque PL/SQL Anónimo
-- Autor: Angelo Silva
-- Descripción:
-- Genera usuarios y claves para empleados TRUCK RENTAL
------------------------------------------------------------

------------------------------------------------------------
-- 1. LIMPIEZA DE TABLA DESTINO
-- Se trunca la tabla para permitir múltiples ejecuciones
------------------------------------------------------------
TRUNCATE TABLE USUARIO_CLAVE;

------------------------------------------------------------
-- 2. VARIABLE BIND PARA FECHA DE PROCESO
-- Esta variable se usa dentro del bloque PL/SQL
------------------------------------------------------------
VARIABLE v_fecha_proceso DATE;
EXEC :v_fecha_proceso := SYSDATE;

------------------------------------------------------------
-- 3. BLOQUE PL/SQL ANÓNIMO
------------------------------------------------------------
DECLARE
    -- Variables escalares con %TYPE
    v_id_emp        EMPLEADO.ID_EMP%TYPE;
    v_run           EMPLEADO.RUN_EMP%TYPE;
    v_nombre        EMPLEADO.NOMBRE%TYPE;
    v_apellido      EMPLEADO.APELLIDO_PATERNO%TYPE;
    v_estado_civil  EMPLEADO.ESTADO_CIVIL%TYPE;
    v_sueldo        EMPLEADO.SUELDO_BASE%TYPE;
    v_fecha_nac     EMPLEADO.FECHA_NAC%TYPE;
    v_fecha_ing     EMPLEADO.FECHA_INGRESO%TYPE;

    -- Variables de proceso
    v_usuario       VARCHAR2(100);
    v_clave         VARCHAR2(100);
    v_anios         NUMBER;
    v_total_emp     NUMBER := 0;
    v_contador      NUMBER := 0;

BEGIN
    --------------------------------------------------------
    -- OBTIENE TOTAL DE EMPLEADOS A PROCESAR
    --------------------------------------------------------
    SELECT COUNT(*) INTO v_total_emp
    FROM EMPLEADO
    WHERE ID_EMP BETWEEN 100 AND 320;

    --------------------------------------------------------
    -- ITERACIÓN DE TODOS LOS EMPLEADOS
    --------------------------------------------------------
    FOR emp IN (
        SELECT *
        FROM EMPLEADO
        WHERE ID_EMP BETWEEN 100 AND 320
        ORDER BY ID_EMP
    ) LOOP

        v_contador := v_contador + 1;

        ----------------------------------------------------
        -- ASIGNACIÓN DE DATOS DEL EMPLEADO
        ----------------------------------------------------
        v_id_emp       := emp.id_emp;
        v_run          := emp.run_emp;
        v_nombre       := emp.nombre;
        v_apellido     := emp.apellido_paterno;
        v_estado_civil := emp.estado_civil;
        v_sueldo       := emp.sueldo_base;
        v_fecha_nac    := emp.fecha_nac;
        v_fecha_ing    := emp.fecha_ingreso;

        ----------------------------------------------------
        -- CÁLCULO DE AÑOS TRABAJADOS
        ----------------------------------------------------
        v_anios := TRUNC(MONTHS_BETWEEN(:v_fecha_proceso, v_fecha_ing) / 12);

        ----------------------------------------------------
        -- CONSTRUCCIÓN NOMBRE DE USUARIO
        ----------------------------------------------------
        v_usuario :=
              LOWER(SUBSTR(v_estado_civil,1,1))
           || LOWER(SUBSTR(v_nombre,1,3))
           || LENGTH(v_nombre)
           || '*'
           || SUBSTR(v_sueldo, -1)
           || SUBSTR(v_run, -1)
           || v_anios;

        IF v_anios < 10 THEN
           v_usuario := v_usuario || 'X';
        END IF;

        ----------------------------------------------------
        -- CONSTRUCCIÓN CLAVE
        ----------------------------------------------------
        v_clave :=
              SUBSTR(v_run,3,1)
           || (EXTRACT(YEAR FROM v_fecha_nac) + 2)
           || (SUBSTR(v_sueldo,-3) - 1);

        IF v_estado_civil IN ('CASADO','ACUERDO') THEN
            v_clave := v_clave || LOWER(SUBSTR(v_apellido,1,2));
        ELSIF v_estado_civil IN ('SOLTERO','DIVORCIADO') THEN
            v_clave := v_clave || LOWER(SUBSTR(v_apellido,1,1))
                               || LOWER(SUBSTR(v_apellido,-1,1));
        ELSIF v_estado_civil = 'VIUDO' THEN
            v_clave := v_clave || LOWER(SUBSTR(v_apellido,-3,2));
        ELSE
            v_clave := v_clave || LOWER(SUBSTR(v_apellido,-2,2));
        END IF;

        v_clave := v_clave
           || v_id_emp
           || TO_CHAR(:v_fecha_proceso,'MMYYYY');

        ----------------------------------------------------
        -- INSERCIÓN EN TABLA DESTINO
        ----------------------------------------------------
        INSERT INTO USUARIO_CLAVE
        VALUES (
            v_id_emp,
            v_run,
            v_nombre || ' ' || v_apellido,
            v_usuario,
            v_clave
        );

    END LOOP;

    --------------------------------------------------------
    -- CONFIRMACIÓN DE TRANSACCIÓN
    --------------------------------------------------------
    IF v_contador = v_total_emp THEN
        COMMIT;
    ELSE
        ROLLBACK;
    END IF;

END;
/