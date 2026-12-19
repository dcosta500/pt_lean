import Law.Common

/-!
# DL 82/2002 (alteração e republicação do regime da titularização de créditos), batch 007

## Articles formalized
* [decreto] art. 3.º: entry into force «cinco dias após a sua publicação».

## Modelling choices and readings
* The publication date 2002-04-05 is taken from the DRE header of the act (DR n.º 80/2002, Série I-A).
* "Cinco dias após" is read as calendar days with the publication day itself excluded, so the act is in force
  from the day `publication + 5`. The text does not say whether the transfer of a term ending on a weekend applies;
  it is not modelled (here it does not matter: the day is a Wednesday).

## Findings
None.

## Notes (not findings)
* Every annex article in this batch (12, 19, 23, 27, 28, 36, 43, 45, 48, 49, 51, 55, 58, 59) belongs to the 2002
  republication of DL 453/1999 ordered by [decreto] art. 2.º; they are triaged `superseded`. The live text is
  DL 453/1999 [corpo]: arts. 12, 19, 27, 28, 36, 43, 45 were rewritten later (e.g. the own-funds schedule of
  arts. 19/43 now remits to art. 71.º-M of the RGOIC; art. 27 now requires registo prévio, not autorização);
  arts. 23, 48, 49, 51, 55, 58, 59 are marked revoked (Lei 69/2019 art. 7.º; DL 144/2019 art. 16.º).
* In the republished art. 27 n.º 8 the restart on «pareceres previstos no n.º 3» points to n.º 3, which holds no
  pareceres (they are in n.º 5); a drafting slip in a superseded reprint, recorded here only.

## Left out
The annex articles (triaged, see above).
-/

namespace Law.Acts.DL_82_2002.P007

open Law

/-- Publication date of DL 82/2002 (DR n.º 80/2002, Série I-A de 2002-04-05). -/
def publication : Date := ⟨2002, 4, 5⟩

/-- Source: DL 82/2002 [decreto] art. 3 (vigor 1900-01-01). Entry into force five (calendar) days after the publication date, the publication day excluded. -/
def entryIntoForce (pub : Date) : Date := Date.addDays pub 5

/-- Source: DL 82/2002 [decreto] art. 3 (vigor 1900-01-01). The diploma is in force on day `t` iff `t` is on or after the entry-into-force date. -/
def inForce (pub t : Date) : Prop := entryIntoForce pub ≤ t

instance (pub t : Date) : Decidable (inForce pub t) := inferInstanceAs (Decidable (_ ≤ _))

/-- The amendments took effect on Wednesday 2002-04-10: not yet on the publication day nor four days later. -/
theorem entry_2002_04_10 :
    entryIntoForce publication = ⟨2002, 4, 10⟩ ∧ (entryIntoForce publication).weekday = 2 ∧
    ¬ inForce publication publication ∧ ¬ inForce publication ⟨2002, 4, 9⟩ ∧
    inForce publication ⟨2002, 4, 10⟩ := by
  decide +kernel

end Law.Acts.DL_82_2002.P007
