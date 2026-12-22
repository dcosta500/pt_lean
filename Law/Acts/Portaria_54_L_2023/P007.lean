import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-L/2023 (Regulamento dos pedidos de ajuda e de pagamento ao IFAP), batch 007

## Articles formalized (all from the [anexo] Regulamento)
* art. 4 — parcel identification in the iSIP: validity of exploitation titles for aid (n.ºs 6–7),
  written justification for deletions (n.º 5), cadastral data prevailing (n.º 9), 10 business-day
  update deadline (n.º 11).
* art. 10 — publication of payments kept available for two years (n.º 1).
* art. 16 — baldios: grazing species (n.º 1), comparte eligibility (n.º 2), 0,2 CN/ha stocking
  floor (n.º 4 a)) computed over the own herd in the area, equids only 'Burro de Miranda' and
  'Garrana' (n.ºs 6–7).
* art. 20 — undeclared surface: reduction triggered only above 3 % of the total surface (n.º 4),
  base of the reduction (n.º 3).
* art. 23 — late PU: 1 % per business day, inadmissible beyond the IFAP date, force majeure.
* art. 25 — 15 business days to communicate force majeure, from the occurrence or (exceptionally)
  from the date the beneficiary could act.
* art. 31 — annual form unless applied in the previous PU (n.º 1); 3 % reduction (n.º 3).
* art. 32 — 10 / 15 business-day deadlines for livestock changes.
* art. 34 — national reconversion when the permanent-grassland ratio falls by more than 5 %;
  notification by 31 December; deadline not after the next PU date.
* art. 35 — new permanent grassland must remain so for 5 years.
* art. 37 — prior notice ≤ 14 calendar days (≤ 2 business days for 'animal' aid unless justified);
  refusal when the check is impossible for reasons imputable to the beneficiary.
* art. 40 — 20 %–25 % of the control population selected at random; inadmissible requests excluded.

## Modelling choices
* Business days ("dias úteis") use `Law.Prazos.Cal.biz` (Mon–Fri, not a holiday) and are counted
  with `addC`, start day excluded; the calendar is a parameter (`pt` is the national one).
* Rates are milli-percent (`Rate`), surfaces and livestock units are in thousandths (milli-ha,
  milli-CN). The CN coefficient per animal is not in the article: it is a parameter.
* Judgment calls ("devidamente justificados", "objetivo não fique comprometido", force majeure
  recognised by IFAP) are `Bool` inputs.
* art. 23: the text does not cap the reduction; we floor the payable amount at 0 (more than 100
  business days late). The IFAP late-period end date is a parameter.
* art. 34 n.º 1 "decréscimo … superior a 5 % relativamente ao valor da proporção de referência"
  is read as a relative fall (`reconversionRel`); the percentage-point reading
  (`reconversionPts`) is also given and `art34_readings_differ` shows they differ.

## Findings
* `art20_reference_finds_no_alinea`: art. 20 n.º 3 applies the reduction to the «montantes totais
  dos apoios previstos no n.º 2 do artigo 19.º com exceção do apoio previsto na alínea h)», but
  art. 19 n.º 2 is «(Revogado.)» in the version in force from 2026-01-01 (art. 20 is the 2023-10-14
  version). The reference is to a revoked number. The reduction itself stays: art. 20 n.º 4 still
  says «A redução é aplicada quando a superfície não declarada seja superior a 3 %». No provision
  was found that redirects the reference. Art. 19 n.º 1 now leaves the interventions of the PU to
  be defined «anualmente por deliberação do conselho diretivo do IFAP, I. P.», and art. 31 n.º 3,
  amended in the same 2026 revision, uses the «apoios das intervenções incluídas no PU».

## Notes (not findings)
* `art20_vs_art31`: with the reference of art. 20 n.º 3 taken to the letter, the two bases differ.
  They are not two sanctions for the same omission: art. 31 is only for the requests on animals.
* The anexo with the reduction scale (art. 20 n.º 4, art. 31 n.º 3) is "(ver documento original)"
  in the DB: only the 3 % trigger of art. 20 and the flat 3 % of art. 31 n.º 3 are encoded.
  `art20_art31_threshold_gap`: art. 20 has a 3 % de minimis threshold and art. 31 n.º 3 none,
  so omitting 1 % of the surface costs nothing under art. 20 and 3 % under art. 31 — they apply to
  different beneficiaries (art. 31: animal-only applicants filing the next PU), and the missing
  anexo may reconcile them.
