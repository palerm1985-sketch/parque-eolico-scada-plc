PROGRAM main
  VAR
    WTG_01 : FB_AEROGENERADOR;
    WTG_02 : FB_AEROGENERADOR;
    WTG_03 : FB_AEROGENERADOR;
    WTG_04 : FB_AEROGENERADOR;
    WTG_05 : FB_AEROGENERADOR;
    Potencia_Total_kw : REAL := 0.0;
    Tiempo_Viento : REAL := 0.0;
    Modo_Viento_Auto : BOOL := TRUE;
    MB_Viento_x10 : INT AT %MW1;
    MB_Potencia_Total : INT AT %MW2;
    MB_Marcha_Parque : BOOL AT %MX0.0 := TRUE;
    MB_Averia_1 : INT AT %MW45 := 0;
    MB_Reset_1 : BOOL AT %MX0.2 := FALSE;
    MB_Est_1 : INT AT %MW10;
    MB_Est_2 : INT AT %MW11;
    MB_Est_3 : INT AT %MW12;
    MB_Est_4 : INT AT %MW13;
    MB_Est_5 : INT AT %MW14;
    MB_Pot_1 : INT AT %MW20;
    MB_Pot_2 : INT AT %MW21;
    MB_Pot_3 : INT AT %MW22;
    MB_Pot_4 : INT AT %MW23;
    MB_Pot_5 : INT AT %MW24;
    Viento_Parque : REAL := 10.5;
    MB_RPM_1 : INT AT %MW30;
    MB_RPM_2 : INT AT %MW31;
    MB_RPM_3 : INT AT %MW32;
    MB_RPM_4 : INT AT %MW33;
    MB_RPM_5 : INT AT %MW34;
    MB_TEMP_1 : INT AT %MW35;
    MB_TEMP_2 : INT AT %MW36;
    MB_TEMP_3 : INT AT %MW37;
    MB_TEMP_4 : INT AT %MW38;
    MB_TEMP_5 : INT AT %MW39;
    MB_PITCH_1 : INT AT %MW40;
    MB_PITCH_2 : INT AT %MW41;
    MB_PITCH_3 : INT AT %MW42;
    MB_PITCH_4 : INT AT %MW43;
    MB_PITCH_5 : INT AT %MW44;
    MB_Averia_2 : INT AT %MW46;
    MB_Averia_3 : INT AT %MW0;
    MB_Averia_4 : INT AT %MW47;
    MB_Averia_5 : INT AT %MW48;
    MB_Reset_2 : BOOL AT %MX0.3;
    MB_Reset_3 : BOOL AT %MX0.1;
    MB_Reset_4 : BOOL AT %MX0.4;
    MB_Reset_5 : BOOL AT %MX0.5;
    Turbina_Aleatoria : INT AT %MW26;
    MB_Averia_General : INT AT %MW28;
    Ultimo_Cod_General : INT AT %MW27;
  END_VAR

IF Modo_Viento_Auto THEN
    Tiempo_Viento := Tiempo_Viento + 0.06;
    Viento_Parque := 9.5 + (3.0 * SIN(Tiempo_Viento)) + (1.2 * COS(Tiempo_Viento * 2.3));
END_IF;

WTG_01(Viento_ms := Viento_Parque, Orden_Marcha := MB_Marcha_Parque, Codigo_Averia := MB_Averia_1, Reset_Fallo := MB_Reset_1);
WTG_02(Viento_ms := Viento_Parque - 0.3, Orden_Marcha := MB_Marcha_Parque, Codigo_Averia := MB_Averia_2, Reset_Fallo := MB_Reset_2);
WTG_03(Viento_ms := Viento_Parque + 0.2, Orden_Marcha := MB_Marcha_Parque, Codigo_Averia := MB_Averia_3, Reset_Fallo := MB_Reset_3);
WTG_04(Viento_ms := Viento_Parque - 0.5, Orden_Marcha := MB_Marcha_Parque, Codigo_Averia := MB_Averia_4, Reset_Fallo := MB_Reset_4);
WTG_05(Viento_ms := Viento_Parque + 0.4, Orden_Marcha := MB_Marcha_Parque, Codigo_Averia := MB_Averia_5, Reset_Fallo := MB_Reset_5);

IF (MB_Averia_General > 0) AND (MB_Averia_General <> Ultimo_Cod_General) THEN
    Turbina_Aleatoria := ((REAL_TO_INT(Tiempo_Viento * 100.0) + REAL_TO_INT(WTG_01.RPM_Rotor * 10.0)) MOD 5) + 1;

    CASE Turbina_Aleatoria OF
        1: MB_Averia_1 := MB_Averia_General;
        2: MB_Averia_2 := MB_Averia_General;
        3: MB_Averia_3 := MB_Averia_General;
        4: MB_Averia_4 := MB_Averia_General;
        5: MB_Averia_5 := MB_Averia_General;
    END_CASE;
END_IF;

Ultimo_Cod_General := MB_Averia_General;
Potencia_Total_kW := WTG_01.Potencia_kW + WTG_02.Potencia_kW + WTG_03.Potencia_kW + WTG_04.Potencia_kW + WTG_05.Potencia_kW;

MB_Viento_x10 := REAL_TO_INT(Viento_Parque * 10.0);
MB_Potencia_Total := REAL_TO_INT(Potencia_Total_kW);

MB_Est_1 := WTG_01.Estado;
MB_Est_2 := WTG_02.Estado;
MB_Est_3 := WTG_03.Estado;
MB_Est_4 := WTG_04.Estado;
MB_Est_5 := WTG_05.Estado;

MB_Pot_1 := REAL_TO_INT(WTG_01.Potencia_kW);
MB_Pot_2 := REAL_TO_INT(WTG_02.Potencia_kW);
MB_Pot_3 := REAL_TO_INT(WTG_03.Potencia_kW);
MB_Pot_4 := REAL_TO_INT(WTG_04.Potencia_kW);
MB_Pot_5 := REAL_TO_INT(WTG_05.Potencia_kW);MB_RPM_1 := REAL_TO_INT(WTG_01.RPM_Rotor * 10.0);
MB_RPM_2 := REAL_TO_INT(WTG_02.RPM_Rotor * 10.0);
MB_RPM_3 := REAL_TO_INT(WTG_03.RPM_Rotor * 10.0);
MB_RPM_4 := REAL_TO_INT(WTG_04.RPM_Rotor * 10.0);
MB_RPM_5 := REAL_TO_INT(WTG_05.RPM_Rotor * 10.0);

MB_Temp_1 := REAL_TO_INT(38.0 + (WTG_01.Potencia_kW * 0.014));
MB_Temp_2 := REAL_TO_INT(37.5 + (WTG_02.Potencia_kW * 0.014));
MB_Temp_3 := REAL_TO_INT(39.0 + (WTG_03.Potencia_kW * 0.014));
MB_Temp_4 := REAL_TO_INT(37.0 + (WTG_04.Potencia_kW * 0.014));
MB_Temp_5 := REAL_TO_INT(38.5 + (WTG_05.Potencia_kW * 0.014));

MB_Pitch_1 := REAL_TO_INT(WTG_01.Angulo_Pitch);
MB_Pitch_2 := REAL_TO_INT(WTG_02.Angulo_Pitch);
MB_Pitch_3 := REAL_TO_INT(WTG_03.Angulo_Pitch);
MB_Pitch_4 := REAL_TO_INT(WTG_04.Angulo_Pitch);
MB_Pitch_5 := REAL_TO_INT(WTG_05.Angulo_Pitch);

END_PROGRAM