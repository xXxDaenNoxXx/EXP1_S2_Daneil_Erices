/*
***********************************************
INICIO DEL BLOQUE PL/SQL
***********************************************
*/
--SE INICIA LA MENSAJERIA PL/SQL
SET SERVEROUTPUT ON;
--MUESTRA EL USUARIO
SHOW USER;
--SE TRUNCA LA TABLA
TRUNCATE TABLE USUARIO_CLAVE;

--SE DECLA VARIABLE BIND PARA EL USUARIO
--VAR b_anios_contrato VARCHAR2(8);
--EXEC :b_anios_contrato := TO_CHAR(SYSDATE,'DDMMYYYY');
--VAR b_fecha_nacimiento VARCHAR2(8);
--EXEC :b_fecha_nacimiento :=TO_CHAR(SYSDATE, 'DDMMYYYY');


DECLARE
    --SE DECLARAN VARIABLES PARA GENERAR EL USUARIO 
    v_id_emp EMPLEADO.ID_EMP%TYPE;
    v_numrun_emp EMPLEADO.NUMRUN_EMP%TYPE;
    v_dvrun_emp EMPLEADO.DVRUN_EMP%TYPE;
    v_nombre_empleado VARCHAR2(60);
    
    --VARIABLES PARA LA CONSTRUCCION DEL NOMBRE DEL USUARIO
    v_primera_letra_estado VARCHAR2(1);
    v_tres_prim_letras VARCHAR2(3);
    v_largo_nombre NUMBER;
    v_ultimo_digito_sueldo VARCHAR2(1);
    v_digito_verificador VARCHAR2(1);
    v_anios_trabajado NUMBER;
    v_menos_10 CHAR(1) :='';
    
    --VARIABLES PARA LA CONSTRUCCION DE LA CLAVE
    v_tercer_digito_rut NUMBER;
    v_fecha_nac NUMBER;
    v_tres_ultimos_digitos_sueldo NUMBER;
    v_dos_letras_apellido VARCHAR2(2);
    v_mes_db NUMBER;
    v_anio_db NUMBER;

    --VARIABLES PARA LA DB PARA DEL USUARIO Y CLAVE
    v_nombre_usuario USUARIO_CLAVE.NOMBRE_USUARIO%TYPE;
    v_clave_usuario USUARIO_CLAVE.CLAVE_USUARIO%TYPE;
    v_sueldo_base EMPLEADO.SUELDO_BASE%TYPE;
    v_fecha_contrato EMPLEADO.FECHA_CONTRATO%TYPE;
    v_pnombre_emp EMPLEADO.PNOMBRE_EMP%TYPE;
    v_estado_civil ESTADO_CIVIL.NOMBRE_ESTADO_CIVIL%TYPE;
    v_appaterno_emp EMPLEADO.APPATERNO_EMP%TYPE;
    v_fecha_nacimiento EMPLEADO.FECHA_NAC%TYPE;
    
    
    --CONTADOR PARA FOR
    v_contador_iteraciones NUMBER :=0;
    v_total_empleados NUMBER :=0;

    --SE CREA EL CURSOR Y SE DECLAR LA FUNCION SELECT
    CURSOR c_empleados IS
        SELECT
            e.id_emp,
            e.numrun_emp,
            e.dvrun_emp,
            e.fecha_nac,
            e.pnombre_emp || ' ' || e.snombre_emp || ' ' || e.appaterno_emp || ' ' ||
            e.apmaterno_emp AS nombre_completo,
            e.sueldo_base,
            e.fecha_contrato,
            e.pnombre_emp,
            e.appaterno_emp,
            ec.nombre_estado_civil
        FROM EMPLEADO e
        INNER JOIN ESTADO_CIVIL ec ON e.id_estado_civil = ec.id_estado_civil
        WHERE e.id_emp BETWEEN 100 AND 320
        ORDER BY e.id_emp;


