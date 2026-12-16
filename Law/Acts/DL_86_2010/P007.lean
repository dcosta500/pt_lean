import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames

/-!
# DL 86/2010, batch 007: inspection of plant-protection product application equipment (centros IPP)

## Articles formalized
* art. 6 (recognition of centros IPP): requirements of n.º 1 a)–b) and the n.º 3 manual; n.º 4 decision within
  30 days of the complete file "sob pena de deferimento tácito"; n.º 6 at most three years between recognitions and
  renewals; n.º 7 revocation on request or for non-compliance.
* art. 9 (proof of inspection): n.º 2 records kept five years; n.º 4 use only with a valid seal; n.º 6 a valid
  certificate proves inspection when the seal is lost or destroyed.
* art. 10 (reinspection): within 90 days of the failure (in inspection or reinspection); no use until approval.
* art. 11-A n.º 3 (SIGECIPP): data uploaded within 10 days after each inspection.
* art. 13 n.º 4 (destination of coimas): 10 % / 15 % / 15 % / 60 %.
* art. 14 (contra-ordenações): offences a)–e), g) (f) revoked); frames 250–3 700 € (natural person) and
  500–44 000 € (legal person); n.º 2 negligence and attempt halve both minimum and maximum.
* art. 18 (inspection periods): n.º 1 use only of approved equipment from 26 Nov 2016, except new equipment not yet
  due for its first inspection; n.ºs 2–3 five-year periods until 31 Dec 2019, three-year periods from 1 Jan 2020;
  n.º 4 first inspection of new equipment within five or three years of acquisition; n.º 5 five years for
  equipment not used for spraying and for manual sprayers; n.º 6 inspections up to 31 Dec 2019 keep their validity.
* art. 20 (entry into force): 90 days after publication (DR 2010-07-15, as shown in the DB header).

## Modelling choices and readings
* Days are `Date.toDays` numbers. Day periods of private obligations (arts. 10, 11-A) are counted under CC
  art. 279 (`ccEnd`, calendar parameter `C`); the art. 6 n.º 4 decision period is an administrative-procedure
  period counted under CPA art. 87 (`cpaEnd`, business days). Year periods use `addMonths` (CC 279 c)).
* Art. 20: "entra em vigor 90 dias após a sua publicação" is read as publication day + 90 (13 Oct 2010).
* Art. 18 n.ºs 2–4: the five/three-year period is selected by the date of the inspection (or of the acquisition,
  for n.º 4) relative to 31 Dec 2019. Art. 18 n.º 6 "mantêm a validade … sem prejuízo do disposto no n.º 3" has
  two readings: A (a pre-2020 inspection keeps its five years, `expiryA`, adopted) and B (from 2020 the three-year
  rule governs, so a pre-2020 inspection lapses at three years, but not before 1 Jan 2020, `expiryB`). They differ
  by up to two years (`n6_readings_differ`). Under A, and under n.º 4, a later inspection or purchase can expire
  earlier (`expiryA_not_mono`, `firstDue_cliff`): an intended transitional effect, recorded as a note.
* Art. 9 n.º 6 is "sem prejuízo do disposto no n.º 4": the lost-seal certificate proves the inspection
  (`inspectionProved`) but does not lift the seal requirement for use (`sealOk`); the other reading is `sealOkLax`,
  they differ exactly in the lost-seal case (`seal_readings_differ_iff`).
* Art. 14 amounts in cents; "consoante o agente seja pessoa singular ou colectiva" pairs the first frame with
  natural persons. Judgment inputs ("adequados", training "reconhecida") are `Bool`s.

## Notes (not findings)
* Art. 14 n.º 1 e) punishes use "em violação do disposto no n.º 5 do artigo 9.º", but art. 9 n.º 5 is
  "(Revogado.)"; the certificate rule now sits in art. 9 n.º 6. The conduct (use of non-approved equipment) remains
  punished under a), so the stale reference removes no substantive protection; e) is kept as an offence label.
* Art. 14 n.º 2 halves the frames: the negligent legal-person minimum equals the natural-person (dolo) minimum, and
  the negligent legal-person frame contains the whole natural-person frame (`neg_legal_contains_nat`). All frames lie
  within the RGCO art. 17 general maxima (`within_rgco`).
* Art. 6 n.º 6 assigns the follow-up evaluations to the DGAV while recognition is by the DGADR (n.ºs 4–5):
  organisational, not modelled. Art. 11-A n.ºs 1, 2, 4 and art. 13 n.ºs 1–3 (competences) are organisational.

