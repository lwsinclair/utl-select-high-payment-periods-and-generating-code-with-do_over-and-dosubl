/* Bundle: t002_merge_payment_keintz
   Source: utl-select-high-payment-periods-and-generating-code-with-do_over-and-dosubl.sas
   Exercises the Jablonski robust solution's data preparation: building sorted BEG
   and END datasets from overlapping account date ranges, plus the payment time
   series sorted by (act, day).  Demonstrates PROC SORT and date-range dataset
   construction from the repo's more complex test case.
*/

/* Metadata with overlapping date ranges per account — Jablonski's more complex input */
data havDte;
  retain act;
  informat beg end date10.;
  format beg end date10.;
  input act beg end;
  if lag(act) ne act then n = 32;
  n + 1; drop n;
  period = byte(n);
CARDS4;
1 01JAN2021 03JAN2021
1 03JAN2021 05JAN2021
1 05JAN2021 07JAN2021
2 05jan2021 10JAN2021
2 06jan2021 09JAN2021
2 07jan2021 08JAN2021
3 11JAN2021 13JAN2021
4 11MAR2021 13MAR2021
;;;;
run;

/* Payment time series with three accounts */
data havMth;
  format act 1. day date9.;
  do act=1,2,3;
    do day='01JAN2021'd to '15JAN2021'd;
      paymnt = int(100*uniform(1234));
      output;
    end;
  end;
run;

/* Split date-range metadata into BEG subset and END subset, each sorted */
proc sort data=havDte(drop=end) out=havDteB;
  by act beg;
run;

proc sort data=havDte(drop=beg) out=havDteE;
  by act end;
run;

/* Sort the time series for interleave-by */
proc sort data=havMth;
  by act day;
run;

/* Show the prepared datasets */
proc print data=havDteB;
  title "BEG periods sorted by (act, beg)";
run;

proc print data=havDteE;
  title "END periods sorted by (act, end)";
run;

proc print data=havMth(obs=10);
  title "Payment time series sorted by (act, day) — first 10 rows";
run;
