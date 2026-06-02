LIST P=PIC18F4321  F=INHX32
#include <p18f4321.inc> 

    CONFIG OSC = INTIO1; oscilador, mirar la frecuencia ideal 
    CONFIG PBADEN = DIG 
    CONFIG WDT = OFF 
    CONFIG LVP = OFF

    ;VARIABLES 
    EJEX		EQU 0x00 ;VALORE EJEX
    EJEY		EQU 0x02 ;VALORE EJEY
    VALORADRECALEDS	EQU 0x03 ;AUX LEDS
    VALORADRECASERVO	EQU 0x04 ;AUX SERVO
    PWMSERVO		EQU 0x05 ;PWM SERVO
    PWMMOTOR		EQU 0x06 ;PWM MOTOR
    ESPERA_MILI		EQU 0x07 ;1 MILI
    ESPERA_SERVO	EQU 0x08 ;SERVO
    ESPERA_MOTOR	EQU 0x09 ;MOTOR
    ESPERA_MAX		EQU 0x0A ; ESPERA MAX segons els dos valors de DC
    MODE		EQU 0x0B
    REBOTES_1		EQU 0x0C
    REBOTES_2		EQU 0x0D
    MARCHA_ATRAS	EQU 0x0E ;indicador si anem endavant o enrerer en ejey
    SEGUNDO_1		EQU 0x0F
    SEGUNDO_2		EQU 0x10
    MINUTO		EQU 0x11
    NEWINTERVAL		EQU 0x12 ;flaq per indicar que cal llegir dades nou int
    HIHARUTA		EQU 0x13 ;flag per indicar que hi ha ruta
    PWMSERVO_ANTIGUO	EQU 0x14 ;PWM SERVO ANTIGUO
    PWMMOTOR_ANTIGUO	EQU 0x15 ;PWM MOTOR ANTIGUO
    TIMEL		EQU 0x16 ;comptador de unitats de 20ms per als intervals
    TIMEH		EQU 0x17 ;comptador de unitats de 20ms per als intervals
    FLAG_ALARMA		EQU 0x18    
    CANVIS		EQU 0x19 ; comptador de canvis pendents de reprpduir
    CANVISTOT		EQU 0x1A ; comptador amb tots els canvis de la ruta
    SEGUNDO		EQU 0x1B
    SEGUNDOALARMA	EQU 0x1C
    KEYX		EQU 0x1D ; valor offset per accedir a taules flash
    KEYY		EQU 0x1E ; valor offset per accedir a taules flash
    AUXKEYX		EQU 0x1F ; 
    AUXKEYY		EQU 0x20 ; 
 
TAULA7S			EQU 0x030 ;TAULA7S	OCUPA 16 BYTES
TAULA10S		EQU 0x040 ;TAULA10S	OCUPA 16 BYTES
TAULASERVO		EQU 0x050 ;TAULASERVO	OCUPA 16 BYTES
TAULAMOTOR		EQU 0x060 ;TAULAMOTOR	OCUPA 16 BYTES
ORG 0X000
GOTO MAIN
ORG 0X008
GOTO HIGH_RSI
ORG 0X018
RETFIE FAST
		
ORG TAULA7S
; Segments del H, 
DB 0x37, 0x37
; Segments del M
DB 0x75, 0x75
; Segments del L
DB 0x0D, 0x0D
; Segments del C
DB 0x7D, 0x7D
DB 0x7D, 0x7D
DB 0x0D, 0x0D
DB 0x75, 0x75
DB 0x37, 0x37
		
ORG TAULA10S ; los 8 LSB (los del centro ser?n los mismos)
;y el MSB se asignara manualmente
;Segments del 1I, segments del 2I
DB 0x01, 0x01
;Segments del 3I, segments del 4I
DB 0x02, 0x02
;Segments del C, segments del 1D
DB 0x04, 0x04
;Segments del 2D, segments del 3D
DB 0x08, 0x10
;Segments del 4D
DB 0x10, 0x20
DB 0x40, 0x40
DB 0x80, 0x80
DB 0x00, 0x00

