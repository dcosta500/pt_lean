import Law.Common

/-!
# DL 23/2014, part 14: entry into force (art. 47)

## Articles formalized
[corpo] art. 47: "O presente decreto-lei entra em vigor no prazo de 60 dias após a respetiva publicação."

## Modelling choices and readings
* Publication date: 2014-02-14 (Diário da República n.º 32/2014, Série I, as shown by the DB for this act).
* "no prazo de 60 dias após a respetiva publicação" is read as: the publication day is not counted and the decree-law
  enters into force on the day `publication + 60` (2014-04-15), as in the other entry-into-force modules of this
  project. The alternative reading (in force only on the day after the 60th day) is `entryIntoForceDayAfter`; the two
  differ by exactly one day (`readings_differ_by_one_day`), so only 2014-04-15 itself depends on the reading.
* The general rules on counting entry-into-force periods are not in this batch and are not encoded.

## Findings
None.

## Left out
Nothing: the batch has a single article.
-/

namespace Law.Acts.DL_23_2014.P014

open Law

/-- Source: DL 23/2014 [corpo] art. 47 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 32/2014,
Série I, 2014-02-14), from which the 60-day period runs. -/
def publication : Date := ⟨2014, 2, 14⟩

/-- Source: DL 23/2014 [corpo] art. 47 (vigor 1900-01-01). The decree-law enters into force 60 days after
publication (publication day not counted; in force on the 60th day). -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: DL 23/2014 [corpo] art. 47 (vigor 1900-01-01). Whether the decree-law is in force on day `d`. -/
def inForce (d : Date) : Bool := decide (entryIntoForce ≤ d)

/-- Source: DL 23/2014 [corpo] art. 47 (vigor 1900-01-01). Alternative reading: in force only on the day after the
60-day period has run out. -/
def entryIntoForceDayAfter : Date := publication.addDays 61

/-- Art. 47: with publication on 14 February 2014, the decree-law entered into force on 15 April 2014. -/
theorem entryIntoForce_date : entryIntoForce = ⟨2014, 4, 15⟩ := by decide +kernel

/-- The two readings of "no prazo de 60 dias após" differ: on 15 April 2014 the decree-law is in force under the
main reading but not yet under the day-after reading, which starts on 16 April 2014. -/
theorem readings_differ_by_one_day :
    entryIntoForceDayAfter = ⟨2014, 4, 16⟩ ∧ inForce ⟨2014, 4, 15⟩ = true ∧
    decide (entryIntoForceDayAfter ≤ ⟨2014, 4, 15⟩) = false := by decide +kernel

/-- Once in force, the decree-law stays in force for every later day (art. 47 sets no end date). -/
theorem inForce_mono (a b : Date) (hab : a ≤ b) (ha : inForce a = true) : inForce b = true := by
  unfold inForce at *
  simp only [decide_eq_true_eq] at *
  show entryIntoForce.key ≤ b.key
  exact Nat.le_trans ha hab

/-- The decree-law is not in force on its own publication day. -/
theorem not_inForce_on_publication : inForce publication = false := by decide +kernel

end Law.Acts.DL_23_2014.P014