## Left out
The content of the DGADR "Guia de requisitos" and of the Portaria 305/2013 models (art. 9 n.ºs 1, 3); art. 7 and
art. 8-A (cited by art. 14 b), c)) are outside the batch and only appear as offence labels.
-/

namespace Law.Acts.DL_86_2010.P007

open Law Law.Prazos

/-! ## Art. 20 — entry into force -/

/-- Publication date of DL 86/2010 (DR n.º 136/2010, Série I de 2010-07-15, DB header). -/
def publication : Date := ⟨2010, 7, 15⟩

/-- Source: DL 86/2010 [decreto] art. 20 (vigor 1900-01-01). "entra em vigor 90 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_value : entryIntoForce = ⟨2010, 10, 13⟩ := by decide +kernel

/-! ## Art. 6 — recognition of centros IPP -/

/-- Inputs of an application for recognition. -/
structure Application where
  /-- n.º 1 a): staff with training recognised by the DGADR. -/
  trainedStaff : Bool
  /-- n.º 1 b): adequate facilities, means and equipment (judgment). -/
  adequateFacilities : Bool
  /-- n.º 3: Manual do Centro IPP sent to the DGADR. -/
  manualSent : Bool

/-- Source: DL 86/2010 [decreto] art. 6 n.ºs 1, 3 (vigor 2020-09-30). Substantive requirements for recognition:
trained staff, adequate facilities, and the Manual do Centro IPP. -/
def meetsRequirements (a : Application) : Bool :=
  a.trainedStaff && a.adequateFacilities && a.manualSent

/-- Source: DL 86/2010 [decreto] art. 6 n.º 4 (vigor 2020-09-30). Decision "no prazo de 30 dias" from the day the
file is considered complete (CPA art. 87 counting, business days). -/
def decisionDeadline (C : Cal) (complete : Nat) : Nat := cpaEnd C false complete 30

/-- Source: DL 86/2010 [decreto] art. 6 n.º 4 (vigor 2020-09-30). "sob pena de deferimento tácito": on day `today`
the application is tacitly granted iff the deadline has passed and no decision was given by the deadline. -/
def tacitlyGranted (C : Cal) (complete today : Nat) (decisionDay : Option Nat) : Bool :=
  decide (decisionDeadline C complete < today) &&
    match decisionDay with
    | none => true
    | some d => decide (decisionDeadline C complete < d)