ORG TAULASERVO
;Segments del 1I, segments del 2I
DB .4, .5
;Segments del 3I, segments del 4I
DB .6, .7
;Segments del C, segments del 1D
DB .8, .10
;Segments del 2D, segments del 3D
DB .12, .14
;Segments del 4D
DB .14, .16
DB .18, .20
DB .21, .22
DB .23, .24
		
ORG TAULAMOTOR
DB .150, .125
DB .100, .75
DB .50, .25
DB .0, .0
DB .0, .0
DB .25, .50
DB .75, .100
DB .125, .150
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;FUNCIONS DE CONFIGURACIO INICIAL;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    INIT_VAR
	MOVLW .0
	MOVWF MODE,0
	MOVWF HIHARUTA,0
	MOVWF SEGUNDO_1,0
	MOVWF SEGUNDO_2,0
	MOVWF MINUTO,0
	MOVWF PWMSERVO_ANTIGUO,0
	MOVWF PWMMOTOR_ANTIGUO,0
	RETURN
    
    INITPORTS 
	BSF TRISA,0,0 ; ANALOG 0
	BSF TRISA,1,0 ; ANALOG 1
	BCF TRISA,3,0 ; ALARMA
	;BCF TRISA,4,0 ; delay
	BCF LATA,3,0 ; INICIALIZAR ALARMA
	BCF LATA,4,0;  delay
	BSF TRISB,0,0 ; MANUAL MODE
	BSF TRISB,1,0 ; RECORD MODE
	BSF TRISB,2,0 ; SAVE
	BCF  TRISB,3,0 ; R
	BCF  LATB,3,0 ; INICIALIZAR R
	BCF  TRISB,4,0 ; B
	BCF  LATB,4,0 ; INICIALIZAR B
	BCF  TRISB,5,0 ; G
	BSF  LATB,5,0 ; INICIALIZAR G
	CLRF TRISC,0 ; 10 SEG
	CLRF TRISD,0 ; 7 SEVEN
	BCF  TRISE,0,0 ; PWM SERVO
	BCF  LATE,0,0
	BCF  TRISE,1,0 ; PWM MOTOR UP
	BCF  LATE,1,0
	BCF  TRISE,2,0 ; PWM MOTOR DOWN
	BCF  LATE,2,0
	RETURN 

    CONFIG_OSC  ;OSCILADOR A 4MHz CON PLL PARA LLEVARLO A 16.MHz 
    	MOVLW   b'01100000' 
    	MOVWF  OSCCON,0 
    	BSF    OSCTUNE, PLLEN, 0 
	RETURN 
	
    INIT_INTERRUPTS
	BCF RCON,IPEN,0
	MOVLW b'11100000'
	MOVWF INTCON,0
	MOVLW b'01110100'
	MOVWF INTCON2,0
	RETURN

    INITTIMER ;Tiimero que interrumpe cada 20mS.  
		; @ 16MHz -> Tinst = 4/16M = 250n; 20m = 250n = 80k 
		; prescaler (1:128) -> 80k/128 = 625 pasos 
		; load -> 2^16 = 65536 - 625 = 64911 -> valor a cargar 
    	MOVLW	b'10000110' 
	MOVWF	T0CON,0 
	RETURN
	
    RELOAD_TIMER  
	BCF	INTCON, TMR0IF, 0
	MOVLW	HIGH(.64911) 
	MOVWF	TMR0H, 0 
	MOVLW	LOW(.64911)    
	MOVWF	TMR0L, 0
	RETURN

    CONFIG_AD 
	;ADCON1 
	MOVLW b'00001101' ; A1 i A2 analogics
	MOVWF ADCON1,0 
	;ADCON2  (2 TAD FOSC/8 LEFTJUSTIFIED) 
	MOVLW b'00001001' 
	MOVWF ADCON2,0 
	;ADCON0 
	MOVLW b'00000001' 
	MOVWF ADCON0,0 
	RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;FUNCION PER ESPERAR ELS REBOTS son 15ms ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    REBOTES
	MOVLW .140
	MOVWF REBOTES_1,0
	ESPERA1
	MOVLW .140
	MOVWF REBOTES_2,0
	ESPERA2
	DECFSZ REBOTES_2,1,0
	GOTO ESPERA2
	DECFSZ REBOTES_1,1,0
	GOTO ESPERA1
	RETURN
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;FUNCION PER RESETEJAR EL MINUT;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    TIMER_RESET
	MOVLW .0
	MOVWF SEGUNDO_1,0
	MOVWF SEGUNDO_2,0
	MOVWF MINUTO,0
	MOVWF FLAG_ALARMA,0
	BCF LATA,3,0
	RETURN
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;FUNCIONS DEL INTERRUPCIO;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	
    HIGH_RSI
	BTFSC INTCON,TMR0IF,0
	CALL PROCESSA_TMR0
	RETFIE FAST
	
    PROCESSA_TMR0
	CALL RELOAD_TIMER
	CALL MIRAR_TIME
	INCF SEGUNDO,1,0
	INCF SEGUNDOALARMA,1,0
	
	MOVLW .3
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL TIME_LESSLESS
	
	MOVLW .2
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL TIME_PLUSPLUS
	
	CALL GENERA_PWM
	RETURN
	
    MIRAR_TIME
	MOVLW .3
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	GOTO TIMER_RESET
	CALL CANVI_JOYSTICK		
	CALL COUNT_MINUTO
	RETURN
	
    COUNT_MINUTO
	INCF SEGUNDO_1,1,0
	MOVLW .50			; es 50
	CPFSEQ SEGUNDO_1,0
	RETURN
	CLRF SEGUNDO_1,0
	INCF SEGUNDO_2,1,0
	MOVLW .60			; es 60
	CPFSEQ SEGUNDO_2,0
	RETURN
	CLRF SEGUNDO_2,0
	INCF MINUTO,1,0
	RETURN
	
    CANVI_JOYSTICK
	MOVF PWMSERVO_ANTIGUO,0,0
	CPFSEQ PWMSERVO,0
	CALL TIMER_RESET
	MOVF PWMMOTOR_ANTIGUO,0,0
	CPFSEQ PWMMOTOR,0
	CALL TIMER_RESET
	RETURN

    ALARMA
	MOVLW .0
	CPFSGT MINUTO,0
	RETURN
	CALL MANUAL
	MOVLW .25
	CPFSGT SEGUNDOALARMA,0
	RETURN
	CLRF SEGUNDOALARMA,0
	BTG LATA,3,0
	RETURN
	
    TIME_PLUSPLUS  ;incrementa el contador de unitats 20ms  del interval
	INCF TIMEL,1,0
	MOVLW .0
	ADDWFC TIMEH,1,0
	RETURN
	
    TIME_LESSLESS  ;decrementa el contador de unitats 20ms del interval
	DECF TIMEL,1,0
	MOVLW .0
	SUBWFB TIMEH,1,0
	
	CPFSEQ TIMEL,0
	RETURN
	CPFSEQ TIMEH,0
	RETURN
	
	MOVLW .1    ;si s'ha acabat interval, pugem flag per llegir nou interval
	MOVWF NEWINTERVAL,0
	RETURN
	
    GENERA_PWM
	MOVFF PWMSERVO,ESPERA_SERVO
	MOVFF PWMSERVO,PWMSERVO_ANTIGUO
	MOVFF PWMMOTOR,ESPERA_MOTOR
	MOVFF PWMMOTOR,PWMMOTOR_ANTIGUO
	MOVLW .0
	CPFSEQ ESPERA_MOTOR,0
	CALL INIT_MOTOR		; posa pwm=1 del motor
	BSF LATE,0,0		; posa pwm=1 del servo
	CALL MIRAR_PWM_MAYOR	; mira quin duty cicle es major
    ESPERA
	MOVLW .130
	MOVWF ESPERA_MILI,0
    ESPERA_1			; loop de 130 x 3 x 250ns = 0,1 ms
	DECFSZ ESPERA_MILI,1,0
	GOTO ESPERA_1
	CALL APAGA_MOTOR
	CALL APAGA_SERVO
	DECFSZ ESPERA_MAX,1,0
	GOTO ESPERA
	RETURN

    MIRAR_PWM_MAYOR
	MOVFF ESPERA_MOTOR, ESPERA_MAX
	MOVF ESPERA_SERVO,0,0
	CPFSGT ESPERA_MOTOR,0
	MOVFF ESPERA_SERVO, ESPERA_MAX
	INCF ESPERA_MAX,1,0
	RETURN

    INIT_MOTOR ; posa pwm=1 del motor segons endavant o enrere
	MOVLW .0
	CPFSEQ MARCHA_ATRAS,0
	BSF LATE,1,0
	MOVLW .1
	CPFSEQ MARCHA_ATRAS,0
	BSF LATE,2,0
	RETURN
		
    APAGA_SERVO  ;posa la pwm=0 del servo
	MOVLW .0
	CPFSGT ESPERA_SERVO
	RETURN
	DECFSZ ESPERA_SERVO,1,0
	RETURN
	BCF LATE,0,0
	RETURN
		
    APAGA_MOTOR ; posa la pwm=0 del motor
	MOVLW .0
	CPFSGT ESPERA_MOTOR
	RETURN
	DECFSZ ESPERA_MOTOR,1,0
	RETURN
	BCF LATE,1,0
	BCF LATE,2,0
	RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;;;;;;;FUNCIONS GUARDAR;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    BOT_2
	CALL REBOTES
	BTFSC PORTB,2,0
	RETURN
    B2
	BTFSS PORTB,2,0
	GOTO B2
	
	MOVLW .2
	SUBWF MODE,0
	BTFSS STATUS,Z,0
	RETURN
	CALL TIMER_RESET
	
	MOVFF EJEX,POSTINC0
	MOVFF EJEY,POSTINC0
	MOVFF TIMEL,POSTINC0
	MOVFF TIMEH,POSTINC0
	INCF CANVISTOT,1,0  ;compta el numero de canvis
	CLRF TIMEL,0
	CLRF TIMEH,0
	BTG LATA,4,0 ; delay
	MOVLW .1
	MOVWF HIHARUTA,0
	MOVLW .31		;S'HA DE DEIXAR A 31
	SUBWF CANVISTOT,0	;si hem arribat a 30 canvis, final ruta
	BTFSC STATUS,Z,0
	GOTO MANUAL
	RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;;;FUNCIONS PER CANVIAR ELS MODOS AUTOMATIC/RECORD;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    BOT_1
	CLRF SEGUNDO,0
	CALL REBOTES
	BTFSC PORTB,1,0
	RETURN
	CALL TIMER_RESET
    ESPERA_BOT_1
	BTFSS PORTB,1,0
	GOTO ESPERA_BOT_1
	CALL REBOTES
	MOVLW .50
	CPFSGT SEGUNDO	;50 x 20ms = 1000ms = 1s 
	CALL RECORD	;si no ha arribat a 1s mode=record
	MOVLW .50	
	CPFSLT SEGUNDO	
	CALL AUTOMATIC	;si ha passat de 1s, mode=pilot automatic
	RETURN

    RECORD
	MOVLW .3
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	RETURN
    
	MOVLW .2
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	GOTO MANUAL
    
	MOVLW .1
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	RETURN
	
	MOVLW .2
	MOVWF MODE,0
	BSF LATB,3,0
	BCF LATB,4,0
	BCF LATB,5,0
	
	LFSR FSR0,0x100	    ; punter a inici bank 1
	
	MOVLW .0
	MOVWF CANVIS,0
	MOVWF TIMEL,0
	MOVWF TIMEH,0
	MOVLW .1
	MOVWF CANVISTOT,0 
	BTG LATA,4,0;  delay
	
	RETURN
	
    AUTOMATIC
	MOVLW .0
	SUBWF MODE,0
	BTFSS STATUS,Z,0
	RETURN
	MOVLW .1
	SUBWF HIHARUTA,0    ; si no hi ha ruta tornem a mode 0, d'on veníem
	BTFSS STATUS,Z,0
	RETURN
	MOVLW .0	    ; abans de reproduir ruta, reset hi ha ruta
	MOVWF HIHARUTA,0    ; nomes es pot reproduir una vegada la ruta
	
	MOVLW .3
	MOVWF MODE,0
	BSF LATB,3,0
	BSF LATB,4,0
	BSF LATB,5,0
	
	MOVLW .1	    ; flag per tal que es llegeixen les dads del int 1
	MOVWF NEWINTERVAL,0
	
	LFSR FSR0,0x100	       ; punter a inici del bank 1
	MOVFF CANVISTOT,CANVIS	; a canvis anirem descomptant els intervals
	BTG LATA,4,0;  delay
	
	RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;;;FUNCIONS PER CANVIAR ELS MODOS MANUAL/CRUISE;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    BOT_0
	CALL REBOTES
	BTFSS PORTB,0,0
	CALL MANUAL_MODO
	RETURN
	
    MANUAL_MODO
	CALL TIMER_RESET
    B0
	BTFSS PORTB,0,0
	GOTO B0
	CALL REBOTES
	
	MOVLW .0
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	GOTO CRUISE
	
	MOVLW .1
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	GOTO MANUAL
	RETURN
    MANUAL
	MOVLW .0
	MOVWF MODE,0
	BCF LATB,3,0
	BCF LATB,4,0
	BSF LATB,5,0
	RETURN
	
    CRUISE
	MOVLW .1
	MOVWF MODE,0
	BCF LATB,3,0
	BSF LATB,4,0
	BCF LATB,5,0
	RETURN
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;FUNCIONS PER A OBTENIR ELS DC DE LES PWM I GESTIO DELS LEDS;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
PUNTERO_10SEG
    MOVLW .224
    BCF LATD,7,0
    CPFSLT EJEX,0 ; SKIP IF (EJEX < 224) es el valor limit per al led esquerra
    BSF LATD,7,0
    MOVFF KEYX,AUXKEYX ; ens guardem offset per usar després
    MOVLW TAULA10S
    ADDWF KEYX,1,0	;apuntem al valor de la flash per a 10S
    MOVFF KEYX,TBLPTRL ;movem el valor que hem calculat
    TBLRD *
    MOVFF TABLAT,LATC
    MOVLW TAULASERVO
    ADDWF AUXKEYX,1,0	;apuntem al valor de la flash per al duty cicle servo
    MOVFF AUXKEYX,TBLPTRL ;movem el valor que hem calculat
    TBLRD *
    MOVFF TABLAT,PWMSERVO ;actualitzem dc per a genenera pwm a tmr0
