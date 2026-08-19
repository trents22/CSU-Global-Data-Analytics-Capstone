ods noproctitle;
ods graphics / imagemap=on;

*******************************************************************************************************;
*Adapted from 6_SAS Code-Two Sample T-tests and Binary Logistic Regression Model.sas;
*Original reads MIS581.ENGINE_TRAIN / MIS581.ENGINE_VALIDATION via a local LIBNAME -
*here the same train/validation split is supplied inline as small synthetic samples
*with the same shape (six IoT sensor variables plus engine_condition) as the real
*dataset. This bundle exercises the model-build, scoring, and evaluation section;
*the two-sample PROC TTEST section of this same source file is exercised in t002;

data engine_train;
	input rpm oil_pres fuel_pres coolant_pres oil_temp coolant_temp engine_condition;
	datalines;
863.6 2.2003 7.788 1.8695 82.3587 76.5207 1
437.3 2.0845 5.617 2.3521 76.4035 71.0111 0
1051.9 2.2584 15.02 2.3089 78.2692 84.2826 1
264.2 2.0156 8.5747 0.9131 80.5217 73.0456 0
1197.0 3.1416 10.0262 1.9429 74.0838 75.6678 1
892.2 1.6495 4.8898 2.2606 77.4496 81.5575 0
821.8 2.2554 15.2076 1.5628 82.7102 82.7175 1
887.2 2.8373 6.7728 0.1889 72.2097 72.0008 0
1237.7 1.7841 10.2542 1.3011 77.4079 72.102 1
397.3 1.6179 2.4075 1.9893 72.4986 67.0173 0
731.8 2.9142 13.6379 2.2383 81.645 88.5996 1
248.2 2.6054 6.1968 1.8933 77.4723 70.7577 0
586.8 2.0028 7.7414 1.6218 75.6006 75.7364 1
570.7 2.3346 8.0807 2.1307 73.0549 78.6246 0
667.4 1.7534 8.8771 3.0499 74.5245 75.8938 1
449.3 2.4849 4.2944 1.0938 75.3388 64.7606 0
1291.6 4.7306 13.2166 2.395 78.8837 77.6055 1
640.8 1.9948 3.4512 2.1982 78.4865 67.1535 0
1228.3 3.86 8.4972 2.0373 82.2666 73.4423 1
478.4 2.895 2.934 1.3076 80.1649 79.6173 0
1209.4 3.3664 15.2983 1.8989 83.6974 79.368 1
643.7 1.8719 3.1818 1.7278 77.4385 81.7586 0
1100.1 3.0402 9.7982 4.1062 77.7992 84.0071 1
670.8 2.8975 2.3361 1.696 73.5449 75.1612 0
;
run;

data engine_validation;
	input rpm oil_pres fuel_pres coolant_pres oil_temp coolant_temp engine_condition;
	datalines;
1091.4 4.1006 14.6628 1.8093 83.4656 78.2197 1
449.9 0.4258 5.5516 0.1031 74.7948 75.7737 0
1172.8 2.0858 13.8487 2.5544 76.2583 85.4744 1
704.2 1.4573 5.5448 1.5875 77.6853 77.5358 0
1192.0 2.201 6.2062 1.368 77.3825 82.4492 1
870.9 1.3086 4.0077 1.4373 80.5348 74.1722 0
765.7 4.1483 15.9182 3.7777 78.3829 75.1006 1
495.6 0.4726 1.7413 1.1717 79.652 76.335 0
876.3 4.8402 7.7883 1.8756 77.0094 82.3079 1
817.3 1.2097 8.3533 2.3487 76.3126 79.9657 0
;
run;

*******************************************************************************************************;

*BINARY LOGSITIC REGRESSION;
*Model creation with training data;
proc logistic data=engine_train outmodel=engine_model plots(maxpoints=none);
	model engine_condition(event='0') = rpm fuel_pres coolant_pres coolant_temp
		oil_pres oil_temp / link=logit selection=backward slstay=0.05
		hierarchy=single technique=fisher;
run;

