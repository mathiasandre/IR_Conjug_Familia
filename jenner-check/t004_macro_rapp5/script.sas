%MACRO rapp5(data=,var=,pond=,Out=_rapp5_);
proc sort data=&data; by &var; run;
	proc univariate noprint data=&data;
		var &var;
		output out=temp_bidon2 pctlpts=20 80 pctlpre=quant 
				pctlname=i1 i2;
		freq &pond;
	run;
%global rapp5;
data temp_bidon2;
set temp_bidon2;
rapp=quanti2/quanti1;
call symput('rapp5',rapp);
run;

	proc sql;
	drop table temp_bidon2;
	quit;
%mend rapp5;

data revenus;
  input id grp $ rev pond;
  datalines;
1 A 1200 1
2 A 1500 2
3 A 1800 1
4 A 2500 2
5 A 4000 1
6 B 900 1
7 B 1100 1
8 B 2100 2
9 B 3000 1
10 B 5200 1
11 B 800 2
12 B 1700 1
;
run;

%rapp5(data=revenus,var=rev,pond=pond);
%put rapp5=&rapp5;
