FUNCTION_BLOCK FB_Aerogenerador
  VAR
    Alarma_Activa : INT := 0;
  END_VAR
  VAR_INPUT
    Viento_ms : REAL := 10.0;
    Orden_Marcha : BOOL := TRUE;
    Seta_Emergencia : BOOL := FALSE;
    Codigo_Averia : INT := 0;
    Reset_Fallo : BOOL := FALSE;
  END_VAR
  VAR_OUTPUT
    Estado : INT := 0;
    Potencia_Kw : REAL := 0.0;
    RPM_Rotor : REAL := 0.0;
    Angulo_Pitch : REAL := 88.0;
    Angulo_Giro : REAL := 0.0;
    Temp_Multiplicadora : REAL := 45.0;
    Presion_Hidraulica : REAL := 160.0;
    Girando : BOOL := FALSE;
    En_Alarma : BOOL := FALSE;
  END_VAR

(* Rearme de alarma cuando se pulsa Reset y ya no hay avería activa *)
IF Reset_Fallo AND (Codigo_Averia = 0) THEN
    Alarma_Activa := 0;
END_IF;

(* Detección de cualquiera de las 5 averías (101 a 105) *)
IF (Codigo_Averia >= 101) AND (Codigo_Averia <= 105) THEN
    Alarma_Activa := Codigo_Averia;
END_IF;

(* Si hay alarma activa, ejecutar parada de emergencia en rojo (Estado = 2) *)
IF Alarma_Activa <> 0 THEN
    Estado := 2;
    Angulo_Pitch := 85.0;
    RPM_Rotor := RPM_Rotor * 0.85;
    Potencia_kW := 0.0;
    RETURN;
END_IF;

(* 2. SIMULACIÓN DE SENSORES Y AVERÍAS INYECTADAS *)
IF Codigo_Averia = 101 THEN
    Temp_Multiplicadora := 96.5; (* Sobretemperatura crítica *)
ELSIF Estado = 1 THEN
    IF Temp_Multiplicadora < 68.0 THEN
        Temp_Multiplicadora := Temp_Multiplicadora + 0.05;
    END_IF;
ELSE
    IF Temp_Multiplicadora > 35.0 THEN
        Temp_Multiplicadora := Temp_Multiplicadora - 0.05;
    END_IF;
END_IF;

IF Codigo_Averia = 102 THEN
    Presion_Hidraulica := 85.0; (* Caída presión hidráulica *)
ELSE
    Presion_Hidraulica := 160.0;
END_IF;

(* 3. CADENA DE SEGURIDADES *)
IF Seta_Emergencia OR (Temp_Multiplicadora > 90.0) OR (Presion_Hidraulica < 110.0) OR (Viento_ms > 25.0) THEN
    Estado := 2; (* Estado de Alarma *)
ELSE
    Estado := 0; (* Libera el bloqueo de Estado 2 cuando ya no hay fallo *)
END_IF;

(* 4. CONTROL DE ESTADOS DE LA TURBINA *)
IF Estado = 2 THEN
    (* Parada de emergencia: palas a bandera y frenado *)
    IF Angulo_Pitch < 88.0 THEN Angulo_Pitch := Angulo_Pitch + 1.5; END_IF;
    IF RPM_Rotor > 0.0 THEN RPM_Rotor := RPM_Rotor - 0.3; END_IF;
    IF RPM_Rotor < 0.0 THEN RPM_Rotor := 0.0; END_IF;
    Potencia_kW := 0.0;

ELSIF Orden_Marcha AND (Viento_ms >= 3.5) THEN
    (* En producción *)
    Estado := 1;
    IF Angulo_Pitch > 5.0 THEN Angulo_Pitch := Angulo_Pitch - 0.5; END_IF;
    RPM_Rotor := RPM_Rotor + ((Viento_ms * 1.6) - RPM_Rotor) * 0.15;
    Potencia_kW := RPM_Rotor * 95.0;
    IF Potencia_kW > 2000.0 THEN Potencia_kW := 2000.0; END_IF;

ELSE
    (* En espera / detenido sin alarma *)
    Estado := 0;
    IF Angulo_Pitch < 88.0 THEN Angulo_Pitch := Angulo_Pitch + 0.5; END_IF;
    IF RPM_Rotor > 0.0 THEN RPM_Rotor := RPM_Rotor - 0.1; END_IF;
    IF RPM_Rotor < 0.0 THEN RPM_Rotor := 0.0; END_IF;
    Potencia_kW := 0.0;
END_IF;

(* 5. ROTACIÓN CONTINUA DEL ROTOR (0 a 360 grados) *)
Angulo_Giro := Angulo_Giro + (RPM_Rotor * 0.2);
IF Angulo_Giro >= 360.0 THEN
    Angulo_Giro := Angulo_Giro - 360.0;
END_IF;
Girando := (RPM_Rotor > 0.5);
En_Alarma := (Estado = 2);

END_FUNCTION_BLOCK