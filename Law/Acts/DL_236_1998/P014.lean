import Law.Common
import Law.Prazos.Counting

/-!
# DL 236/1998 (qualidade da água) — batch 014

## Validity
Art. 77 n.º 1 punishes only the breach of art. 22 n.ºs 1, 6 and 7. DL 243/2001 art. 24 revoked
section III of chapter II (arts. 20 to 31), and art. 22 with it, from 2003-12-25 (its art. 25 n.º
1). Since then the coima of art. 77 has no duty to apply to. The DB still prints art. 77 as in
force. This module formalizes it as it stood before.

## Articles formalized
68, 71, 74, 77, 78, 80.

* art. 68 (contratos de promoção ambiental): the three-month adhesion window counted from signature (n.º 4), the
  stricter-than-current discharge norm of the contract (n.º 3), the floor imposed on renewals of non-adherent firms
  (n.º 10), exclusion after an unremedied notified breach (n.ºs 7–8), publication within 15 days (n.º 11).
* art. 71: the annual technical report, due nine months after the period it covers, and made public.
* art. 74: opinions due in 15 days; a missing opinion does not block the decision after that period.
* art. 77: coima frame in escudos (50 000$00 – 750 000$00, maximum 9 000 000$00 for a pessoa colectiva), negligence
  punishable, proceeds split 60 % State / 40 % applying entity.
* art. 78 (contratos de adaptação ambiental): as art. 68, plus the eligibility condition of n.º 4 (already operating, or
  already holding the water-domain licence, at entry into force), the no-weaker-than-current-licence floor on renewals
  (n.º 3) and the collective-treatment carve-out (n.º 9).
* art. 80: classification and inventory of irrigation waters due three years after publication (1998-08-01).

## Modelling choices and readings
* Emission limit values (VLE) are modelled per parameter as `Nat → Nat` (parameter index ↦ limit, in the unit fixed by
  the licence); a lower limit is "more demanding". "Não ... menos exigentes" = pointwise `≤`.
* Months are counted by CC 279 c) via `Law.Prazos.addMonths`. The 15-day periods (art. 68/78 n.º 11) are plain
  calendar days after the start day (`Date.addDays`); art. 74 takes the elapsed days counted under the applicable regime
  as an input, since the article does not choose the counting rule.
* The entry-into-force date of the decree (art. 78 n.º 4) is a parameter; the publication date 1998-08-01 is the date of
  the Diário da República shown in the DB header.
* Judgement calls are `Bool` inputs: DRA recognition of "tempo útil" (art. 78 n.º 9), the "decisão fundamentada" of the
  director-general (art. 68/78 n.º 8).
* Amounts in art. 77 stay in escudos as written; the DB text gives no euro conversion.

## Findings
None.

## Notes (not findings)
* Art. 68 n.º 4 runs the adhesion window from signature, while n.º 11 allows publication up to 15 days after
  celebration, so the publicly known window can be shorter than three months (`art68_window_after_publication`, e.g.
  75 days for a contract signed 1 Jan 2025 and published on day 15). A design choice, not an inconsistency.
* Art. 77 n.º 1 says "artigos 86.º e seguintes do Decreto-Lei n.º 46/94"; not read here (no fact about it is stated).
* Art. 80 is a spent deadline (2001-08-01); formalized as written.
* Art. 78 has no counterpart of art. 68 n.º 10 (floor for non-adherents); nothing in the batch text extends it.

## Left out
Nothing is triaged.
-/

namespace Law.Acts.DL_236_1998.P014

open Law Law.Date

/-- Emission limit values per parameter; lower = more demanding. -/
abbrev VLE := Nat → Nat

/-- `a` is not less demanding than `b`: every limit of `a` is at most that of `b`. -/
def NotLaxer (a b : VLE) : Prop := ∀ p, a p ≤ b p

/-! ## Art. 68 — contratos de promoção ambiental -/

/-- Source: DL 236/1998 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Express adhesion within three months of the
signature. -/
def art68AdhesionTimely (signed adhered : Date) : Bool :=
  decide (signed ≤ adhered) && decide (adhered ≤ Law.Prazos.addMonths signed 3)

/-- Source: DL 236/1998 [decreto] art. 68 n.ºs 3, 4 (vigor 1900-01-01). The contract terms can be applied, on renewal of
the discharge licence, to an installation only if its firm expressly adhered in time. -/
def art68TermsApply (renewal expressAdhesion : Bool) (signed adhered : Date) : Bool :=
  renewal && expressAdhesion && art68AdhesionTimely signed adhered

/-- Source: DL 236/1998 [decreto] art. 68 n.º 3 (vigor 1900-01-01). The contract norm must be more demanding than the
norm in force for the sector: not laxer anywhere and strictly stricter somewhere. -/
def art68NormValid (contract inForce : VLE) : Prop :=
  NotLaxer contract inForce ∧ ∃ p, contract p < inForce p

