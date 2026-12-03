/*******************************************************************************
* Program Name : l_16_2_1_1.sas
* Study        : Phase 1/2 Open-Label Study in Advanced Solid Tumors (XXX-001)
* Output       : Listing 16.2.1.1 - Subject Analysis Populations
* Population   : All Enrolled Subjects (ENRLFL = "Y")
* Input Data   : adam.adsl (USUBJID or SUBJID, SAFFL, DLTFL, PKFL, ENRLFL)
* Output File  : l_16_2_1_1.rtf
*******************************************************************************/

%let outpath = ~\outputs;
%let rtfname = l_16_2_1_1.rtf;

/* Custom ODS style with horizontal-only clinical TLF borders */
proc template;
   define style styles.cdisc_tlf;
      parent = styles.rtf;
      style body /
         font_face = "Courier New"
         font_size = 9pt
         leftmargin = 1.0in
         rightmargin = 1.0in
         topmargin = 1.0in
         bottommargin = 1.0in;

      style table from output /
         frame = hsides
         rules = groups
         borderwidth = 1pt
         bordercolor = black
         cellpadding = 3pt
         cellspacing = 0pt
         background = white
         width = 100%;

      style header from headersandfooters /
         font_face = "Courier New"
         font_size = 9pt
         font_weight = bold
         background = white
         color = black
         borderbottomcolor = black
         borderbottomwidth = 1pt
         bordertopcolor = black
         bordertopwidth = 1pt
         borderleftwidth = 0pt
         borderrightwidth = 0pt;

      style data from data /
         font_face = "Courier New"
         font_size = 9pt
         background = white
         color = black
         borderwidth = 0pt;

      style systemtitle /
         font_face = "Courier New"
         font_size = 9pt
         font_weight = bold
         just = left
         background = white
         color = black;

      style systemfooter /
         font_face = "Courier New"
         font_size = 8.5pt
         just = left
         background = white
         color = black;
   end;
run;

/* Step 1: Prepare ADSL data for Enrolled Subjects and map Y/N to Yes/No */
data work.lis_16_2_1_1;
   set adam.adsl (where = (upcase(strip(enrlfl)) = "Y"));

   length subj_id $15
          saffl_disp dltfl_disp pkfl_disp enrlfl_disp $3;

   /* Use SUBJID if present, otherwise extract subject portion from USUBJID */
   if not missing(strip(subjid)) then subj_id = strip(subjid);
   else if index(usubjid, "/") > 0 then subj_id = scan(usubjid, -1, "/");
   else subj_id = strip(usubjid);

   /* Format population flags consistently as Yes / No */
   if upcase(strip(saffl))  = "Y" then saffl_disp  = "Yes"; else saffl_disp  = "No";
   if upcase(strip(dltfl))  = "Y" then dltfl_disp  = "Yes"; else dltfl_disp  = "No";
   if upcase(strip(pkfl))   = "Y" then pkfl_disp   = "Yes"; else pkfl_disp   = "No";
   if upcase(strip(enrlfl)) = "Y" then enrlfl_disp = "Yes"; else enrlfl_disp = "No";

   keep subj_id saffl_disp dltfl_disp pkfl_disp enrlfl_disp;
run;

proc sort data = work.lis_16_2_1_1;
   by subj_id;
run;

/* Step 2: Capture formatted run timestamp (DDMMMYYYY HH:MM) */
%let run_dt = %sysfunc(putn(%sysfunc(datetime()), datetime15.));
%let run_date = %upcase(%substr(&run_dt., 1, 9));
%let run_time = %substr(&run_dt., 11, 5);

/* Step 3: Generate RTF listing matching the mock shell */
options nodate nonumber orientation = landscape papersize = letter;

ods listing close;
ods rtf file = "&outpath.\&rtfname." style = styles.cdisc_tlf bodytitle;

title1 j=l "Protocol: XXX-001" j=r "Page ^{thispage} of ^{lastpage}";
title2 j=l "Study Title: Phase 1/2 Open-Label Study in Advanced Solid Tumors";
title3 j=c " ";
title4 j=c "Listing 16.2.1.1";
title5 j=c "Subject Analysis Populations";
title6 j=c "All Enrolled Subjects";

footnote1 j=l "Abbreviations: DLT = Dose-Limiting Toxicity; PK = Pharmacokinetics.";
footnote2 j=l "Note: Population flags are derived from ADaM dataset ADSL (SAFFL, DLTFL, PKFL, ENRLFL).";
footnote3 j=l "Source: ADSL | Program: l_16_2_1_1.sas | Output Date/Time: &run_date. &run_time.";

proc report data = work.lis_16_2_1_1 nowd headline headskip split = "|";
   column subj_id saffl_disp dltfl_disp pkfl_disp enrlfl_disp;

   define subj_id     / display "Subject|Number"     style(column)=[just=left cellwidth=18%]   style(header)=[just=left];
   define saffl_disp  / display "Safety|Population"  style(column)=[just=center cellwidth=20%] style(header)=[just=center];
   define dltfl_disp  / display "DLT Evaluable|Population" style(column)=[just=center cellwidth=22%] style(header)=[just=center];
   define pkfl_disp   / display "PK Evaluable|Population"  style(column)=[just=center cellwidth=20%] style(header)=[just=center];
   define enrlfl_disp / display "Enrolled|Population" style(column)=[just=center cellwidth=20%] style(header)=[just=center];
run;

ods rtf close;
ods listing;