RETURN
		
JOYSTICK_EJEX
    
    MOVFF EJEX, KEYX
    ; Rotem el registre keyx 4 bits cap a la dreta
    ; els 8 bits ens quedaran de la seguent manera:
    ; 0000 (perque els netegem) || XXXX (contindran els 4 MSB)
    BCF STATUS,C,0
    RRCF KEYX,1,0
    BCF STATUS,C,0
    RRCF KEYX,1,0
    BCF STATUS,C,0
    RRCF KEYX,1,0
    BCF STATUS,C,0
    RRCF KEYX,1,0
    CALL PUNTERO_10SEG
RETURN
 
PUNTERO_7SEG
    
    MOVLW .0
    SUBWF MINUTO,0
    BTFSS STATUS,Z,0 ; salta si minuto=0 anem a NOREPOS
    GOTO REPOS
    GOTO NOREPOS
 
NOREPOS  ; ha d'activar alarm perquè encara no estem en repos
    MOVLW .96
    BCF LATA,3,0
    CPFSGT EJEY,0 ; SKIP IF (EJEY > 96) ANEM ENDAVANT i alarm=0
    BSF LATA,3,0  ; activem alarm=1
    
REPOS	  ; alarm no toquem pero cal posar marcha_atras segons toqui
    MOVLW .1
    MOVWF MARCHA_ATRAS,0  ; posem que anem enrere i ja canviem
    MOVLW .96
    CPFSGT EJEY,0 ; SKIP IF (EJEY > 96) anem endavant
    CLRF MARCHA_ATRAS ; posem a 0 si anem endavant 
     
    MOVFF KEYY,AUXKEYY	; salvem offset per al usar després
    MOVLW TAULA7S
    ADDWF KEYY,1,0	; apuntem al valor de la flash per al 7s
    MOVFF KEYY,TBLPTRL ;movem el valor que hem calculat
    TBLRD *
    MOVFF TABLAT,LATD
    MOVLW TAULAMOTOR
    ADDWF AUXKEYY,1,0	; apuntem al valor de la flash per al duty cicle motor
    MOVFF AUXKEYY,TBLPTRL ;movem el valor que hem calculat
    TBLRD *
    MOVFF TABLAT,PWMMOTOR   ; actualitxem dc per generar pwm al tmr0