* art. 40 n.º 2 a) puts art. 21, 28, 29 of Reg. 2021/2115 in the random population, but b)'s
  risk-based list omits them; organisational, not encoded beyond the 20–25 % bound.
* art. 16 n.º 3 a)–b) and n.º 5, art. 37 n.º 3 and art. 40 n.ºs 4–6 are revoked.

## Left out
Purely procedural paragraphs (iSIP procedures, IFAP Mobile, documents made available, IFAP / ED
verification competences, art. 37 n.ºs 7–8, art. 40 n.º 3, art. 10 n.ºs 2–3).
-/

namespace Law.Acts.Portaria_54_L_2023.P007

open Law Law.Prazos

/-! ## Art. 4 — parcel identification -/

/-- How an exploitation title is signed. -/
inductive Signature
  | recognised      -- assinaturas reconhecidas
  | citizenCard     -- assinado digitalmente com cartão de cidadão
  | mobileKey       -- chave móvel digital
  | plain
  deriving DecidableEq, Repr

/-- An exploitation title (lease, etc.) supporting a reference parcel. -/
structure Title where
  start : Date
  stop : Date
  sig : Signature

/-- Source: Portaria 54-L/2023 [anexo] art. 4 n.º 6 (vigor 2026-01-01). For aid, titles must last
more than six months and carry recognised signatures or a CC / CMD digital signature. -/
def titleValidForAid (t : Title) : Bool :=
  decide (addMonths t.start 6 < t.stop) && t.sig != .plain

/-- Source: Portaria 54-L/2023 [anexo] art. 4 n.º 7 (vigor 2026-01-01). When commitments are
attached, the title must also cover the commitment / contract period (ending at `commitEnd`). -/
def titleValidWithCommitment (t : Title) (commitEnd : Option Date) : Bool :=
  titleValidForAid t && match commitEnd with
    | none => true
    | some e => decide (e ≤ t.stop)

/-- Source: Portaria 54-L/2023 [anexo] art. 4 n.º 5 (vigor 2026-01-01). A deletion of a reference
parcel on the beneficiary's own initiative requires a written justification. -/
def deletionAllowed (ownInitiative writtenJustification : Bool) : Bool :=
  !ownInitiative || writtenJustification

/-- Source: Portaria 54-L/2023 [anexo] art. 4 n.º 9 (vigor 2026-01-01). Cadastral information,
when available, prevails over the declarative delimitation on an orthophoto map. -/
def delimitation {α : Type} (cadastral : Option α) (declarative : α) : α :=
  cadastral.getD declarative

/-- Source: Portaria 54-L/2023 [anexo] art. 4 n.º 11 (vigor 2026-01-01). iSIP updates must be made
within 10 business days from the occurrence (`occ` as `Date.toDays`). -/
def isipUpdateDeadline (C : Cal) (occ : Nat) : Nat := addC C.biz occ 10

/-- A title of exactly six months never qualifies ("superior a seis meses"). -/
theorem six_months_title_invalid (s : Date) (g : Signature) :
    titleValidForAid ⟨s, addMonths s 6, g⟩ = false := by
  unfold titleValidForAid
  have : ¬ (addMonths s 6 < addMonths s 6) := Nat.lt_irrefl _
  simp [this]

/-! ## Art. 10 — publication of payments -/

/-- Source: Portaria 54-L/2023 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Payment information stays
available on the IFAP portal for two years from its initial publication. -/
def paymentInfoAvailable (published d : Date) : Bool :=
  decide (published ≤ d) && decide (d ≤ addMonths published 24)

/-! ## Art. 16 — baldios -/

inductive Breed | burroMiranda | garrana | other
  deriving DecidableEq, Repr

inductive Species
  | bovine | caprine | ovine
  | equine (b : Breed)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 54-L/2023 [anexo] art. 16 n.º 1 (vigor 2026-02-19). Baldio areas count for
aid as traditional communal grazing by bovine, caprine, ovine and equine animals. -/
def grazingSpecies : Species → Bool
  | .bovine | .caprine | .ovine | .equine _ => true
  | .other => false

/-- Comparte situation relative to a baldio. -/
structure Comparte where
  markInArea : Bool            -- marca de exploração nos concelhos ou limítrofes
  associatedToBaldioMark : Bool
  residentInArea : Bool

