/* stand-in for the Telco churn csv read by PROC IMPORT in the original script */
libname MUW ".";

/* stand-in for the Telco Churn csv that PROC IMPORT read from the author's desktop */
data MUW.SAS_PROJECT;
  length CustomerID 8 Churn $3 MaritalStatus $3 CreditRating $10 Occupation $8 PrizmCode $8 IncomeGroup 8 NewCellphoneUser $3 NotNewCellphoneUser $3;
  input CustomerID Churn $ MonthsInService MonthlyRevenue MonthlyMinutes TotalRecurringCharge DroppedCalls BlockedCalls CurrentEquipmentDays MaritalStatus $ CreditRating $ Occupation $ PrizmCode $ IncomeGroup NewCellphoneUser $ NotNewCellphoneUser $;
  datalines;
3000002 Yes 61 24 219 22 0 0 361 Yes 1-Highest Professional Suburban 4 No Yes
3000010 Yes 58 16 10 17 0 0 1504 No 4-Medium Professional Suburban 5 No Yes
3000014 No 60 38 8 38 0.7 0 1812 No 3-Good Other Town 6 No Yes
3000022 No 59 82 1312 75 52.3 20.7 458 Yes 4-Medium Professional Other 9 No Yes
3000026 Yes 53 17 0 17 0 0 852 No 3-Good Professional Suburban 1 No Yes
3000030 No 53 38 682 38 3.7 0 231 No 1-Highest Crafts Town 9 No Yes
3000038 No 57 43 509 44 0.3 0 601 Yes 2-High Clerical Suburban 6 Yes No
3000042 Yes 59 17 3 17 0 0 1096 No 3-Good Other Suburban 7 No Yes
3000046 No 59 52 1200 50 2 2.7 640 Yes 1-Highest Professional Suburban 9 No Yes
3000050 No 51 29 48 30 0 0 410 No 4-Medium Professional Town 4 Yes No
3000054 Yes 52 35 220 35 1.3 0 970 No 5-Low Clerical Other 3 No Yes
3000058 No 33 41 360 40 1 0 1400 Yes 2-High Crafts Town 8 No Yes
3000062 No 24 52 812 50 4 3.3 322 No 2-High Professional Suburban 7 Yes No
3000066 Yes 19 20 91 20 0 0 780 No 6-Lowest Other Other 2 No Yes
3000070 No 36 66 940 65 7.7 1.7 1560 Yes 3-Good Professional Suburban 9 No Yes
3000074 No 42 49 445 49 2.3 0 1110 Yes 4-Medium Clerical Town 5 No Yes
3000078 Yes 11 31 130 30 0.3 0 205 No 5-Low Crafts Other 4 Yes No
3000082 No 15 58 770 55 5 1 289 No 3-Good Professional Suburban 6 Yes No
3000086 NA 12 36 . 36 0 0 . No 3-Good Other Town 3 No Yes
3000090 Yes 9 27 150 25 1 0 150 No 6-Lowest Other Other 1 Yes No
3000094 No 7 45 330 45 0 0 90 Yes 2-High Clerical Suburban 7 Yes No
3000098 No 48 71 1015 70 8.3 3 1830 Yes 1-Highest Professional Suburban 9 No Yes
3000102 Yes 30 . 205 28 2.7 0 530 No 4-Medium Other Town 3 No Yes
3000106 No 22 400 600 54 3 0.7 700 No 3-Good Crafts Suburban 5 No Yes
3000110 No 45 63 880 60 6 2 1990 Yes 2-High Professional Town 8 No Yes
3000110 No 45 63 880 60 6 2 1990 Yes 2-High Professional Town 8 No Yes
3000114 Yes 14 22 75 22 0.7 0 245 No 5-Low Clerical Other 2 Yes No
3000118 No 39 47 505 46 1.7 0 880 Yes 3-Good Clerical Suburban 6 No Yes
3000122 No 27 60 725 58 4.3 1 515 No 3-Good Professional Town 7 Yes No
3000126 Yes 5 19 40 19 0 0 60 No 6-Lowest Other Other 1 Yes No
;
run;

Proc sort data=MUW.SAS_PROJECT  out=MUW.Telcom_data nodupkey;
by CustomerID;
run;

data MUW.Telcom;
set MUW.Telcom_data;
if Churn eq"NA" then delete;
run;

proc sql;
create table Telco_mcharges as
select *, coalesce (TotalRecurringCharge,46.83) as TotalRecurringCharge_updated
from MUW.Telcom;
run;

data MUW.Telcom_Income; 
length Inc_bandwidth $15;
set Telco_mcharges;
	if 0.1< TotalRecurringCharge <25 then Inc_bandwidth ='$0-$24';
	else if	 24<TotalRecurringCharge<50 then Inc_bandwidth ='$25-$49';
	else if	49< TotalRecurringCharge<75 then Inc_bandwidth ='$50-$74';
	else if 74<TotalRecurringCharge<100 then Inc_bandwidth ='$75-$99';
	else if TotalRecurringCharge >99 then Inc_bandwidth='premium';
	run;

proc freq data=MUW.Telcom_Income order=data;
   tables Churn*Inc_bandwidth / expected cellchi2 norow nocol chisq;
   output out=ChiSqData n nmiss pchi lrchi;
   /*weight Count;*/
   title 'Chi-Square Tests for Inc_bandwidth';
run;

proc freq data=MUW.Telcom order=data;
   tables Churn*MaritalStatus / expected cellchi2 norow nocol chisq;
   output out=ChiSqData n nmiss pchi lrchi;
   /*weight Count;*/
   title 'Chi-Square Tests for Marital status';
run;

proc freq data=MUW.Telcom order=data;
   tables Churn*CreditRating / expected cellchi2 norow nocol chisq;
   output out=ChiSqData n nmiss pchi lrchi;
   /*weight Count;*/
   title 'Chi-Square Tests for Credit Rating';
run;