/-- Tacit recognition never arises earlier than 41 calendar days after the file is complete, for every calendar. -/
theorem tacit_not_before_41 (C : Cal) (complete today : Nat) (dd : Option Nat)
    (h : tacitlyGranted C complete today dd = true) : complete + 41 ≤ today := by
  have hf := cpa_weekend_floor C complete 30 (by decide)
  simp only [tacitlyGranted, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold decisionDeadline at h
  omega

/-- Source: DL 86/2010 [decreto] art. 6 n.º 6 (vigor 2020-09-30). "não podendo o período entre reconhecimentos e as
suas renovações exceder três anos": a renewal on `next` after the recognition/renewal on `prev` is timely. -/
def renewalTimely (prev next : Date) : Bool := decide (next ≤ addMonths prev 36)

/-- Source: DL 86/2010 [decreto] art. 6 n.º 7 (vigor 2020-09-30). Recognition may be revoked at any time on request
or on verified non-compliance with the decree-law. -/
def revocable (requestedByCentre nonCompliance : Bool) : Bool := requestedByCentre || nonCompliance

/-! ## Art. 9 — proof of inspection -/

/-- Source: DL 86/2010 [decreto] art. 9 n.º 2 (vigor 2020-09-30). The record of an inspection must still be kept on
`today` (five years from the inspection). -/
def mustKeepRecord (inspection today : Date) : Bool := decide (today ≤ addMonths inspection 60)

/-- Source: DL 86/2010 [decreto] art. 9 n.º 4 (vigor 2020-09-30). "Só é permitida a utilização … que tenham aposto o
respectivo selo válido" (adopted reading: n.º 6 does not lift this). -/
def sealOk (sealValidAffixed : Bool) : Bool := sealValidAffixed

/-- Source: DL 86/2010 [decreto] art. 9 n.º 6 (vigor 2020-09-30). "em caso de perda ou destruição do selo, a
apresentação do certificado de inspeção válido faz prova de inspeção com aprovação do equipamento". -/
def inspectionProved (sealValidAffixed sealLostOrDestroyed certValid : Bool) : Bool :=
  sealValidAffixed || (sealLostOrDestroyed && certValid)

/-- Alternative reading of art. 9 n.ºs 4/6: the certificate also replaces the seal for use. -/
def sealOkLax (sealValidAffixed sealLostOrDestroyed certValid : Bool) : Bool :=
  inspectionProved sealValidAffixed sealLostOrDestroyed certValid

theorem seal_readings_differ_iff (s l c : Bool) :
    sealOk s ≠ sealOkLax s l c ↔ (s = false ∧ l = true ∧ c = true) := by
  cases s <;> cases l <;> cases c <;> decide

/-! ## Art. 10 — reinspection -/

/-- Source: DL 86/2010 [decreto] art. 10 (vigor 1900-01-01). Last day for a reinspection: 90 days counted from the
latest failure (in inspection or reinspection), CC art. 279 counting. -/
def reinspectionDeadline (C : Cal) (lastFailure : Nat) : Nat := ccEnd C lastFailure 90

/-- Source: DL 86/2010 [decreto] art. 10 (vigor 1900-01-01). A reinspection on `day` is admissible. -/
def reinspectionAdmissible (C : Cal) (lastFailure day : Nat) : Bool :=
  decide (lastFailure < day ∧ day ≤ reinspectionDeadline C lastFailure)

/-- Each failed reinspection restarts the window: a later failure never shortens it (every calendar). -/
theorem reinspection_window_mono (C : Cal) {f f' : Nat} (h : f ≤ f') :
    reinspectionDeadline C f ≤ reinspectionDeadline C f' :=
  roll_mono _ (by unfold ccEff; simp; omega)

/-! ## Art. 11-A — SIGECIPP -/

/-- Source: DL 86/2010 [decreto] art. 11-A n.º 3 (vigor 2020-09-30). Data must be uploaded "no prazo de 10 dias após
a realização de cada inspeção" (CC art. 279 counting). -/
def uploadDeadline (C : Cal) (inspection : Nat) : Nat := ccEnd C inspection 10

/-- Source: DL 86/2010 [decreto] art. 11-A n.º 3 (vigor 2020-09-30). Upload status: `none` = never uploaded. -/
def uploadOnTime (C : Cal) (inspection : Nat) (upload : Option Nat) : Bool :=
  match upload with
  | none => false
  | some u => decide (u ≤ uploadDeadline C inspection)

/-! ## Art. 13 n.º 4 — destination of the coimas -/

inductive Recipient | autuante | instrutora | dgav | estado
  deriving DecidableEq, Repr

/-- Source: DL 86/2010 [decreto] art. 13 n.º 4 a)–d) (vigor 2020-09-30). Shares in milli-percent: 10 % autuante,
15 % instruction, 15 % DGAV, 60 % State. -/
def share : Recipient → Rate
  | .autuante => 10000 | .instrutora => 15000 | .dgav => 15000 | .estado => 60000

theorem shares_total :
    share .autuante + share .instrutora + share .dgav + share .estado = 100000 := by decide

/-- Exact allocation of a coima of `x` cents (units of 10⁻⁵ cent); it always distributes exactly the whole. -/
theorem allocation_exact (x : Cents) :
    scaled x (share .autuante) + scaled x (share .instrutora) + scaled x (share .dgav)
      + scaled x (share .estado) = x * 100000 := by
  simp only [scaled, share]; omega

/-! ## Art. 14 — contra-ordenações -/

inductive Agent | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 86/2010 [decreto] art. 14 n.º 1 a)–e), g) (vigor 2020-09-30). Offence types (f) revoked). -/
inductive Offence
  | a_useNotApprovedArt18   -- a) use of equipment not approved within the art. 18 periods
  | b_useForeignArt7        -- b) foreign equipment without approval/proof (art. 7)
  | c_inspectionArt8A       -- c) inspections not meeting art. 8-A n.ºs 4–5
  | d_recordKeepingArt9     -- d) centre fails to keep the art. 9 n.º 2 record
  | e_noCertificateArt9n5   -- e) no valid certificate shown ("n.º 5 do artigo 9.º", revoked)
  | g_sigecipp              -- g) no or late SIGECIPP upload (art. 11-A n.ºs 2–3)
  deriving DecidableEq, Repr