/-- Source: Portaria 54-L/2023 [anexo] art. 16 n.º 2 a)-b) (vigor 2026-02-19). Local-practice
grazing subparcels are eligible for a comparte with a mark in the area, or associated to the
baldio's mark and resident in the area. -/
def subparcelEligible (c : Comparte) : Bool :=
  c.markInArea || (c.associatedToBaldioMark && c.residentInArea)

/-- An animal of the beneficiary's own herd. -/
structure Animal where
  sp : Species
  markInArea : Bool   -- held in a mark located in the concelhos or limítrofes of the baldio

/-- Source: Portaria 54-L/2023 [anexo] art. 16 n.ºs 6-7 (vigor 2026-02-19). Animals counted for
the stocking rate: own bovines, ovines, caprines and equids (only 'Burro de Miranda' and
'Garrana') held in marks in the area. -/
def countsForStocking (a : Animal) : Bool :=
  a.markInArea && match a.sp with
    | .bovine | .ovine | .caprine => true
    | .equine .burroMiranda | .equine .garrana => true
    | _ => false

/-- Livestock units (milli-CN) of a herd; `cn` (coefficient per animal) is a parameter. -/
def herdMilliCN (cn : Species → Nat) (herd : List Animal) : Nat :=
  ((herd.filter countsForStocking).map (fun a => cn a.sp)).foldr (· + ·) 0

/-- Source: Portaria 54-L/2023 [anexo] art. 16 n.º 4 a) (vigor 2026-02-19). Permanent grassland
(local practice) is not eligible when stocking is below 0,2 CN/ha: with `milliCN` and `milliHa`,
eligible iff `milliCN ≥ 0.2 · milliHa`, i.e. `5 · milliCN ≥ milliHa`. -/
def stockingEligible (milliCN milliHa : Nat) : Bool := decide (milliHa ≤ 5 * milliCN)

/-- Source: Portaria 54-L/2023 [anexo] art. 16 n.º 4 b) (vigor 2026-02-19). The SNIRA list of
compartes must be updated by the start date of the PU period. -/
def compartesListOnTime (updated puStart : Date) : Bool := decide (updated ≤ puStart)

/-- Exactly 0,2 CN/ha is eligible ("inferior a 0,2" excludes only lower stocking). -/
theorem stocking_boundary (h : Nat) : stockingEligible h (5 * h) = true := by
  simp [stockingEligible]

/-- A non-autochthonous equid adds nothing to the stocking rate. -/
theorem other_equid_ignored (cn : Species → Nat) (herd : List Animal) (m : Bool) :
    herdMilliCN cn (⟨.equine .other, m⟩ :: herd) = herdMilliCN cn herd := by
  simp [herdMilliCN, List.filter, countsForStocking]

/-- Adding animals never makes the area ineligible. -/
theorem stocking_mono (c c' h : Nat) (hc : c ≤ c') (e : stockingEligible c h = true) :
    stockingEligible c' h = true := by
  simp [stockingEligible] at *; omega

/-! ## Art. 20 — undeclared surface -/

/-- Source: Portaria 54-L/2023 [anexo] art. 20 n.º 4 (vigor 2023-10-14). The reduction applies only
when the undeclared surface exceeds 3 % of the total surface of the holding. -/
def art20Triggered (undeclared total : Nat) : Bool := decide (3 * total < 100 * undeclared)

/-- An aid amount, tagged with its alínea in art. 19 n.º 2 (if any) and whether it is in the PU. -/
structure Aid where
  amount : Cents
  art19n2 : Option Char
  inPU : Bool

/-- Alíneas of art. 19 n.º 2 in force. Source: Portaria 54-L/2023 [anexo] art. 19 n.º 2
(vigor 2026-01-01) "(Revogado.)" — no alínea remains. -/
def art19n2InForce (_ : Char) : Bool := false

/-- Source: Portaria 54-L/2023 [anexo] art. 20 n.º 3 (vigor 2023-10-14). Literal base of the
reduction: aids "previstos no n.º 2 do artigo 19.º com exceção do apoio previsto na alínea h)". -/
def art20Base (aids : List Aid) : Cents :=
  (aids.map fun a => match a.art19n2 with
    | some c => if art19n2InForce c && c != 'h' then a.amount else 0
    | none => 0).foldr (· + ·) 0

/-- Source: Portaria 54-L/2023 [anexo] art. 31 n.º 3 (vigor 2026-01-01). Base of the art. 31
reduction: all PU interventions except the afforestation premium (Reg. 2328/91, 2080/92). -/
def art31Base (aids : List Aid) (afforestation : Aid → Bool) : Cents :=
  (aids.map fun a => if a.inPU && !afforestation a then a.amount else 0).foldr (· + ·) 0

