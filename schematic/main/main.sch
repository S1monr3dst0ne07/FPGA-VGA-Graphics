EESchema Schematic File Version 4
EELAYER 30 0
EELAYER END
$Descr A4 11693 8268
encoding utf-8
Sheet 1 1
Title ""
Date ""
Rev ""
Comp ""
Comment1 ""
Comment2 ""
Comment3 ""
Comment4 ""
$EndDescr
$Comp
L MCU_Module:Arduino_UNO_R3 de10-lite_arduino_shield
U 1 1 69307FD2
P 6050 3150
F 0 "de10-lite_arduino_shield" H 6050 4331 50  0000 C CNN
F 1 "Arduino_UNO_R3" H 6050 4240 50  0000 C CNN
F 2 "Module:Arduino_UNO_R3" H 6050 3150 50  0001 C CIN
F 3 "https://www.arduino.cc/en/Main/arduinoBoardUno" H 6050 3150 50  0001 C CNN
	1    6050 3150
	1    0    0    -1  
$EndComp
$Comp
L arduino_micro:micro U?
U 1 1 6930BEC5
P 2950 4650
F 0 "U?" H 2948 2165 50  0000 C CNN
F 1 "micro" H 2948 2074 50  0000 C CNN
F 2 "" H 2950 4798 50  0001 C CNN
F 3 "" H 2950 4798 50  0001 C CNN
	1    2950 4650
	-1   0    0    1   
$EndComp
Text GLabel 3800 3800 3    50   Input ~ 0
SCK
Text GLabel 3900 3800 3    50   Input ~ 0
DAT
Text GLabel 4000 3800 3    50   Input ~ 0
RST
Wire Wire Line
	3800 3654 3800 3800
Wire Wire Line
	3452 3554 3900 3554
Wire Wire Line
	4000 3800 4000 3454
NoConn ~ 3452 3754
NoConn ~ 3452 3854
NoConn ~ 3452 3354
NoConn ~ 3452 3254
NoConn ~ 3452 3154
NoConn ~ 3452 3054
NoConn ~ 3452 2954
NoConn ~ 3452 2854
NoConn ~ 3452 2754
NoConn ~ 3452 2654
NoConn ~ 3452 2554
NoConn ~ 2452 2554
NoConn ~ 2452 2654
NoConn ~ 2452 2754
NoConn ~ 2452 2854
NoConn ~ 2452 2954
NoConn ~ 2452 3054
NoConn ~ 2452 3154
NoConn ~ 2452 3254
NoConn ~ 2452 3454
NoConn ~ 2452 3754
NoConn ~ 2452 3854
NoConn ~ 2852 4254
NoConn ~ 3052 4254
Wire Wire Line
	2952 2254 3658 2254
Wire Wire Line
	3658 2254 3658 4334
Wire Wire Line
	5950 4334 5950 4250
NoConn ~ 6550 2550
NoConn ~ 6550 2750
NoConn ~ 6550 2950
NoConn ~ 6550 3150
NoConn ~ 6550 3250
NoConn ~ 6550 3350
NoConn ~ 6550 3450
NoConn ~ 6550 3550
NoConn ~ 6550 3650
NoConn ~ 6550 3850
NoConn ~ 6550 3950
NoConn ~ 5550 2550
NoConn ~ 5550 2650
$Comp
L Device:R R?
U 1 1 693244FB
P 4270 3654
F 0 "R?" V 3884 3616 50  0000 C CNN
F 1 "10k" V 3964 3614 50  0000 C CNN
F 2 "" V 4200 3654 50  0001 C CNN
F 3 "~" H 4270 3654 50  0001 C CNN
	1    4270 3654
	0    1    1    0   
$EndComp
Wire Wire Line
	3452 3654 3800 3654
Connection ~ 3800 3654
Wire Wire Line
	3800 3654 4120 3654
$Comp
L Device:R R?
U 1 1 693276B0
P 4370 3554
F 0 "R?" V 4084 3568 50  0000 C CNN
F 1 "10k" V 4162 3566 50  0000 C CNN
F 2 "" V 4300 3554 50  0001 C CNN
F 3 "~" H 4370 3554 50  0001 C CNN
	1    4370 3554
	0    1    1    0   
$EndComp
$Comp
L Device:R R?
U 1 1 69327A05
P 4470 3454
F 0 "R?" V 4286 3526 50  0000 C CNN
F 1 "10k" V 4362 3522 50  0000 C CNN
F 2 "" V 4400 3454 50  0001 C CNN
F 3 "~" H 4470 3454 50  0001 C CNN
	1    4470 3454
	0    1    1    0   
$EndComp
Wire Wire Line
	3900 3554 3900 3800
Wire Wire Line
	4220 3554 3900 3554
Connection ~ 3900 3554
Wire Wire Line
	3452 3454 4000 3454
Connection ~ 4000 3454
Wire Wire Line
	4000 3454 4320 3454
$Comp
L Device:R R?
U 1 1 693309D3
P 4890 3654
F 0 "R?" V 5284 3618 50  0000 C CNN
F 1 "10k" V 5212 3618 50  0000 C CNN
F 2 "" V 4820 3654 50  0001 C CNN
F 3 "~" H 4890 3654 50  0001 C CNN
	1    4890 3654
	0    1    -1   0   
$EndComp
$Comp
L Device:R R?
U 1 1 693309DA
P 4990 3554
F 0 "R?" V 5288 3582 50  0000 C CNN
F 1 "10k" V 5214 3578 50  0000 C CNN
F 2 "" V 4920 3554 50  0001 C CNN
F 3 "~" H 4990 3554 50  0001 C CNN
	1    4990 3554
	0    1    -1   0   
$EndComp
$Comp
L Device:R R?
U 1 1 693309E0
P 5090 3454
F 0 "R?" V 4884 3550 50  0000 C CNN
F 1 "10k" V 4958 3546 50  0000 C CNN
F 2 "" V 5020 3454 50  0001 C CNN
F 3 "~" H 5090 3454 50  0001 C CNN
	1    5090 3454
	0    1    1    0   
$EndComp
Wire Wire Line
	4712 2950 5550 2950
Wire Wire Line
	4620 3454 4640 3454
Wire Wire Line
	4712 2950 4712 3654
Wire Wire Line
	4420 3654 4712 3654
Wire Wire Line
	4712 3654 4740 3654
Connection ~ 4712 3654
Wire Wire Line
	4640 3454 4640 2750
Connection ~ 4640 3454
Wire Wire Line
	4640 3454 4940 3454
Wire Wire Line
	4640 2750 5550 2750
Wire Wire Line
	4520 3554 4674 3554
Connection ~ 4674 3554
Wire Wire Line
	4674 3554 4840 3554
Wire Wire Line
	4674 2850 5550 2850
Wire Wire Line
	4674 2850 4674 3554
Wire Wire Line
	3658 4334 5240 4334
Connection ~ 5240 4334
Wire Wire Line
	5240 4334 5950 4334
Connection ~ 5240 3654
Wire Wire Line
	5240 3654 5240 3554
Wire Wire Line
	5240 3654 5240 4334
Wire Wire Line
	5140 3554 5240 3554
Connection ~ 5240 3554
Wire Wire Line
	5240 3554 5240 3454
Wire Wire Line
	5040 3654 5240 3654
Text Notes 4334 3814 0    50   Italic 0
""Level Shift""
$EndSCHEMATC