/-- Source: DL 86/2010 [decreto] art. 14 n.ºs 1–2 (vigor 2020-09-30). Frame (min, max) in cents: 250–3 700 €
(natural person), 500–44 000 € (legal person); negligence or attempt halves both limits. The frame is the same for
every offence type. -/
def frame (_o : Offence) (ag : Agent) (negligentOrAttempt : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match ag with
    | .singular => (25000, 370000)
    | .colectiva => (50000, 4400000)
  if negligentOrAttempt then (lo / 2, hi / 2) else (lo, hi)

theorem frames_nonempty (o : Offence) (ag : Agent) (n : Bool) : (frame o ag n).1 ≤ (frame o ag n).2 := by
  cases o <;> cases ag <;> cases n <;> decide

/-- The halving is exact (no rounding) in every case. -/
theorem halving_exact (o : Offence) (ag : Agent) :
    2 * (frame o ag true).1 = (frame o ag false).1 ∧ 2 * (frame o ag true).2 = (frame o ag false).2 := by
  cases o <;> cases ag <;> decide

/-- The negligent legal-person frame (250–22 000 €) contains the whole natural-person dolo frame (250–3 700 €). -/
theorem neg_legal_contains_nat (o : Offence) :
    (frame o .colectiva true).1 = (frame o .singular false).1 ∧
    (frame o .singular false).2 ≤ (frame o .colectiva true).2 := by cases o <;> decide

/-- All maxima lie within the RGCO art. 17 general maxima (dolo and negligence). -/
theorem within_rgco (o : Offence) :
    (frame o .singular false).2 ≤ (Law.Coimas.rgcoMaxNat : Int) ∧
    (frame o .colectiva false).2 ≤ (Law.Coimas.rgcoMaxLeg : Int) ∧
    (frame o .singular true).2 ≤ (Law.Coimas.rgcoNegMaxNat : Int) ∧
    (frame o .colectiva true).2 ≤ (Law.Coimas.rgcoNegMaxLeg : Int) := by
  simp only [frame, Law.Coimas.rgcoMaxNat, Law.Coimas.rgcoMaxLeg, Law.Coimas.rgcoNegMaxNat,
    Law.Coimas.rgcoNegMaxLeg]; decide

/-! ## Art. 18 — inspection periods -/

/-- Source: DL 86/2010 [decreto] art. 18 n.º 1 (vigor 2020-09-30). "A partir de 26 de Novembro de 2016". -/
def approvalRequiredFrom : Date := ⟨2016, 11, 26⟩

/-- Source: DL 86/2010 [decreto] art. 18 n.ºs 2, 3, 6 (vigor 2020-09-30). Last day of the five-year regime
("Até 31 de Dezembro de 2019"); the three-year regime applies "A partir de 1 de Janeiro de 2020". -/
def fiveYearRegimeEnd : Date := ⟨2019, 12, 31⟩
def threeYearRegimeStart : Date := ⟨2020, 1, 1⟩

/-- n.º 5: equipment not used for spraying, and manual sprayers, stay on five years. -/
inductive Kind | sprayer | nonSprayingOrManual
  deriving DecidableEq, Repr

/-- Source: DL 86/2010 [decreto] art. 18 n.ºs 2, 3, 5 (vigor 2020-09-30). Period in months for an inspection (or
acquisition) on `d`: 60 for n.º 5 equipment; otherwise 60 up to 31 Dec 2019 and 36 from 1 Jan 2020. -/
def periodMonths (k : Kind) (d : Date) : Nat :=
  match k with
  | .nonSprayingOrManual => 60
  | .sprayer => if d ≤ fiveYearRegimeEnd then 60 else 36

/-- Source: DL 86/2010 [decreto] art. 18 n.º 6 (vigor 2020-09-30), reading A (adopted): an approval on `d` stays
valid until `d` + its period; pre-2020 inspections "mantêm a validade" of five years. -/
def expiryA (k : Kind) (d : Date) : Date := addMonths d (periodMonths k d)

private def dmin (a b : Date) : Date := if a ≤ b then a else b
private def dmax (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 86/2010 [decreto] art. 18 n.º 6 (vigor 2020-09-30), reading B ("sem prejuízo do disposto no n.º 3"):
from 2020 the three-year rule governs; a pre-2020 sprayer inspection lapses three years after it was done, but not
before 1 Jan 2020 and not after its five years. -/
def expiryB (k : Kind) (d : Date) : Date :=
  match k with
  | .nonSprayingOrManual => addMonths d 60
  | .sprayer =>
    if d ≤ fiveYearRegimeEnd then dmin (addMonths d 60) (dmax (addMonths d 36) threeYearRegimeStart)
    else addMonths d 36

/-- The two readings of n.º 6 differ by two years for an inspection on 31 Dec 2019. -/
theorem n6_readings_differ :
    expiryA .sprayer ⟨2019, 12, 31⟩ = ⟨2024, 12, 31⟩ ∧ expiryB .sprayer ⟨2019, 12, 31⟩ = ⟨2022, 12, 31⟩ := by
  decide +kernel

/-- Under reading A a later inspection can expire earlier: 31 Dec 2019 → 31 Dec 2024, 1 Jan 2020 → 1 Jan 2023. -/
theorem expiryA_not_mono :
    (⟨2019, 12, 31⟩ : Date) < ⟨2020, 1, 1⟩ ∧ expiryA .sprayer ⟨2020, 1, 1⟩ < expiryA .sprayer ⟨2019, 12, 31⟩ := by
  decide +kernel

/-- Source: DL 86/2010 [decreto] art. 18 n.º 4 (vigor 2020-09-30). New equipment acquired from the entry into force
must have its first inspection and approval within five or three years of acquisition "em conformidade com o
disposto nos n.os 2 e 3" (period chosen by the acquisition date; n.º 5 equipment: five years). -/
def firstDue (k : Kind) (acquired : Date) : Date := addMonths acquired (periodMonths k acquired)

/-- The n.º 4 cliff: buying a day later (1 Jan 2020 instead of 31 Dec 2019) brings the first inspection forward by
two years minus a day. -/
theorem firstDue_cliff :
    firstDue .sprayer ⟨2019, 12, 31⟩ = ⟨2024, 12, 31⟩ ∧ firstDue .sprayer ⟨2020, 1, 1⟩ = ⟨2023, 1, 1⟩ := by
  decide +kernel

/-- Inspection status of an equipment on the use date. -/
structure Equipment where
  kind : Kind
  acquired : Date
  /-- Date of the latest approval in inspection or reinspection, if any. -/
  lastApproval : Option Date
  /-- Art. 10: failed in its latest inspection/reinspection and not yet approved. -/
  failedPending : Bool

/-- Source: DL 86/2010 [decreto] art. 18 n.ºs 1, 4 (vigor 2020-09-30). Compliance with the inspection periods on
`use` (reading A of n.º 6): before 26 Nov 2016 no approval needed; afterwards an approval still valid, or new
equipment (acquired from the entry into force) not yet due for its first inspection. -/
def art18Compliant (e : Equipment) (use : Date) : Bool :=
  if use < approvalRequiredFrom then true
  else match e.lastApproval with
    | some d => decide (use ≤ expiryA e.kind d)
    | none => decide (entryIntoForce ≤ e.acquired) && decide (use ≤ firstDue e.kind e.acquired)

/-- Source: DL 86/2010 [decreto] art. 10 (vigor 1900-01-01) and art. 9 n.º 4 (vigor 2020-09-30). Overall
lawfulness of use: art. 18 compliance, a valid seal, and no failed inspection pending ("não podendo ser utilizados
até à sua aprovação"). -/
def mayUse (e : Equipment) (use : Date) (sealValidAffixed : Bool) : Bool :=
  art18Compliant e use && sealOk sealValidAffixed && !e.failedPending

/-- Source: DL 86/2010 [decreto] art. 14 n.º 1 a) (vigor 2020-09-30). Offence a): use of equipment not approved in
inspection within the art. 18 periods. -/
def offenceA (e : Equipment) (use : Date) : Bool := !art18Compliant e use

/-- Equipment acquired before the entry into force and never approved commits offence a) on every use from
26 Nov 2016 (the n.º 1 exception covers only n.º 4 equipment). -/
theorem old_unapproved_always_offence (e : Equipment) (use : Date)
    (hn : e.lastApproval = none) (hold : e.acquired < entryIntoForce) (hu : approvalRequiredFrom ≤ use) :
    offenceA e use = true := by
  have h1 : ¬ use < approvalRequiredFrom := fun h => by
    change use.key < approvalRequiredFrom.key at h
    change approvalRequiredFrom.key ≤ use.key at hu; omega
  have h2 : ¬ entryIntoForce ≤ e.acquired := fun h => by
    change entryIntoForce.key ≤ e.acquired.key at h
    change e.acquired.key < entryIntoForce.key at hold; omega
  simp [offenceA, art18Compliant, h1, hn, h2]

end Law.Acts.DL_86_2010.P007
