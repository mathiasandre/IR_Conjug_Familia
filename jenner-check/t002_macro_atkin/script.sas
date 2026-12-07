%MACRO ATKIN(Data=,var=,POND=,CRIT=,Out=_atkin_,where=);
     *        INDICES DE ATKINSON
                        A  1/A
           I=1-(SUM(R/M)  );
     options nonotes dquote;run;
     %if &crit = %then %do;
       data &out(keep=&var &pond &crit);
       set &data(where=((&var>0)
            %if &where ne %then %do;%str(&) &where %end; ) );
     %end;
     %else %do;
     proc sort data=&data(where=((&var>0)
            %if &where ne %then %do;%str(&) &where %end; ) )
       out=&out(keep=&var &pond &crit);by &crit;
     %end;
     proc summary data=&out;
     %if &crit ne %then %do;class &crit;%end;
     var &var;
     %if &pond ne %then %do;weight &pond;%end;
     output out=_ATK mean=_mvar ;
     data &out;
     if _n_=1 then set _ATK(where=(_type_=0) rename=(_mvar=_mx));
     %if &crit ne %then %do;
       merge &out _ATK(where=(_type_=1));by &crit;
       _rap=&var/_mvar;
       _c075_=_rap**0.75;_c050_=sqrt(_rap);_c025_=_rap**0.25;
       _c0_=log(_rap);_cm025_=1/_c025_;_cm050_=1/_c050_;
       _cm075_=1/_c075_;_cm1_=1/_rap;_cm2_=1/(_rap*_rap);
       _cm5_=1/(_rap**5);_cm10_=1/(_rap**10);
     %end;
     %else %do;set &out;%end;
     _rap=&var/_mx;
     _a075_=_rap**0.75;_a050_=sqrt(_rap);_a025_=_rap**0.25;
     _a0_=log(_rap);_am025_=1/_a025_;_am050_=1/_a050_;
     _am075_=1/_a075_;_am1_=1/_rap;_am2_=1/(_rap*_rap);
     _am5_=1/(_rap**5);_am10_=1/(_rap**10);
     proc summary data=&out;var
      _a075_ _a050_ _a025_ _a0_ _am025_ _am050_ _am075_ _am1_ _am2_
      _am5_ _am10_
      %If &crit ne %then %do;
        _c075_ _c050_ _c025_ _c0_ _cm025_ _cm050_ _cm075_ _cm1_ _cm2_
        _cm5_ _cm10_ %end;;
     %if &crit ne %then %do;class &crit;%end;
     %if &pond ne %then %do;weight &pond;%end;
     output out=&out mean= ;
     data &out(drop=_type_
      %If &crit ne %then %do;
        _c075_ _c050_ _c025_ _c0_ _cm025_ _cm050_ _cm075_ _cm1_ _cm2_
        _cm5_ _cm10_ %end;);
     set &out;
     _a075_=1-(_a075_**(1/0.75));_a050_=1-_a050_*_a050_;
     _a025_=1-(_a025_**4);_a0_=1-exp(_a0_);
     _am025_=1-1/(_am025_**4);_am050_=1-1/(_am050_*_am050_);
     _am075_=1-1/(_am075_**(1/0.75));_am1_=1-1/_am1_;
     _am2_=1-1/(sqrt(_am2_));_am5_=1-1/(_am5_**0.2);
     _am10_=1-1/(_am10_**0.1);
      %If &crit ne %then %do;
      if _n_>1 then do;
       _a075_=1-(_c075_**(1/0.75));_a050_=1-_c050_*_c050_;
       _a025_=1-(_c025_**4);_a0_=1-exp(_c0_);
       _am025_=1-1/(_cm025_**4);_am050_=1-1/(_cm050_*_cm050_);
       _am075_=1-1/(_cm075_**(1/0.75));_am1_=1-1/_cm1_;
       _am2_=1-1/(sqrt(_cm2_));_am5_=1-1/(_cm5_**0.2);
       _am10_=1-1/(_cm10_**0.1);
      end;%end;
     label _a075_="Norme 0.75" _a050_="Norme 0.50"
           _a025_="Norme 0.25" _a0_="Norme 0"
           _am025_="Norme -0.25" _am050_="Norme -0.50"
           _am075_="Norme -0.75" _am1_="Norme -1"
           _am2_="Norme -2" _am5_="Norme -5" _am10_="Norme -10";
     proc print data=&out label;
     var &crit
      _a075_ _a050_ _a025_ _a0_ _am025_ _am050_ _am075_ _am1_ _am2_
      _am5_ _am10_ ;
     title2 "Indicateurs d'Atkinson pour la variable &var";
     run;title2;options notes;run;
	 %global atkin75;
	 %global atkin50;
	 %global atkin25;
	 %global atkin0;
	data _null_;
	set &out;
	call symput('atkin75',_a075_); 
	call symput('atkin50',_a050_);
	call symput('atkin25',_a025_);
	call symput('atkin0',_a0_);
	run;
%MEND ATKIN;
%macro atkin0(Data=,var=,POND=,CRIT=,Out=_atkin_,where=);
%atkin(Data=&data,var=&var,POND=&pond,CRIT=&crit,Out=&out,where=&where);
%mend atkin0;
%macro atkin25(Data=,var=,POND=,CRIT=,Out=_atkin_,where=);
%atkin(Data=&data,var=&var,POND=&pond,CRIT=&crit,Out=&out,where=&where);
%mend atkin25;
%macro atkin50(Data=,var=,POND=,CRIT=,Out=_atkin_,where=);
%atkin(Data=&data,var=&var,POND=&pond,CRIT=&crit,Out=&out,where=&where);
%mend atkin50;
%macro atkin75(Data=,var=,POND=,CRIT=,Out=_atkin_,where=);
%atkin(Data=&data,var=&var,POND=&pond,CRIT=&crit,Out=&out,where=&where);
%mend atkin75;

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


%atkin(data=revenus,var=rev,pond=pond);
%put atkin50=&atkin50;
