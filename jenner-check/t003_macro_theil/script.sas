%MACRO THEIL(data=,var=,pond=,crit=,Out=_Theil_,Where=);
	%global theil;
     options nonotes dquote;run;
     data &out(keep=&var &pond &crit _xlogx);
     set &data;
	 &var = abs(&var);
	 if &var ne 0 then do;
     _xlogx=&var*log(&var);end;
	  else do; _xlogx=0;end;
     proc summary data=&out;class &crit;
     var &var _xlogx;
     %if &pond ne %then %do;weight &pond;%end;
     output out=&out mean(&var)=&var mean(_xlogx)=_xlogx
                sum(&var)=_mas;
     data &out(keep=&crit &var _freq_ theil part);
     set &out end=fin ;
     retain pcum1 0 pcum2 0 ttot mtot motot;
	 if &var ne 0 then do;
     	theil=-log(&var)+_xlogx/&var; end;
	 else do; theil=0;end;
     if _n_=1 then do;mtot=_mas;ttot=theil;
             motot=&var;end;
     else do;
       thexp=_mas*theil/mtot;
       pexp=thexp/ttot;pcum1=pcum1+pexp;
       pcum2=pcum2+(_mas/mtot)*log(&var/motot)/ttot;
     end;
     if fin then part=100*pcum2;
     label &var="Moyenne" _freq_="Effectif"
           theil="Theil" part="Part expliquee (en %)";
	 call symput('theil',theil);
     proc print label data=&out;id &crit;
     var &var _freq_ theil part;
     title2 "Indice de THEIL pour la variable &var";
     run;title2 ;options notes;run;
%MEND THEIL;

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

%theil(data=revenus,var=rev,pond=pond,crit=grp);
%put theil=&theil;
