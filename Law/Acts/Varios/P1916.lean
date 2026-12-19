import Law.Common

/-!
# Varios — batch 1916

Articles formalized:
* Lei 56/2019 [corpo] art. 3 (list of 197 decree-laws of 1981–1985 declared not in force in the area of
  finance, al. a) to al. oooooooo)).

Triaged: none.

## Modelling choices and readings
* A decree-law is identified by its number as printed (a string, to keep letter suffixes such as
  "96-A") and its four-digit year (the DB text gives two digits, "/81" … "/85", read as 1981 … 1985).
* The descriptive clauses of each alínea ("que …") are not encoded; only the identification of the
  decree-law decides whether it is covered. Dates of publication are not encoded either.
* The year range of the object of the law (art. 1, outside this batch) is defined locally with its own
  Source line, only to check the list against it.

## Theorems
* `financeList_length` (197 entries, one per alínea), `financeList_nodup` (no decree-law listed twice),
  `financeList_within_object` (every listed decree-law falls in the 1981–1985 range of art. 1).

## Notes
* Al. oooooooo) mentions that DL 518/85 itself revoked DL 16/83; that is a description of the listed
  decree, not a declaration by this article, and is not encoded.
* No findings.
-/

namespace Law.Acts.Varios.P1916

/-- Source: Lei 56/2019 [corpo] art. 1 (vigor 1900-01-01). The law declares not in force decree-laws published between 1981 and 1985 (inclusive range of years). -/
def objectYears : Nat × Nat := (1981, 1985)

/-- Source: Lei 56/2019 [corpo] art. 3 (vigor 2019-08-10). Decree-laws (number as printed, year) declared not in force in the area of finance, al. a) to al. oooooooo), in the order listed. -/
def financeList : List (String × Nat) :=
 [("6", 1981), ("24", 1981), ("96-A", 1981), ("96-B", 1981), ("131", 1981), ("132", 1981), ("135", 1981), ("136", 1981),
     ("137", 1981), ("138", 1981), ("139", 1981), ("140", 1981), ("140-A", 1981), ("147", 1981), ("164", 1981), ("196", 1981),
     ("197", 1981), ("198", 1981), ("199", 1981), ("218", 1981), ("252", 1981), ("260-B", 1981), ("324", 1981), ("342-A", 1981),
     ("354-A", 1981), ("354-B", 1981), ("364", 1981), ("86", 1982), ("88", 1982), ("89", 1982), ("100", 1982), ("115-A", 1982),
     ("115-B", 1982), ("115-C", 1982), ("128", 1982), ("129", 1982), ("130", 1982), ("132", 1982), ("148", 1982), ("154-A", 1982),
     ("155", 1982), ("196", 1982), ("197", 1982), ("198", 1982), ("199", 1982), ("200", 1982), ("201", 1982), ("207-A", 1982),
     ("217-A", 1982), ("223", 1982), ("228", 1982), ("255-A", 1982), ("287", 1982), ("303", 1982), ("307", 1982), ("315", 1982),
     ("317", 1982), ("321", 1982), ("337", 1982), ("338", 1982), ("343-A", 1982), ("343-B", 1982), ("443", 1982), ("13", 1983),
     ("53", 1983), ("119-B", 1983), ("119-C", 1983), ("119-D", 1983), ("119-E", 1983), ("119-F", 1983), ("119-G", 1983), ("119-H", 1983),
     ("119-I", 1983), ("119-J", 1983), ("133", 1983), ("134", 1983), ("153", 1983), ("155", 1983), ("174", 1983), ("175", 1983),
     ("188", 1983), ("212", 1983), ("231-A", 1983), ("236-A", 1983), ("242", 1983), ("253", 1983), ("347", 1983), ("348", 1983),
     ("349-B", 1983), ("353", 1983), ("378", 1983), ("379", 1983), ("393", 1983), ("414", 1983), ("425-A", 1983), ("437", 1983),
     ("447", 1983), ("456-A", 1983), ("456-B", 1983), ("2-A", 1984), ("2-B", 1984), ("2-C", 1984), ("2-E", 1984), ("2-F", 1984),
     ("4", 1984), ("34-A", 1984), ("45-A", 1984), ("53", 1984), ("69", 1984), ("73", 1984), ("81-B", 1984), ("103-B", 1984),
     ("110", 1984), ("110-A", 1984), ("112", 1984), ("115", 1984), ("116-A", 1984), ("116-B", 1984), ("123-B", 1984), ("131", 1984),
     ("135", 1984), ("138", 1984), ("152", 1984), ("154", 1984), ("155", 1984), ("161", 1984), ("163", 1984), ("171", 1984),
     ("178", 1984), ("179", 1984), ("180", 1984), ("181", 1984), ("192", 1984), ("194", 1984), ("196", 1984), ("206", 1984),
     ("210-A", 1984), ("212-A", 1984), ("216", 1984), ("231-A", 1984), ("236", 1984), ("237", 1984), ("252", 1984), ("267", 1984),
     ("274-A", 1984), ("310-A", 1984), ("313", 1984), ("383", 1984), ("392-A", 1984), ("392-B", 1984), ("403", 1984), ("23", 1985),
     ("44", 1985), ("71", 1985), ("72", 1985), ("92-A", 1985), ("92-B", 1985), ("92-C", 1985), ("115-B", 1985), ("115-C", 1985),
     ("115-D", 1985), ("115-E", 1985), ("115-F", 1985), ("122-A", 1985), ("139", 1985), ("160", 1985), ("161", 1985), ("180", 1985),
     ("182", 1985), ("187", 1985), ("188", 1985), ("216-A", 1985), ("229", 1985), ("268", 1985), ("273", 1985), ("274", 1985),
     ("275", 1985), ("351-B", 1985), ("351-D", 1985), ("352-C", 1985), ("352-D", 1985), ("352-E", 1985), ("352-F", 1985), ("366-A", 1985),
     ("391", 1985), ("408", 1985), ("410", 1985), ("422", 1985), ("474", 1985), ("496", 1985), ("501", 1985), ("502", 1985),
     ("504-A", 1985), ("504-F", 1985), ("504-N", 1985), ("511", 1985), ("518", 1985)]

/-- Source: Lei 56/2019 [corpo] art. 3 (vigor 2019-08-10). Whether DL `n`/`y` (number as printed, e.g. "96-A") is declared not in force in the area of finance by this article. -/
def declaredNotInForceFinance (n : String) (y : Nat) : Bool := financeList.contains (n, y)

theorem financeList_length : financeList.length = 197 := by decide +kernel

theorem financeList_nodup : financeList.Nodup := by decide +kernel

theorem financeList_within_object :
    financeList.all (fun p => objectYears.1 ≤ p.2 && p.2 ≤ objectYears.2) = true := by decide +kernel

end Law.Acts.Varios.P1916