BEGIN
    --SE OBTIENE EL TOTAL DE EMPLEADOS
    SELECT
        COUNT(*)INTO v_total_empleados
    FROM EMPLEADO
    WHERE id_emp BETWEEN 100 AND 320;
    
    DBMS_OUTPUT.PUT_LINE('Total de empleados: ' ||v_total_empleados);
    DBMS_OUTPUT.PUT_LINE('***************************************');
    
    --SE INICIA EL CICLO FOR PARA ARMAR EL USUARIO
    FOR r_emp IN c_empleados LOOP
        v_contador_iteraciones := v_contador_iteraciones +1;
        --SE ASIGNARAN LAS VARIABLES DEL CURSOR PARA EL USUARIO Y ALGUNOS PARA LA CLAVE
        v_id_emp := r_emp.id_emp;
        v_numrun_emp := r_emp.numrun_emp;
        v_dvrun_emp := r_emp.dvrun_emp;
        v_nombre_empleado := r_emp.nombre_completo;
        v_sueldo_base := r_emp.sueldo_base;
        v_fecha_contrato := r_emp.fecha_contrato;
        v_pnombre_emp := r_emp.pnombre_emp;
        v_estado_civil := r_emp.nombre_estado_civil;
        v_fecha_nacimiento := r_emp.fecha_nac;
         
        --SE ASIGNAN LAS VARIABLES DEL CURSOR PARA LA CLAVE
        --VARIABLES PARA LA CREACION DE LA CLAVE
        v_fecha_nacimiento := r_emp.fecha_nac;
        v_appaterno_emp := r_emp.appaterno_emp;
        
        
        --CALCULOS PARA HACER EL USUARIO
        --SE OBTIENE LA PRIMERA LETRA DEL ESTADO CIVIL
        v_primera_letra_estado := LOWER(SUBSTR(v_estado_civil, 1,1));
        --LAS 3 PRIMERAS LETRAS DEL NOBMRE
        v_tres_prim_letras := UPPER(SUBSTR(v_pnombre_emp,1,3));
        --LARGO DEL NOMBRE
        v_largo_nombre := LENGTH(v_pnombre_emp);
        --EL ULTIMO DIGITO DEL SUELDO BASE
        v_ultimo_digito_sueldo := SUBSTR(TO_CHAR(v_sueldo_base),-1);
        --EL DIGITO VERIFICADO DEL RUT
        v_digito_verificador := v_dvrun_emp;
        --ANIOS DE SERVICIO
        v_menos_10 := '';
        IF EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM v_fecha_contrato) >= 10 THEN
           v_anios_trabajado := EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM v_fecha_contrato);
        ELSE
            v_menos_10 :='X';
            v_anios_trabajado := EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM v_fecha_contrato);
        --SE CALCULA LOS AÑOS DE SERVICIO Y LUEGO SE LE ASIGNA UN VALOR DEPENDIENDO DEL RESULTADO    
        END IF;
        --SE CREA EL NOMBRE DEL USUARIO
        v_nombre_usuario := v_primera_letra_estado ||
                            v_tres_prim_letras ||
                            TO_CHAR(v_largo_nombre) ||
                            '*' ||
                             v_ultimo_digito_sueldo ||
                            v_digito_verificador ||
                            TO_CHAR(v_anios_trabajado) ||
                            v_menos_10; --SI TIENE MENOS DE 10 AÑOS, TRAERA X COMO RESULTADO;--SI TIENE MAS DE 10, V_MENOS_10 NO TOMA VALOR E INGRESA LOS AÑOS DE TRABAJO
                            
                            
        --SE INICIA LOS CALCULOS PARA LA CLAVE DEL USUARIO
        --EL TERCER DIGITO DE RUN DEL EMPELADO
        v_tercer_digito_rut := SUBSTR(TO_CHAR(v_numrun_emp),3,1);
        --EL AÑO DE NACIMIENTO AUMENTADO EN 2
        v_fecha_nac := EXTRACT(YEAR FROM v_fecha_nacimiento) + 2;
        --LOS 3 ULTIMOS DIGITOS DEL SUELDO BASE DISMINUIDO EN 1
        v_tres_ultimos_digitos_sueldo := TO_NUMBER(SUBSTR(TO_CHAR(v_sueldo_base),-3)) -1;
        --DOS LETRAS DEL APELLIDO
        IF v_estado_civil = 'CASADO' THEN v_dos_letras_apellido := LOWER(SUBSTR(v_appaterno_emp,1,2));
            ELSIF v_estado_civil = 'ACUERDO DE UNION CIVIL' THEN v_dos_letras_apellido := LOWER(SUBSTR(v_appaterno_emp,1,2));
            ELSIF v_estado_civil = 'SOLTERO' OR v_estado_civil = 'DIVORCIADO' THEN v_dos_letras_apellido := LOWER(SUBSTR(v_appaterno_emp,1,1) || SUBSTR(v_appaterno_emp, -1, 1));
            ELSIF v_estado_civil = 'VIUDO' THEN v_dos_letras_apellido := LOWER(SUBSTR(v_appaterno_emp,LENGTH(v_appaterno_emp)-2,2));
            ELSIF v_estado_civil = 'SEPARADO' THEN v_dos_letras_apellido := LOWER(SUBSTR(v_appaterno_emp,-2,2));
        END IF;
        --MES DE LA BASE DE DATOS
        v_mes_db := EXTRACT(MONTH FROM SYSDATE);
        --AÑO DE LA BASE DE DATOS
        v_anio_db := EXTRACT(YEAR FROM SYSDATE);
        
        --SE CREA LA CLAVE DEL USUARIO
        v_clave_usuario :=  v_tercer_digito_rut ||
                           TO_CHAR( v_fecha_nac) ||
                            TO_CHAR(v_tres_ultimos_digitos_sueldo) ||
                            v_dos_letras_apellido ||
                            TO_CHAR(v_id_emp) ||
                            TO_CHAR(v_mes_db) ||
                            TO_CHAR(v_anio_db);
                            
          --SE INSERTA DENTRO DE LA TABLA USUARIO_CLAVE                  
          INSERT INTO usuario_clave (
            id_emp,
            numrun_emp,
            dvrun_emp,
            nombre_empleado,
            nombre_usuario,
            clave_usuario
        ) VALUES (
            v_id_emp,
            v_numrun_emp,
            v_dvrun_emp,
            v_nombre_empleado,
            v_nombre_usuario,
            v_clave_usuario
        );
        
        -- MUESTRA LA CREACION DEL USUARIO Y LA CLAVE
        DBMS_OUTPUT.PUT_LINE('Procesado empleado ID: ' || v_id_emp || 
                           ' - Usuario: ' || v_nombre_usuario || ' Clave: ' || v_clave_usuario);  
        DBMS_OUTPUT.PUT_LINE('************************');
        
    END LOOP;
    
    IF v_contador_iteraciones = v_total_empleados THEN
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Transaccion confirmada - Todos los empleados procesados');
    ELSE
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: No se procesaron todos los empleados. Transaccion revertida.');
        DBMS_OUTPUT.PUT_LINE('Empleados procesados: ' || v_contador_iteraciones || 
                           ' de ' || v_total_empleados);
    END IF;

END;
/

SELECT * FROM usuario_clave ORDER BY id_emp;


select * from empleado
where pnombre_emp = 'MARTA';
