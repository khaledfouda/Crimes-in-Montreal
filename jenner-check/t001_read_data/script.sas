/* Adapted from src_sas/Read_data.sas (khaledfouda/Crimes-in-Montreal).
   Original reads &root_dir\data\output\Police_Interventions_cleaned.csv via a
   hardcoded Windows path and a LIBNAME pointing at a local permanent SAS
   library. Here the CSV is inlined as DATALINES (20 rows sampled from the
   repo's actual data/output/Police_Interventions_cleaned.csv) in place of
   an INFILE-read external file, and the libname points at WORK; the DATA
   step logic, informats, and labels, and the PROC SURVEYSELECT + PROC
   PRINT + PROC CONTENTS sequence below are otherwise unmodified from the
   original script. */

libname DataLib "%sysfunc(pathname(work))";
ods escapechar='^'; /* To allow the abbr ^n for inserting new lines in titles and footnotes.*/
ods graphics on;
*---------------------------------------------;

/*Read the data and put it in a permanent sas-data-file*/
data DataLib.Crime_Data;
	length category $25
		   ARRONDIS  $40
		   DIVISION $80
		   QUART $10;
	informat DATE yymmdd.
			 LONGITUDE LATITUDE best32.;
	infile datalines dsd dlm =',';
	input category $
		  DATE
		  ARRONDIS $
		  QUART $
		  DIVISION $
		  PDQ
		  LONGITUDE
		  LATITUDE;
	*Missing coordinations has values of 1. Note that if LONGITUDE=1  THEN LATITUDE=1;
	IF LONGITUDE EQ 1 THEN DO;
		LONGITUDE = .;
		LATITUDE = .;
	END;
	IF ARRONDIS EQ 'NA' then ARRONDIS = '';
	IF DIVISION EQ 'NA' then DIVISION = '';
	format DATE DDMMYY10.;
	MONTH = put(DATE, monname3.);
	YEAR = year(DATE);
	label category='Crime Category'
	      DATE = 'Date'
	      ARRONDIS = 'district'
	      QUART = 'Time of Day'
	      MONTH = 'Month'
	      YEAR = 'Year'
	      DIVISION = 'Police Division'
	      PDQ = 'Police Division ID'
	      LONGITUDE = 'Location Long.'
	      LATITUDE = 'Location Lat.';
	datalines;
Auto theft,2018-09-13,Villeray-Saint-Michel-Parc-Extension,Day,Saint-Michel,30,-73.6267780469452,45.5677798129804
Auto theft,2018-04-30,Villeray-Saint-Michel-Parc-Extension,Day,Saint-Michel,30,-73.6267780469452,45.5677798129804
Auto theft,2018-09-01,Saint-Laurent,Night,Saint-Laurent,7,-73.6859284522176,45.519121646524
Mischief,2017-07-21,Ville-Marie,Day,Centre-ville (Ville-Marie Est),21,1,1
Mischief,2017-07-29,NA,Day,"Ville-Marie Ouest, Westmount",12,1,1
Auto theft,2017-07-30,Ville-Marie,Night,Centre-ville (Ville-Marie Est),21,1,1
Mischief,2017-07-30,Plateau,Day,Le Plateau-Mont-Royal,38,-73.5914572650228,45.5167761736121
Armed Robbery,2017-07-30,Ville-Marie,Day,Centre-ville (Ville-Marie Est),21,1,1
Auto Burglary,2017-08-01,Montreal-Nord,Day,Montreal-Nord,39,-73.6351174955662,45.6028733349345
Mischief,2017-08-01,Ville-Marie,Day,Centre-ville (Ville-Marie Est),21,1,1
Auto theft,2017-08-01,Dorval,Day,Dorval,5,-73.7408658383188,45.4437936711129
Break and Enter,2018-08-28,Saint-Laurent,Evening,Saint-Laurent,7,-73.6859284522176,45.519121646524
Break and Enter,2018-01-10,Villeray-Saint-Michel-Parc-Extension,Day,Saint-Michel,30,-73.6297720094914,45.5690872824891
Mischief,2018-11-12,Villeray-Saint-Michel-Parc-Extension,Evening,Saint-Michel,30,-73.6297720094914,45.5690872824891
Mischief,2018-08-15,Villeray-Saint-Michel-Parc-Extension,Day,Saint-Michel,30,-73.6297720094914,45.5690872824891
Break and Enter,2018-01-11,Villeray-Saint-Michel-Parc-Extension,Evening,Saint-Michel,30,-73.6297720094914,45.5690872824891
Auto Burglary,2017-08-02,Villeray-Saint-Michel-Parc-Extension,Evening,Villeray,31,1,1
Armed Robbery,2017-08-02,Ville-Marie,Evening,Centre-ville (Ville-Marie Est),21,-73.5595217380395,45.517030687683
Break and Enter,2017-08-03,Ville-Marie,Day,Centre-Sud,22,-73.5550997957096,45.52184772736
Break and Enter,2017-08-04,Mercier-Hochelaga-Maisonneuve,Day,Mercier - Hochelaga-Maisonneuve,48,-73.5332463778973,45.5959485882145
;
run;
*--------------------;
%let n_sample = 10;
* The following prints a sample of random n_sample  rows from the data,
Every time the code is run, a new random sample is show.
;
title "A random sample of &n_sample observations from the data";
title2 'Sample bundle: 20 rows shipped inline with this bundle.';
footnote 'A different sample is generated every time you run the code.';
proc surveyselect data=DataLib.crime_data method=srs rep=1
	sampsize=&n_sample out=work.sample_print(drop=Replicate) noprint;
	id _all_;
run;
proc print data=work.sample_print noobs label;
run;
*------------------------
* Print column descroptions from proc contents;
ods select Variables;
title;title2;footnote;
 proc contents data=work.sample_print;
 run;
