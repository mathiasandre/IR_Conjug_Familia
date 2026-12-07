%Macro Gini(data=,var=,pond=,crit=,pseudo=,where=,out=_gini_);
%global gini;
     proc sort data=&data

          out=&out(keep=&var &pond &pseudo &crit);
     by &crit &var;run;

     %if &pseudo= %then %let pseudo=&var;
     %if &pond= %then %let pond=1; %*pond doit absolument être entier !;

     data &out(keep=&crit effectif moyenne gini);
     set &out end=fin; by &crit &var;
     retain _eff 0 gini 0 _pond 0 _mass 0 _moy 0;
     %if &crit ne %then %do;
        if first.&crit then do; _eff=0; _mass=0; gini=0; end;
     %end;
	     _mass=_mass+&pond*&pseudo;
	     gini=gini+&pond*&pseudo*(2*_eff+&pond+1)/2;
		 _eff=_eff+&pond;
	     %if &crit ne %then %do; if last.&crit then do; %end;
	     %else %do; if fin then do; %end;
	     gini=2*gini/(_mass*_eff)-1-1/_eff;_moy=_mass/_eff;
	     effectif=_eff;moyenne=_moy;
	     label effectif="Frequence" moyenne="Moyenne de &pseudo" gini="Gini";
		 call symput ('gini',gini);
	     output;
		 end;
	 run;
%MEND gini;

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

%Gini(data=revenus,var=rev,pond=pond);
proc print data=_gini_; run;
%put gini=&gini;
%Gini(data=revenus,var=rev,pond=pond,crit=grp);
proc print data=_gini_; run;