/-- Source: Portaria 54-L/2023 [anexo] art. 31 n.º 3 (vigor 2026-01-01). A flat 3 % reduction
(3000 milli-percent) when not all parcels are declared in the next PU. -/
def art31Rate (allDeclared : Bool) : Rate := if allDeclared then 0 else 3000

/-- Source: Portaria 54-L/2023 [anexo] art. 31 n.ºs 1-2 (vigor 2026-01-01). The annual form is
needed unless the beneficiary applied in the previous year's PU; parcels held must be declared in
the next PU. -/
def art31FormRequired (appliedInPrevPU : Bool) : Bool := !appliedInPrevPU

/-- Finding: art. 19 n.º 2 is revoked, so the reference of art. 20 n.º 3 finds no alínea and the
base computed from it is zero. It shows the error in the reference, not that no reduction applies.
-/
theorem art20_reference_finds_no_alinea (aids : List Aid) : art20Base aids = 0 := by
  induction aids with
  | nil => rfl
  | cons a t ih =>
    simp only [art20Base, List.map, List.foldr] at *
    rw [ih]; cases a.art19n2 <;> simp [art19n2InForce]

/-- The art. 31 base, for the requests on animals, does not go through art. 19 n.º 2. -/
theorem art20_vs_art31 :
    art20Base [⟨100000, some 'a', true⟩] = 0 ∧
    art31Base [⟨100000, some 'a', true⟩] (fun _ => false) = 100000 := by decide

/-- Art. 20 has a 3 % de minimis threshold, art. 31 n.º 3 none (1 % undeclared). -/
theorem art20_art31_threshold_gap :
    art20Triggered 1 100 = false ∧ art31Rate false = 3000 := by decide

/-- Exactly 3 % undeclared never triggers art. 20. -/
theorem art20_three_percent (t : Nat) : art20Triggered (3 * t) (100 * t) = false := by
  simp [art20Triggered]; omega

/-! ## Art. 23 — late PU -/

/-- Business days in `(a, b]` under calendar `C`. -/
def bizBetween (C : Cal) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter fun i => C.biz (a + 1 + i)).length

/-- Source: Portaria 54-L/2023 [anexo] art. 23 n.ºs 1-2 (vigor 1900-01-01). Payable amount of a PU
submitted on day `sub` after the deadline `dl` (days as `Date.toDays`): 1 % less per business day
late, nothing beyond the IFAP-fixed date `ifapEnd`; no reduction in force majeure / exceptional
circumstances. Floored at 0 (the text sets no cap). -/
def latePayable (C : Cal) (forceMajeure : Bool) (entitled : Nat) (dl ifapEnd sub : Nat) : Nat :=
  if sub ≤ dl || forceMajeure then entitled
  else if ifapEnd < sub then 0
  else entitled * (100 - min 100 (bizBetween C dl sub)) / 100

/-- One business day late costs 1 %, whatever the calendar. -/
theorem late_one_day (C : Cal) (e dl fin : Nat) (h : C.biz (dl + 1) = true) (hf : dl + 1 ≤ fin) :
    latePayable C false e dl fin (dl + 1) = e * 99 / 100 := by
  have : bizBetween C dl (dl + 1) = 1 := by simp [bizBetween, h]
  have h1 : ¬ (dl + 1 ≤ dl) := by omega
  have h2 : ¬ (fin < dl + 1) := by omega
  simp [latePayable, this, h1, h2]

/-- Past the IFAP date nothing is paid, while the last admissible day may still pay most. -/
theorem late_cliff (C : Cal) (e dl fin : Nat) (h : dl < fin) :
    latePayable C false e dl fin (fin + 1) = 0 := by
  simp [latePayable]; omega

/-! ## Art. 25 — force majeure communication -/

/-- Source: Portaria 54-L/2023 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Written communication within
15 business days from the occurrence or, exceptionally, from the date the beneficiary could act. -/
def fmDeadline (C : Cal) (occ able : Nat) (exceptional : Bool) : Nat :=
  addC C.biz (if exceptional then max occ able else occ) 15

/-- The exceptional start never shortens the period. -/
theorem fm_exceptional_ge (C : Cal) (occ able : Nat) :
    fmDeadline C occ able false ≤ fmDeadline C occ able true := by
  simp only [fmDeadline]; exact addC_mono_s _ (Nat.le_max_left _ _) _