/-- Source: DL 236/1998 [decreto] art. 68 n.º 10 (vigor 1900-01-01). On renewal of the licence of a non-adherent firm
of the sector, the licensing entity may not fix conditions less demanding than those of the contract. -/
def art68NonAdherentRenewalOk (licence contract : VLE) : Prop := NotLaxer licence contract

/-- Source: DL 236/1998 [decreto] art. 68 n.ºs 7, 8 (vigor 1900-01-01). Exclusion from the contract is possible when,
during the contract, a breach was notified with a correction period and the installation is still in breach after it,
by reasoned decision of the director-general. `today` and `correctionEnd` are day numbers. -/
def art68ExclusionPossible (duringContract notified stillInBreach reasonedDecision : Bool)
    (correctionEnd today : Nat) : Bool :=
  duringContract && notified && decide (correctionEnd < today) && stillInBreach && reasonedDecision

/-- Source: DL 236/1998 [decreto] art. 68 n.º 11 (vigor 1900-01-01). Publication of the contract in two national
newspapers within the 15 days after its celebration. -/
def art68PublicationTimely (celebrated published : Date) (newspapers : Nat) : Bool :=
  decide (celebrated.toDays ≤ published.toDays) && decide (published.toDays ≤ celebrated.toDays + 15) &&
    decide (2 ≤ newspapers)

/-- Non-adherents are bound to the contract norm on renewal, so (n.º 3) they are strictly stricter than the sector
norm in force somewhere — the contract floor bites on everyone in the sector. -/
theorem art68_nonadherent_stricter_than_inForce (licence contract inForce : VLE)
    (hn : art68NormValid contract inForce) (hl : art68NonAdherentRenewalOk licence contract) :
    NotLaxer licence inForce ∧ ∃ p, licence p < inForce p := by
  obtain ⟨h1, p, hp⟩ := hn
  exact ⟨fun q => Nat.le_trans (hl q) (h1 q), p, Nat.lt_of_le_of_lt (hl p) hp⟩

/-- Adhesion after the three-month window makes the contract terms inapplicable, whatever else holds. -/
theorem art68_late_adhesion (renewal ea : Bool) (signed adhered : Date)
    (h : Law.Prazos.addMonths signed 3 < adhered) : art68TermsApply renewal ea signed adhered = false := by
  have : ¬ (adhered ≤ Law.Prazos.addMonths signed 3) := by
    intro h'; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [art68TermsApply, art68AdhesionTimely, this]

/-- Note: with publication on the last allowed day, the window known to the public is shorter than three months
(here 75 days for a contract signed 2025-01-01). -/
theorem art68_window_after_publication :
    let s : Date := ⟨2025, 1, 1⟩
    let pub := s.addDays 15
    art68PublicationTimely s pub 2 = true ∧ (Law.Prazos.addMonths s 3).toDays - pub.toDays = 75 := by
  decide

/-- No exclusion before the correction period ends (n.º 7 precedes n.º 8). -/
theorem art68_no_early_exclusion (a b c d : Bool) (e t : Nat) (h : t ≤ e) :
    art68ExclusionPossible a b c d e t = false := by
  simp [art68ExclusionPossible, Nat.not_lt.mpr h]

/-! ## Art. 71 — annual report -/

/-- Source: DL 236/1998 [decreto] art. 71 n.ºs 1, 2 (vigor 1900-01-01). The annual technical report is due nine months
after the end of the period it covers, and must be made public. -/
def art71Deadline (periodEnd : Date) : Date := Law.Prazos.addMonths periodEnd 9

def art71Compliant (periodEnd delivered : Date) (madePublic : Bool) : Bool :=
  decide (delivered ≤ art71Deadline periodEnd) && madePublic

/-- For a calendar-year period, the report is due on 30 September of the following year. -/
theorem art71_calendar_year (y : Nat) : art71Deadline ⟨y, 12, 31⟩ = ⟨y + 1, 9, 30⟩ := by
  simp [art71Deadline, Law.Prazos.addMonths, daysInMonth]

/-! ## Art. 74 — opinions -/

/-- Source: DL 236/1998 [decreto] art. 74 n.º 1 (vigor 1900-01-01). Opinions are due within 15 days (elapsed days
counted under the applicable regime). -/
def art74OpinionTimely (elapsed : Nat) : Bool := decide (elapsed ≤ 15)

/-- Source: DL 236/1998 [decreto] art. 74 n.º 2 (vigor 1900-01-01). The procedure may be decided without the opinion
once the 15-day period has run out. -/
def art74MayDecide (opinionIssued : Bool) (elapsed : Nat) : Bool := opinionIssued || decide (15 < elapsed)