RETURN

JOYSTICK_EJEY
    MOVFF EJEY, KEYY
    ; Rotem el registre keyY cap a la dreta
    ; els 8 bits ens quedaran de la seguent manera:
    ; 0000 (perque els netegem) || XXXX (contindran els 4 MSB)
    BCF STATUS,C,0
    RRCF KEYY,1,0
    BCF STATUS,C,0
    RRCF KEYY,1,0
    BCF STATUS,C,0
    RRCF KEYY,1,0
    BCF STATUS,C,0
    RRCF KEYY,1,0
    CALL PUNTERO_7SEG
RETURN
 
 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;;;PROGRAMA PRINCIPAL;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    MAIN 
	CALL CONFIG_OSC
	CALL INIT_VAR
	CALL INITPORTS
	CALL INIT_INTERRUPTS
	CALL INITTIMER
	CALL RELOAD_TIMER 
	CALL CONFIG_AD
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;;;;LOOP;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    LOOP
	CALL POLLING
	CALL JOYSTICK_MODES
	
	GOTO LOOP
	
    POLLING	; mirem quin polsador activat 
	BTFSS PORTB,0,0
	CALL BOT_0
	
	BTFSS PORTB,1,0
	CALL BOT_1
	
	BTFSS PORTB,2,0
	CALL BOT_2
	
	CALL ALARMA ; si ha passat 1 min fem led alternant amb btg
	
	RETURN

    JOYSTICK_MODES
	MOVLW .0
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL MODUS0
	
	MOVLW .1
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL MODUS1
	
	MOVLW .2
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL MODUS0
	
	MOVLW .3
	SUBWF MODE,0
	BTFSC STATUS,Z,0
	CALL MODUS3
	
	RETURN
	
    MODUS0
	CALL CANAL_1
	CALL CANAL_0
	RETURN
	
    MODUS1
	CALL CANAL_1
	RETURN
	
    MODUS3
	
	MOVLW .1
	SUBWF NEWINTERVAL,0
	BTFSC STATUS,Z,0
	CALL NOU_INIT
	RETURN
	
    NOU_INIT	    ; per cada interval nou obté dades i calcula DCs
	MOVFF POSTINC0, EJEX
	MOVFF POSTINC0, EJEY
	MOVFF POSTINC0, TIMEL
	MOVFF POSTINC0, TIMEH
	CLRF  NEWINTERVAL,0
	BTG LATA,4,0 ; delay
	CALL  JOYSTICK_EJEX
	CALL  JOYSTICK_EJEY
	DECFSZ  CANVIS,1,0
	RETURN
	CALL MANUAL		; quan s'acaba ruta tornem a mode 0
	RETURN
	
    CANAL_1
	BSF ADCON0,CHS0,0 ; CANAL 1
	BSF ADCON0,1,0 
    TEST_AD0_1_0 
	BTFSC ADCON0,1,0 
	BRA TEST_AD0_1_0 
	MOVFF ADRESH, EJEX
	CALL JOYSTICK_EJEX 
	RETURN
	
    CANAL_0
	BCF ADCON0,CHS0,0 ; CANAL 0
	BSF ADCON0,1,0 
    TEST_AD0_1_1 
	BTFSC ADCON0,1,0 
	BRA TEST_AD0_1_1 
	MOVFF ADRESH, EJEY
	CALL JOYSTICK_EJEY
	RETURN
	 
END 