*****MODEL ANALYSIS WITH TRAINING DATA*****
*Score the training dataset using the saved model;
proc logistic inmodel=engine_model;
    score data=engine_train
          out=pred_train;
run;

*Create a predicted classification variable based on a 0.5 cutoff;
data pred_train;
    set pred_train;
    if P_0 >= 0.5 then pred_class = '0';
    else pred_class = '1';
    correct = (engine_condition = pred_class);
run;

*Create a confusion matrix;
proc tabulate data=pred_train;
    class engine_condition pred_class;
    table engine_condition='Actual',
          (pred_class='Predicted' all)*(n='Count')
          / misstext='0';
    title "Confusion Matrix for Training Data";
run;

data confusion_train;
    set pred_train;
    *Event of interest = 0 (positive). 0 shows a maintenance event;
    if engine_condition = '0' and pred_class = '0' then TP = 1; else TP = 0;
    if engine_condition = '0' and pred_class = '1' then FN = 1; else FN = 0;
    if engine_condition = '1' and pred_class = '0' then FP = 1; else FP = 0;
    if engine_condition = '1' and pred_class = '1' then TN = 1; else TN = 0;
run;

*Summarize TP, FP, TN, FN;
proc means data=confusion_train noprint;
    var TP FN FP TN;
    output out=stats_train sum=TP_sum FN_sum FP_sum TN_sum;
run;

*Calculate sensitivity, specificity, accuracy;
data metrics_train;
    set stats_train;
    sensitivity = TP_sum / (TP_sum + FN_sum);
    specificity = TN_sum / (TN_sum + FP_sum);
    accuracy    = (TP_sum + TN_sum) / (TP_sum + TN_sum + FP_sum + FN_sum);
run;

*Clean up table;
proc print data=metrics_train noobs label;
    var sensitivity specificity accuracy;
    format sensitivity specificity accuracy percent8.2;
    label sensitivity = "Sensitivity"
          specificity = "Specificity"
          accuracy    = "Accuracy";
    title "Model Performance Metrics for Training Data (Event = 0)";
run;

*****MODEL ANALYSIS WITH VALIDATION DATA*****
*Score the validation dataset using the saved model;
proc logistic inmodel=engine_model;
    score data=engine_validation
          out=pred_validation;
run;

*Create a predicted classification variable based on a 0.5 cutoff;
data pred_validation;
    set pred_validation;
    if P_0 >= 0.5 then pred_class = '0';
    else pred_class = '1';
    correct = (engine_condition = pred_class);
run;

*Create a confusion matrix;
proc tabulate data=pred_validation;
    class engine_condition pred_class;
    table engine_condition='Actual',
          (pred_class='Predicted' all)*(n='Count')
          / misstext='0';
    title "Confusion Matrix for Validation Data";
run;

data confusion_validation;
    set pred_validation;
    *Event of interest = 0 (positive). 0 shows a maintenance event;
    if engine_condition = '0' and pred_class = '0' then TP = 1; else TP = 0;
    if engine_condition = '0' and pred_class = '1' then FN = 1; else FN = 0;
    if engine_condition = '1' and pred_class = '0' then FP = 1; else FP = 0;
    if engine_condition = '1' and pred_class = '1' then TN = 1; else TN = 0;
run;

*Summarize TP, FP, TN, FN;
proc means data=confusion_validation noprint;
    var TP FN FP TN;
    output out=stats_validation sum=TP_sum FN_sum FP_sum TN_sum;
run;

*Calculate sensitivity, specificity, accuracy;
data metrics_validation;
    set stats_validation;
    sensitivity = TP_sum / (TP_sum + FN_sum);
    specificity = TN_sum / (TN_sum + FP_sum);
    accuracy    = (TP_sum + TN_sum) / (TP_sum + TN_sum + FP_sum + FN_sum);
run;

*Clean up table;
proc print data=metrics_validation noobs label;
    var sensitivity specificity accuracy;
    format sensitivity specificity accuracy percent8.2;
    label sensitivity = "Sensitivity"
          specificity = "Specificity"
          accuracy    = "Accuracy";
    title "Model Performance Metrics for Validation Data (Event = 0)";
run;
