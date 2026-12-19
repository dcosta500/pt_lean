import Law.Prazos.Counting

/-!
# DL 76/2019 (electricity system, amending DL 172/2006): revocation of the small-production regime
# of DL 153/2014 (decreto art. 10 c)) and entry into force (decreto art. 12)

## Articles formalized
* decreto art. 10 c): scope of the revocation of DL 153/2014 — units producing electricity from renewable
  sources, with a single production technology, grid connection power ≤ 250 kW, selling all their energy to the
  grid (`inRevokedScope`).
* decreto art. 12: entry into force the day after publication (n.º 1, `entryIntoForce`); art. 8 in force 45 days
  after publication (n.º 2, `art8Start`); the art. 10 c) revocation takes effect four months after publication,
  DL 153/2014 being kept for renewable units up to 1 MW where not contrary to DL 76/2019 (n.º 3), and units
  already installed under DL 153/2014 being unaffected (n.º 4) (`revocationEffective`, `status153`).

## Modelling choices and readings
* Publication date 2019-06-03 (DR n.º 106/2019, Série I, from the DB header).
* "X dias após a publicação" is counted in calendar days from publication, the publication day excluded
  (`Date.addDays`); "quatro meses após a publicação" ends on the corresponding day (CC 279 c),
  `Law.Prazos.addMonths`). No move to a business day: these are dates of legal effect, not acts to perform.
* Powers are in kW (`Nat`); "1 MW" = 1000 kW.
* "No que não contrarie o presente decreto-lei" is judgement: a `Bool` input (`notContrary`).
* n.º 4 "não prejudica as unidades ... já instaladas" is read as: an installed unit keeps DL 153/2014 in full,
  irrespective of the "não contrarie" test.
* Art. 10 a) and b) are only lists of repealed provisions (Estatutos da ERSE; DL 172/2006); nothing to compute
  beyond the list itself, so they are not encoded.

## Findings
None.

## Notes (not findings)
* `revoked_scope_within_saving`: every unit within the art. 10 c) revocation (≤ 250 kW) is also within the
  saving clause of art. 12 n.º 3 ("até 1 MW"). Read literally, after the four months DL 153/2014 still applies to
  such units "no que não contrarie o presente decreto-lei", so the revocation removes only the provisions that
  conflict with the new regime (`revocation_bites_only_on_conflict`). The two clauses are coherent under that
  reading, but the 250 kW threshold of art. 10 c) has no independent effect after the cut-off.
* `before_cutoff_untouched`: before 2019-10-03 the revocation has no effect at all.
* Historical: per the DB, DL 172/2006 (republished in anexo III) was revoked by DL 15/2022 decreto art. 305 d).

## Left out
* Anexo III arts. 2, 4, 4-A, 5-A, 6, 9, 10, 10-B, 10-C, 11, 15, 16-A, 17-A: the 2019 republication of
  DL 172/2006 (decreto art. 11 n.º 1), superseded: triaged.
-/

namespace Law.Acts.DL_76_2019.P025
open Law Law.Date

/-- Publication date of DL 76/2019 (DR n.º 106/2019, Série I, 2019-06-03). -/
def publication : Date := ⟨2019, 6, 3⟩

/-! ## Art. 12 — dates -/

/-- Source: DL 76/2019 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DL 76/2019 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Art. 8 enters into force 45 days after
publication. -/
def art8Start : Date := publication.addDays 45

/-- Source: DL 76/2019 [decreto] art. 12 n.º 1-2 (vigor 1900-01-01). Whether article `art` of the decreto is in force
on day `d`: art. 8 from `art8Start`, every other article from `entryIntoForce`. -/
def decretoArticleInForce (art : Nat) (d : Date) : Bool :=
  if art = 8 then decide (art8Start ≤ d) else decide (entryIntoForce ≤ d)

/-- Source: DL 76/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The revocation of art. 10 c) takes effect four
months after publication. -/
def revocationEffective : Date := Law.Prazos.addMonths publication 4

/-! ## Art. 10 c) and art. 12 n.os 3-4 — what is left of DL 153/2014 -/

/-- A small production unit, as relevant to art. 10 c) and art. 12 n.os 3-4. -/
structure Unit where
  /-- Produces from renewable energy sources. -/
  renewable : Bool
  /-- Based on a single production technology. -/
  singleTechnology : Bool
  /-- Grid connection power, in kW. -/
  connectionKW : Nat
  /-- Sells all of its energy to the grid. -/
  totalSaleToGrid : Bool
  /-- Already installed under DL 153/2014. -/
  installedUnder153 : Bool
  deriving DecidableEq, Repr

