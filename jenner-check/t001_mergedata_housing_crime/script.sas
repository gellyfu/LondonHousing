/******************************************************************************************************/
/******************************************************************************************************/
/* Adapted from Code/mergeData.sas for the Jenner compatibility bundle.
   The join/aggregation logic (PROC SQL, unchanged below) is copied verbatim from the
   original script. The two PROC IMPORT steps read the author's own
   Raw Data/London Housing.csv and the Kaggle "London Crime" dataset referenced in the
   README (not shipped in the repo due to size); both are replaced here with small inline
   DATA steps carrying the same columns and a handful of real rows taken from
   Raw Data/London Housing.csv, plus matching crime rows built to the Kaggle schema
   (lsoa_code, borough, major_category, minor_category, value, year, month) the script
   joins against. */
/******************************************************************************************************/
/******************************************************************************************************/

/*working directory (was: libname temp "C:\Users\gelly\Documents\All Data\Temp";)*/
libname temp "./work";

/*sample of the author's own Raw Data/London Housing.csv (3 boroughs x Jan-Mar 2015)*/
data temp.housing;
	length area $30;
	informat date yymmdd10.;
	format date yymmdd10.;
	input date :yymmdd10. area $30. average_price houses_sold;
	datalines;
2015-01-01 barking and dagenham          220070 204
2015-02-01 barking and dagenham          222919 184
2015-03-01 barking and dagenham          222417 183
2015-01-01 camden                        769724 181
2015-02-01 camden                        769171 153
2015-03-01 camden                        756915 224
2015-01-01 croydon                       288819 403
2015-02-01 croydon                       290155 412
2015-03-01 croydon                       292750 479
;
run;

/*sample crime data built to the Kaggle "London Crime" schema the script joins against*/
data temp.crime;
	length borough $30 major_category $30 minor_category $40;
	input borough $30. major_category $30. minor_category $40. value year month;
	datalines;
Barking and Dagenham          Burglary                       Burglary in a Dwelling                  12 2015 1
Barking and Dagenham          Theft and Handling             Theft From Motor Vehicle                 20 2015 1
Barking and Dagenham          Violence Against the Person    Common Assault                            8 2015 2
Barking and Dagenham          Robbery                        Personal Property                         5 2015 2
Barking and Dagenham          Criminal Damage                Criminal Damage To Motor Vehicle         15 2015 3
Barking and Dagenham          Drugs                          Possession Of Drugs                       9 2015 3
Camden                        Burglary                       Burglary in a Dwelling                   30 2015 1
Camden                        Theft and Handling             Theft From Shops                         25 2015 1
Camden                        Violence Against the Person    Common Assault                            18 2015 2
Camden                        Robbery                        Business Property                        10 2015 2
Camden                        Criminal Damage                Criminal Damage To A Building             22 2015 3
Camden                        Drugs                          Trafficking Of Drugs                      6 2015 3
Croydon                       Burglary                       Burglary in Other Buildings              17 2015 1
Croydon                       Theft and Handling             Theft From Motor Vehicle                 28 2015 1
Croydon                       Violence Against the Person    Harassment                               14 2015 2
Croydon                       Robbery                        Personal Property                         9 2015 2
Croydon                       Criminal Damage                Criminal Damage To Motor Vehicle         19 2015 3
Croydon                       Drugs                          Possession Of Drugs                      11 2015 3
;
run;

/******************************************************************************************************/
/******************************************************************************************************/
/* JOIN AND AGGREGATE LONDON DATA -- unchanged from Code/mergeData.sas */
/******************************************************************************************************/
/******************************************************************************************************/
proc sql;
	CREATE TABLE temp.finalData AS
	SELECT distinct crime.borough, housing.date, housing.average_price, housing.houses_sold, crime.major_category, crime.minor_category, crime.value
	FROM temp.housing as housing
	JOIN temp.crime as crime
	ON upper(housing.area) = upper(crime.borough) AND
		year(housing.date) = crime.year AND
	    month(housing.date) = crime.month;
quit;

proc sql;
	CREATE TABLE temp.finalData AS
	SELECT distinct borough, date, average_price, houses_sold, sum(value) as totalCrime
	FROM temp.finalData
	GROUP BY borough, date;
quit;

/******************************************************************************************************/
/******************************************************************************************************/
/*REPORT THE MERGED DATA*/
/******************************************************************************************************/
/******************************************************************************************************/
/* was: proc export ... outfile = "C:\Users\gelly\Desktop\Github\LondonHousing\London Merged Data.csv" */
proc print data = temp.finalData;
	format date yymmdd10.;
run;