/-! ## Art. 32 — livestock changes -/

inductive Change | number | substitution
  deriving DecidableEq

/-- Source: Portaria 54-L/2023 [anexo] art. 32 a)-c) (vigor 1900-01-01). Deadline (if any, here)
for communicating a change during the retention period: bovines, ovines, caprines go to SNIRA
under art. 2 (`none`); other species 10 business days; substitutions 15 business days. -/
def changeDeadline (C : Cal) (sp : Species) (ch : Change) (occ : Nat) : Option Nat :=
  match ch, sp with
  | .substitution, _ => some (addC C.biz occ 15)
  | .number, .bovine | .number, .ovine | .number, .caprine => none
  | .number, _ => some (addC C.biz occ 10)

/-! ## Art. 34–35 — permanent grassland -/

/-- Source: Portaria 54-L/2023 [anexo] art. 34 n.º 1 (vigor 1900-01-01). National reconversion when
the annual ratio falls more than 5 % relative to the reference ratio (ratios in milli-percent). -/
def reconversionRel (ref annual : Nat) : Bool := decide (5 * ref < 100 * (ref - annual))

/-- Alternative reading of art. 34 n.º 1: a fall of more than 5 percentage points. -/
def reconversionPts (ref annual : Nat) : Bool := decide (5000 < ref - annual)

/-- With a 40 % reference and 37 % annual ratio, the readings disagree. -/
theorem art34_readings_differ :
    reconversionRel 40000 37000 = true ∧ reconversionPts 40000 37000 = false := by decide

/-- Source: Portaria 54-L/2023 [anexo] art. 34 n.ºs 2-3 (vigor 1900-01-01). Notification of a
reconversion obligation by 31 December of year `y`; the deadline set for sensitive grassland must
not be after the next PU date. -/
def reconversionNoticeOnTime (y : Nat) (notified : Date) : Bool := decide (notified ≤ ⟨y, 12, 31⟩)
def sensitiveDeadlineOk (deadline nextPU : Date) : Bool := decide (deadline ≤ nextPU)

/-- Source: Portaria 54-L/2023 [anexo] art. 35 (vigor 1900-01-01). New permanent grassland must
remain so during the 5 years following the fact that gave rise to it. -/
def mustRemainGrassland (origin d : Date) : Bool :=
  decide (origin < d) && decide (d ≤ addMonths origin 60)

/-! ## Art. 37 — on-the-spot checks -/

/-- Source: Portaria 54-L/2023 [anexo] art. 37 n.ºs 1-2 (vigor 2026-01-01). Prior notice: only if
the purpose is not compromised; at most 14 calendar days, or 2 business days for 'animal' aid
unless duly justified. `notice` and `check` are `Date.toDays`. -/
def noticeOk (C : Cal) (animal justified purposeSafe : Bool) (notice check : Nat) : Bool :=
  purposeSafe && decide (notice ≤ check) && decide (check - notice ≤ 14) &&
    (!animal || justified || decide (bizBetween C notice check ≤ 2))

/-- Source: Portaria 54-L/2023 [anexo] art. 37 n.ºs 4-6 (vigor 2026-01-01). Requests are refused
(or recovered) when the check is impossible for reasons imputable to the beneficiary, save force
majeure; no check is needed when eligibility is 100 % verifiable administratively or by SVS. Under
condicionalidade (n.º 6) the refusal covers all requests. -/
def requestRefused (fullyAdminVerifiable checkImpossible imputable forceMajeure : Bool) : Bool :=
  !fullyAdminVerifiable && checkImpossible && imputable && !forceMajeure

/-! ## Art. 40 — control sample -/

/-- Source: Portaria 54-L/2023 [anexo] art. 40 n.ºs 1-2 a) (vigor 2026-01-01). Inadmissible
requests are not in the control population; between 20 % and 25 % of it is selected at random. -/
def inPopulation (inadmissible : Bool) : Bool := !inadmissible
def randomShareOk (random population : Nat) : Bool :=
  decide (20 * population ≤ 100 * random) && decide (100 * random ≤ 25 * population)

/-- For a population of 3, no integer random sample satisfies 20–25 %. -/
theorem random_share_small (r : Nat) : randomShareOk r 3 = false := by
  simp [randomShareOk]; omega

end Law.Acts.Portaria_54_L_2023.P007