/-- Source: DL 76/2019 [decreto] art. 10 c) (vigor 1900-01-01). The provisions of DL 153/2014 applicable to this unit
are revoked: renewable, single technology, connection power ≤ 250 kW, total sale to the grid. -/
def inRevokedScope (u : Unit) : Bool :=
  u.renewable && u.singleTechnology && decide (u.connectionKW ≤ 250) && u.totalSaleToGrid

/-- Source: DL 76/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). DL 153/2014 is kept in force for renewable units
up to 1 MW (1000 kW), in what is not contrary to DL 76/2019. -/
def savedByN3 (u : Unit) (notContrary : Bool) : Bool :=
  u.renewable && decide (u.connectionKW ≤ 1000) && notContrary

/-- Status of DL 153/2014 for a unit on a given day. -/
inductive Status where
  /-- Not affected by the revocation (outside its scope, or before it takes effect). -/
  | inForce
  /-- Unit already installed under DL 153/2014 (art. 12 n.º 4). -/
  | keptInstalled
  /-- Kept by art. 12 n.º 3, in what is not contrary to DL 76/2019. -/
  | keptNotContrary
  /-- Revoked. -/
  | revoked
  deriving DecidableEq, Repr

/-- Source: DL 76/2019 [decreto] art. 12 n.º 3-4 (vigor 1900-01-01), with [decreto] art. 10 c). Status of the
DL 153/2014 provisions for unit `u` on day `d`; `notContrary` says whether the provision at hand is not contrary
to DL 76/2019. -/
def status153 (u : Unit) (d : Date) (notContrary : Bool) : Status :=
  if !inRevokedScope u then .inForce
  else if d < revocationEffective then .inForce
  else if u.installedUnder153 then .keptInstalled
  else if savedByN3 u notContrary then .keptNotContrary
  else .revoked

/-! ## Theorems -/

/-- The three dates of art. 12: 2019-06-04, 2019-07-18 and 2019-10-03, in that order. -/
theorem art12_dates :
    entryIntoForce = ⟨2019, 6, 4⟩ ∧ art8Start = ⟨2019, 7, 18⟩ ∧ revocationEffective = ⟨2019, 10, 3⟩ ∧
    entryIntoForce < art8Start ∧ art8Start < revocationEffective := by
  decide +kernel

/-- Between entry into force and day 45, every article except art. 8 is in force. -/
theorem art8_lags (d : Date) (h1 : entryIntoForce ≤ d) (h2 : d < art8Start) (a : Nat) :
    decretoArticleInForce 8 d = false ∧ (a ≠ 8 → decretoArticleInForce a d = true) := by
  have hn : ¬ art8Start ≤ d := by
    show ¬ art8Start.key ≤ d.key
    have : d.key < art8Start.key := h2
    omega
  refine ⟨by simp [decretoArticleInForce, hn], fun ha => by simp [decretoArticleInForce, ha, h1]⟩

/-- Every unit in the revoked scope (≤ 250 kW) is also within the saving clause scope (≤ 1 MW renewable). -/
theorem revoked_scope_within_saving (u : Unit) (h : inRevokedScope u = true) :
    savedByN3 u true = true := by
  simp only [inRevokedScope, savedByN3, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨⟨h.1.1.1, by omega⟩, trivial⟩

/-- Before the cut-off, the revocation has no effect. -/
theorem before_cutoff_untouched (u : Unit) (d : Date) (c : Bool) (h : d < revocationEffective) :
    status153 u d c = .inForce := by
  unfold status153
  split <;> simp_all

/-- After the cut-off, a non-installed unit in scope loses a provision of DL 153/2014 exactly when that
provision is contrary to DL 76/2019. -/
theorem revocation_bites_only_on_conflict (u : Unit) (d : Date) (c : Bool)
    (hs : inRevokedScope u = true) (hd : revocationEffective ≤ d) (hi : u.installedUnder153 = false) :
    status153 u d c = (if c then .keptNotContrary else .revoked) := by
  have hnd : ¬ d < revocationEffective := by
    show ¬ d.key < revocationEffective.key
    have : revocationEffective.key ≤ d.key := hd
    omega
  have hsave : savedByN3 u c = c := by
    have := revoked_scope_within_saving u hs
    cases c <;> simp_all [savedByN3]
  cases c <;> simp [status153, hs, hnd, hi, hsave]

/-- Units outside the art. 10 c) scope (e.g. above 250 kW, or partial sale) are never affected. -/
theorem outside_scope_untouched (u : Unit) (d : Date) (c : Bool) (h : inRevokedScope u = false) :
    status153 u d c = .inForce := by
  simp [status153, h]

end Law.Acts.DL_76_2019.P025