/-- A missing opinion never blocks the procedure beyond the 15-day period. -/
theorem art74_never_blocked (issued : Bool) (elapsed : Nat) (h : 15 < elapsed) :
    art74MayDecide issued elapsed = true := by
  simp [art74MayDecide, h]

/-! ## Art. 77 — sanctions -/

/-- Source: DL 236/1998 [decreto] art. 77 n.ºs 1, 2 (vigor 1900-01-01). Coima frame in escudos for breach of art. 22
n.ºs 1, 6, 7: minimum 50 000$00, maximum 750 000$00, raised to 9 000 000$00 for a pessoa colectiva; negligence is
punishable (no separate frame). Returns `(min, max)`. -/
def art77Frame (collective : Bool) (_negligent : Bool) : Int × Int :=
  (50000, if collective then 9000000 else 750000)

def art77InFrame (collective negligent : Bool) (amount : Int) : Bool :=
  decide ((art77Frame collective negligent).1 ≤ amount) && decide (amount ≤ (art77Frame collective negligent).2)

/-- Source: DL 236/1998 [decreto] art. 77 n.º 4 (vigor 1900-01-01). Proceeds: 60 % to the State, 40 % to the entity
applying the coima. Shares in centésimos of escudo: `(state, entity)`. -/
def art77Split (amount : Int) : Int × Int := (amount * 60, amount * 40)

theorem art77_split_total (a : Int) : (art77Split a).1 + (art77Split a).2 = a * 100 := by
  simp [art77Split]; omega

/-- The collective maximum is 12 times the individual one; the frame is never empty. -/
theorem art77_frame (c n : Bool) :
    (art77Frame c n).1 ≤ (art77Frame c n).2 ∧ (art77Frame true n).2 = 12 * (art77Frame false n).2 := by
  cases c <;> cases n <;> decide

/-! ## Art. 78 — contratos de adaptação ambiental -/

/-- Source: DL 236/1998 [decreto] art. 78 n.º 4 (vigor 1900-01-01). Terms apply only to installations of firms that
expressly adhered within three months of signature, and that were already operating or already held the water-domain
use licence at the decree's entry into force. -/
def art78TermsApply (expressAdhesion operatingAtEIF licensedAtEIF : Bool) (signed adhered : Date) : Bool :=
  expressAdhesion && art68AdhesionTimely signed adhered && (operatingAtEIF || licensedAtEIF)

/-- Source: DL 236/1998 [decreto] art. 78 n.º 3 (vigor 1900-01-01). On renewal (not on first attribution), applying the
contract may not lead to conditions less demanding than those of the licence in force. -/
def art78LicenceOk (renewal : Bool) (newLicence currentLicence : VLE) : Prop :=
  renewal = true → NotLaxer newLicence currentLicence

/-- Source: DL 236/1998 [decreto] art. 78 n.º 9 (vigor 1900-01-01). With a collective treatment solution under way,
recognised by the DRA as benefiting the installation in useful time, the firm only has to perform the part of the
adaptation plan that concerns it directly, until the collective solution is operational. `ownPart` marks the plan items
that directly concern the firm. -/
def art78ItemDue (collectiveUnderWay draRecognised collectiveOperational ownPart : Bool) : Bool :=
  if collectiveUnderWay && draRecognised && !collectiveOperational then ownPart else true

/-- Source: DL 236/1998 [decreto] art. 78 n.ºs 7, 8, 11 (vigor 1900-01-01). Exclusion and publication follow the same
rules as art. 68 n.ºs 7, 8, 11 (identical wording). -/
def art78ExclusionPossible := art68ExclusionPossible
def art78PublicationTimely := art68PublicationTimely

/-- An installation neither operating nor licensed at entry into force never gets the contract terms. -/
theorem art78_new_installations_excluded (ea : Bool) (s a : Date) :
    art78TermsApply ea false false s a = false := by
  simp [art78TermsApply]

/-- The n.º 9 relief ends as soon as the collective solution is operational. -/
theorem art78_relief_ends (u r o : Bool) : art78ItemDue u r true o = true := by
  cases u <;> cases r <;> rfl

/-! ## Art. 80 — irrigation waters -/

/-- Source: DL 236/1998 [decreto] art. 80 (vigor 1900-01-01). Classification and inventory of irrigation waters
(art. 59 n.º 1) to be concluded within three years of publication (Diário da República of 1998-08-01). -/
def art80Publication : Date := ⟨1998, 8, 1⟩
def art80Deadline : Date := Law.Prazos.addMonths art80Publication 36
def art80Timely (concluded : Date) : Bool := decide (concluded ≤ art80Deadline)

theorem art80_deadline : art80Deadline = ⟨2001, 8, 1⟩ := by decide

end Law.Acts.DL_236_1998.P014
