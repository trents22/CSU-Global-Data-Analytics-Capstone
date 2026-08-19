ods noproctitle;
ods graphics / imagemap=on;

*******************************************************************************************************;
*Adapted from 6_SAS Code-Two Sample T-tests and Binary Logistic Regression Model.sas;
*Original reads MIS581.ENGINE via a local LIBNAME - here the same six IoT sensor
*variables plus engine_condition (0 = maintenance event, 1 = normal) are supplied
*inline as a small synthetic sample with the same shape as the real dataset;

data engine;
	input rpm oil_pres fuel_pres coolant_pres oil_temp coolant_temp engine_condition;
	datalines;
1111.5 2.075 10.2002 2.1696 82.3647 85.1505 1
640.7 0.2652 3.6644 0.1417 73.5305 70.5803 0
621.2 2.5965 13.1991 3.1348 77.2044 83.839 1
595.2 0.1123 6.5436 1.0774 74.3818 65.3322 0
1365.8 3.0098 8.742 1.7901 83.4749 84.0559 1
593.9 1.4865 4.5217 1.4624 74.6497 71.2806 0
1263.5 3.8556 14.8937 3.2321 82.0457 75.6874 1
275.3 0.6498 1.0984 0.4259 72.707 67.1696 0
1108.5 3.0945 10.9614 2.1285 77.6698 89.0498 1
506.4 1.2573 1.7835 1.1208 73.1438 68.6918 0
1391.6 3.92 12.4556 3.5538 83.4285 86.64 1
276.0 0.161 2.8659 0.4748 73.4769 77.1436 0
1301.1 2.944 13.2435 2.6869 84.1455 81.8828 1
295.7 0.5686 4.7103 0.4678 76.0921 76.4673 0
919.5 2.658 15.9803 3.0286 75.9091 75.7067 1
210.3 1.2921 6.4406 0.691 72.4447 68.7243 0
1396.9 3.5873 15.7686 4.0823 75.1148 85.8108 1
524.9 1.1202 2.5012 0.9973 72.7809 69.5215 0
963.0 4.8614 15.0068 2.2902 80.0059 77.6798 1
651.9 1.754 2.7383 0.9945 76.2628 65.2926 0
1210.0 3.6181 14.229 3.0911 75.0057 79.8623 1
160.7 1.8653 7.0904 1.2643 74.1526 63.8689 0
1302.4 4.8408 8.6852 2.958 75.6921 86.409 1
571.2 0.3439 4.0646 0.8697 73.8554 76.0865 0
938.5 2.6354 12.3144 3.6898 77.0115 79.6757 1
697.3 1.3348 3.7858 0.8246 72.847 66.3705 0
870.5 3.7649 9.8409 2.1607 75.7099 84.4665 1
275.9 1.8203 6.9473 0.1992 73.666 73.0347 0
771.4 2.3969 15.4841 3.2131 79.7267 86.7693 1
594.1 0.4618 1.227 0.7035 74.9651 70.0054 0
;
run;

*******************************************************************************************************;

*TWO-SAMPLE T-TESTS;
*T-test rpm;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var rpm;
run;

*T-test Fuel pressure;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var fuel_pres;
run;

*T-test Coolant pressure;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var coolant_pres;
run;

*T-test Coolant temperature;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var coolant_temp;
run;

*T-test Oil pressure;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var oil_pres;
run;

*T-test Oil temperature;
proc ttest data=engine sides=2 h0=0 plots=none;
	class engine_condition;
	var oil_temp;
run;
