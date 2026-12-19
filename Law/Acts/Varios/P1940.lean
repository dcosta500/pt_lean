import Law.Common
import Law.Prazos.Counting

/-!
# Varios, batch 1940: DL 102/2001 (DGAJ), DL 312/2002 (INFARMED fee), DL 307/2003 (parking card),
# DL 188/2003 (hospital management posts), DL 189/2003 (pensions for exceptional merit),
# DL 14/2003 (reporting of perks), DL 125/2003 (cinema box offices), DL 72/2004 (mineral waters)

## Articles formalized
* DL 102/2001 [decreto] art. 39 (eligibility of oficiais de justiça for director/chefe de divisão posts), art. 43
  (transition, 60-day option deadline), art. 48 (three-year project team, 70-point supplement).
* DL 312/2002 [corpo] art. 2 (monthly self-assessment, 10-year archive, coima frames).
* DL 307/2003 [decreto] art. 4 (eligibility thresholds 60 % / 95 %), art. 7 (10-year validity, revalidation),
  art. 9 (use, one-year suspension, definitive seizure on reincidência).
* DL 188/2003 [corpo] art. 20 (three-year commissions, appointment pool cascade, 30-day programme, renewal
  60 days before the end, grounds for termination), art. 24, art. 26.
* DL 189/2003 [corpo] art. 5 (eligibility per class of beneficiary), art. 6 (remuneration floor, income deduction).
* DL 14/2003 [corpo] art. 7 (annual 31 December deadline and one-off 30-day deadline).
* DL 125/2003 [corpo] art. 5 (3 / 12 months), art. 9 (daily / weekly transmission, 2.º dia útil, Friday–Thursday week),
  art. 12 (two-year archive), art. 14 (coima frames, negligence halved), art. 15 (two-year accessory sanctions),
  art. 16 (60/20/20 split of fines), art. 17 (entry into force 30 days after publication).
* DL 72/2004 [decreto] art. 5 (fluoride > 1,5 mg/l label, ozone label), art. 8 (accessory sanctions, two years),
  art. 12 (transitional dates).
* Triaged: DL 102/2001 art. 40 (organisational reclassification).

## Modelling choices and readings
* Dates use `Law.Date`; day periods are calendar days after the trigger (`Date.addDays`); months/years use
  `Law.Prazos.addMonths` (corresponding day or last day of the month). The entry-into-force dates of DL 102/2001
  and DL 14/2003 are not in the batch text, so they are parameters.
* Percentages of incapacity are `Rate` (milli-percent); fluoride is in µg/l (1,5 mg/l = 1500).
* Judgment facts ("reconhecida experiência", "notórias capacidades", "dificulte a locomoção") are `Bool` inputs.
* DL 102/2001 art. 39 n.º 1: "equiparados" is read as posts equivalent to director de serviços (6 years) or
  chefe de divisão (4 years), per "respectivamente".
* DL 102/2001 art. 48 n.º 3: "70 pontos do índice 100" is read as 70 % of the value of index 100 (parameter).
* DL 312/2002 art. 2 n.º 3: the text gives "de 2000 a 3740,98 ou até 44 891,81" according to singular / colectiva;
  the colectiva minimum is read as the same 2000 €.
* DL 125/2003 art. 9: "dia útil" is Monday–Friday and not a national holiday (`Law.Prazos.pt.biz`).
  Art. 14 n.º 2 halves both limits for negligence; amounts kept in cents (halving 3740,98-like odd cents does
  not arise here).
* DL 189/2003 art. 5 n.º 4 a): "Terem menos de 18 ou de 21 anos e estarem matriculados ... secundário" admits two
  readings: (A) under 18 unconditionally, or under 21 if enrolled in secondary education; (B) the enrolment
  condition also applies under 18. `descendantA`/`descendantB`, `descendant_readings_differ`. Alíneas a) and b) are
  read as alternatives (b) says "Independentemente da idade"). "mais de 65 anos" (n.º 5) is strict.
* DL 189/2003 art. 6 n.º 4: the floor "não podendo ... ser inferior à correspondente quota-parte do SMN" read as a
  floor on the deduction only (`deductedShare`): it never raises a share. Read literally as max(share − excess,
  SMN share) (`deductedShareLiteral`) it would raise a share that was already below the SMN share
  (`literal_floor_can_raise`). Whether such shares occur depends on DL 466/99 calculation rules not read here, so
  this is a note, not a finding.

## Notes (not findings)
* DL 307/2003 art. 7 n.º 1: when the atestado sets a reassessment date, validity ends then, even if that is more
  than 10 years away (`validity_can_exceed_ten_years`); the text sets no cap.
* DL 188/2003 art. 24 n.º 4 begins "Com prejuízo do disposto nos números anteriores", probably a slip for "Sem
  prejuízo"; it is modelled as an alternative appointment route either way.
* DL 125/2003 art. 14 n.º 1 b) punishes breach of art. 9 n.º 1, though that transmission is "automaticamente sem
  qualquer intervenção do exibidor"; harmless.
* DL 125/2003 art. 14 c): singular maximum (1500 €) is below the colectiva minimum (2000 €) (`art14_c_gap`).
* DL 72/2004 art. 12 n.º 1 (ban from 1 July 2004) and n.ºs 3–4 (annex I limits from 2006/2008) are read as covering
  different requirements; n.ºs 3–4 are the more specific rule for the annex I limits.

## Findings
None.

## Left out
Competence rules (DL 125/2003 art. 16 n.ºs 1–2, DL 312/2002 art. 2 n.ºs 5, 6, 8, DL 307/2003 art. 9 n.º 3), the
references to DL 466/99, Estatuto da Aposentação arts. 47–48 and DL 14/2003 art. 5 n.º 1 (sanctions), and
DL 125/2003 art. 5 n.ºs 2–3 (references).
-/

namespace Law.Acts.Varios.P1940

open Law

/-- Add `k` years (corresponding day or last day of the month). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-- Subtract `k` calendar days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## DL 102/2001 -/

/-- Level of the post to be filled under art. 39 n.º 1. -/
inductive PostLevel | directorServicos | chefeDivisao
  deriving DecidableEq, Repr

/-- Source: DL 102/2001 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Years in the career required after the
licenciatura: 6 for director de serviços (or equivalent), 4 for chefe de divisão (or equivalent). -/
def minYearsInCareer : PostLevel → Nat
  | .directorServicos => 6
  | .chefeDivisao => 4

/-- The two chefe de divisão posts of art. 39 n.º 2 a), b), or another post. -/
inductive N2Post | cooperacaoJudiciaria | gabineteInformacao | other
  deriving DecidableEq, Repr

structure OficialJustica where
  hasAdequateDegree : Bool
  /-- whole years in the career after obtaining the licenciatura -/
  yearsAfterDegree : Nat
  /-- category ≥ escrivão de direito or técnico de justiça principal -/
  categoryAtLeastEscrivaoDireito : Bool
  /-- "reconhecida experiência na área do cargo" (judgment) -/
  recognisedExperience : Bool

/-- Source: DL 102/2001 [decreto] art. 39 n.º 1, n.º 2 (vigor 1900-01-01). Whether an oficial de justiça may be
appointed: n.º 1 (degree and 6/4 years), or n.º 2 for the two listed chefe de divisão posts without degree. -/
def eligibleArt39 (o : OficialJustica) (lvl : PostLevel) (p : N2Post) : Bool :=
  (o.hasAdequateDegree && decide (minYearsInCareer lvl ≤ o.yearsAfterDegree)) ||
  (lvl == .chefeDivisao && p != .other && o.categoryAtLeastEscrivaoDireito && o.recognisedExperience)

/-- The n.º 2 route needs no degree. -/
theorem art39_n2_without_degree (o : OficialJustica) (h1 : o.categoryAtLeastEscrivaoDireito = true)
    (h2 : o.recognisedExperience = true) :
    eligibleArt39 o .chefeDivisao .cooperacaoJudiciaria = true := by
  simp [eligibleArt39, h1, h2]

/-- Without degree, no director de serviços post is reachable. -/
theorem art39_director_needs_degree (o : OficialJustica) (h : o.hasAdequateDegree = false) (p : N2Post) :
    eligibleArt39 o .directorServicos p = false := by
  simp [eligibleArt39, h]

/-- Source: DL 102/2001 [decreto] art. 43 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). DGSJ staff transit
automatically; staff serving in the DGAJ may opt, by request to the director-general within 60 days of entry
into force (parameter). -/
def transitions (inDGSJQuadro servingInDGAJ requested : Bool) (entryIntoForce requestDate : Date) : Bool :=
  inDGSJQuadro || (servingInDGAJ && requested && decide (requestDate ≤ entryIntoForce.addDays 60))

/-- Source: DL 102/2001 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The project team exists for three years
from its creation. -/
def teamActive (created today : Date) : Bool := decide (created ≤ today ∧ today < addYears created 3)

/-- Source: DL 102/2001 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Supplement of 70 points of index 100,
in units of 10⁻⁵ cent: 70 % of the value of index 100 (parameter). -/
def teamSupplement (valueIndex100 : Cents) : Int := scaled valueIndex100 70000

/-! ## DL 312/2002 -/

/-- Source: DL 312/2002 [corpo] art. 2 n.º 2 (vigor 2013-01-01). The month a monthly declaration refers to:
the month immediately before the payment month (year, month). -/
def declaredMonth (y m : Nat) : Nat × Nat := if m = 1 then (y - 1, 12) else (y, m - 1)

/-- Source: DL 312/2002 [corpo] art. 2 n.º 7 (vigor 2013-01-01). Documents are kept for 10 years. -/
def keepUntil (docDate : Date) : Date := addYears docDate 10

/-- Source: DL 312/2002 [corpo] art. 2 n.º 3, n.º 4 (vigor 2013-01-01). Coima frame (cents): 2000 € to
3740,98 € (pessoa singular), up to 44 891,81 € (pessoa colectiva); negligence and attempt also punishable. -/
def infarmedFrame (colectiva : Bool) : Cents × Cents :=
  if colectiva then (200000, 4489181) else (200000, 374098)

/-! ## DL 307/2003 -/

inductive DisabilityKind | motor | intellectualOrPEA | visual
  deriving DecidableEq, Repr

structure CardApplicant where
  kind : DisabilityKind
  /-- degree of incapacity, milli-percent (TNI) -/
  degree : Rate
  /-- art. 4 n.º 1 a): impairs locomotion without help or access to public transport (judgment) -/
  locomotionImpaired : Bool
  /-- art. 4 n.º 2: Forças Armadas disabled under DL 43/76 or equivalent -/
  armedForcesDL43_76 : Bool

/-- Source: DL 307/2003 [decreto] art. 4 n.º 1 a), b), c), n.º 2 (vigor 2017-10-10). Eligibility for the parking
card: motor ≥ 60 % with impaired locomotion; intellectual / PEA ≥ 60 %; visual ≥ 95 %; Forças Armadas motor ≥ 60 %. -/
def cardEligible (a : CardApplicant) : Bool :=
  match a.kind with
  | .motor => decide (60000 ≤ a.degree) && (a.locomotionImpaired || a.armedForcesDL43_76)
  | .intellectualOrPEA => decide (60000 ≤ a.degree)
  | .visual => decide (95000 ≤ a.degree)

/-- Source: DL 307/2003 [decreto] art. 7 n.º 1 (vigor 2017-02-01). Card valid for 10 years, or until the
reassessment date fixed in the atestado multiuso. -/
def cardValidUntil (issued : Date) (reassessment : Option Date) : Date :=
  match reassessment with
  | some r => r
  | none => addYears issued 10

/-- Source: DL 307/2003 [decreto] art. 7 n.º 2 (vigor 2017-02-01). Revalidation needs the atestado only when a
reassessment was determined. -/
def revalidationNeedsAtestado (reassessment : Option Date) : Bool := reassessment.isSome

theorem validity_can_exceed_ten_years :
    addYears ⟨2020, 1, 1⟩ 10 < cardValidUntil ⟨2020, 1, 1⟩ (some ⟨2035, 1, 1⟩) := by decide

/-- Outcome of misuse of the card. -/
inductive CardSanction | none | suspendedOneYear | definitiveSeizure
  deriving DecidableEq, Repr

/-- Source: DL 307/2003 [decreto] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). Use only in a vehicle actually
carrying the holder; misuse means seizure and one-year suspension; on reincidência, definitive seizure may be
ordered (discretion as input). -/
def cardSanction (carriesHolder fraudulentOrUndue reincidence definitiveOrdered : Bool) : CardSanction :=
  if carriesHolder && !fraudulentOrUndue then .none
  else if reincidence && definitiveOrdered then .definitiveSeizure
  else .suspendedOneYear

/-- Source: DL 307/2003 [decreto] art. 9 n.º 2 (vigor 1900-01-01). End of the one-year suspension. -/
def suspensionEnd (seized : Date) : Date := addYears seized 1

/-! ## DL 188/2003 -/

/-- Source: DL 188/2003 [corpo] art. 20 n.º 1, n.º 2, art. 24 n.º 1, art. 26 n.º 1 (vigor 1900-01-01). Commissions
of directors and heads of service last three years. -/
def commissionEnd (start : Date) : Date := addYears start 3

/-- Source: DL 188/2003 [corpo] art. 20 n.º 4, art. 24 n.º 2 (vigor 1900-01-01). Programme of action due within
30 days of taking office. -/
def programmeDeadline (start : Date) : Date := start.addDays 30

/-- Source: DL 188/2003 [corpo] art. 20 n.º 5, art. 24 n.º 3 (vigor 1900-01-01). Report and new programme for
renewal: until 60 days before the end of the commission. -/
def renewalDeadline (start : Date) : Date := subDays (commissionEnd start) 60

theorem renewal_after_programme_2026 :
    programmeDeadline ⟨2026, 1, 15⟩ < renewalDeadline ⟨2026, 1, 15⟩ := by decide

inductive MedicalGrade | chefeServico | assistenteGraduado | assistente | other
  deriving DecidableEq, Repr

/-- Source: DL 188/2003 [corpo] art. 20 n.º 2, n.º 3, art. 24 n.º 1 (vigor 1900-01-01). Who may be appointed
director de serviço: chefes de serviço; failing them, assistentes graduados; failing those, assistentes; always
with "notórias capacidades de organização e qualidades de chefia" (judgment). -/
def directorPoolEligible (g : MedicalGrade) (anyChefeServico anyAssistenteGraduado capable : Bool) : Bool :=
  capable &&
  match g with
  | .chefeServico => true
  | .assistenteGraduado => !anyChefeServico
  | .assistente => !anyChefeServico && !anyAssistenteGraduado
  | .other => false

/-- Source: DL 188/2003 [corpo] art. 24 n.º 4 (vigor 1900-01-01). Alternatively, other professionals may be
appointed when structure and profiles justify it (judgment). -/
def serviceDirectorEligible (g : MedicalGrade) (anyCS anyAG capable otherJustified : Bool) : Bool :=
  directorPoolEligible g anyCS anyAG capable || otherJustified

/-- Grounds for ending a commission at any time. -/
structure TerminationFacts where
  objectivesNotMet : Bool
  programmeNotPresentedOrRejected : Bool
  disciplinarySanction : Bool
  ownRequest : Bool

/-- Source: DL 188/2003 [corpo] art. 20 n.º 7 a), b), c), d), art. 24 n.º 3 (vigor 1900-01-01). The board may end
the commission on any of the four grounds. -/
def mayTerminate (t : TerminationFacts) : Bool :=
  t.objectivesNotMet || t.programmeNotPresentedOrRejected || t.disciplinarySanction || t.ownRequest

/-- Source: DL 188/2003 [corpo] art. 20 n.º 1 (vigor 1900-01-01). A department director must be a doctor eligible
as director de serviço, proposed by the director clínico. -/
def departmentDirectorEligible (g : MedicalGrade) (anyCS anyAG capable proposedByDirClinico : Bool) : Bool :=
  directorPoolEligible g anyCS anyAG capable && proposedByDirClinico

/-- Source: DL 188/2003 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Preference (where the staff establishment
allows) for professionals with organisational and management experience, legal requirements always met. -/
def headOfServicesPreferred (meetsLegalReqs experienced staffAllows : Bool) : Bool :=
  meetsLegalReqs && experienced && staffAllows

theorem assistente_only_as_last_resort (anyCS anyAG capable : Bool) (h : anyCS = true ∨ anyAG = true) :
    directorPoolEligible .assistente anyCS anyAG capable = false := by
  rcases h with h | h <;> simp [directorPoolEligible, h]

/-! ## DL 189/2003 -/

/-- Source: DL 189/2003 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Surviving spouse not judicially separated:
entitled only if living together with the deceased at the date of death. -/
def spouseEntitled (livingTogether : Bool) : Bool := livingTogether

/-- Source: DL 189/2003 [corpo] art. 5 n.º 2 a), b) (vigor 1900-01-01). Separated or divorced: entitled only if
receiving judicially fixed maintenance at death, not remarried and not in the situation of CC art. 2020. -/
def exSpouseEntitled (maintenanceFixed remarried inArt2020 : Bool) : Bool :=
  maintenanceFixed && !remarried && !inArt2020

/-- Source: DL 189/2003 [corpo] art. 5 n.º 3 (vigor 1900-01-01). CC 2020 cohabitant: only after a judgment
fixing maintenance (even provisional), and while that right lasts. -/
def cohabitantEntitled (judgmentFixingMaintenance rightSubsists : Bool) : Bool :=
  judgmentFixingMaintenance && rightSubsists

structure Descendant where
  age : Nat
  inSecondary : Bool
  inHigher : Bool
  absoluteIncapacity : Bool

/-- Source: DL 189/2003 [corpo] art. 5 n.º 4 a), b) (vigor 1900-01-01). Reading A: under 18; or under 21 in
secondary education; or under 25 in higher education; or, at any age, absolutely and permanently incapable. -/
def descendantA (d : Descendant) : Bool :=
  decide (d.age < 18) || (decide (d.age < 21) && d.inSecondary) || (decide (d.age < 25) && d.inHigher) ||
  d.absoluteIncapacity

/-- Source: DL 189/2003 [corpo] art. 5 n.º 4 a), b) (vigor 1900-01-01). Reading B: the enrolment in secondary
education is required also under 18. -/
def descendantB (d : Descendant) : Bool :=
  (decide (d.age < 21) && d.inSecondary) || (decide (d.age < 25) && d.inHigher) || d.absoluteIncapacity

theorem descendant_readings_differ (d : Descendant) :
    descendantA d ≠ descendantB d ↔ (d.age < 18 ∧ d.inSecondary = false ∧
      (d.age < 25 → d.inHigher = false) ∧ d.absoluteIncapacity = false) := by
  rcases d with ⟨a, s, h, i⟩
  by_cases h1 : a < 18 <;> by_cases h2 : a < 21 <;> by_cases h3 : a < 25 <;>
    cases s <;> cases h <;> cases i <;> simp [descendantA, descendantB, h1, h2, h3] <;> omega

/-- Source: DL 189/2003 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Person who raised the deceased and ascendants:
over 65, or absolutely and permanently incapable. -/
def ascendantEntitled (age : Nat) (absoluteIncapacity : Bool) : Bool :=
  decide (65 < age) || absoluteIncapacity

/-- Source: DL 189/2003 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Siblings: the n.º 4 conditions and orphaned of
both parents at the death (reading A of n.º 4). -/
def siblingEntitled (d : Descendant) (orphanBoth : Bool) : Bool := descendantA d && orphanBoth

/-- Source: DL 189/2003 [corpo] art. 6 n.º 2, n.º 3 (vigor 1900-01-01). Remuneration for the pension: the actual
one (EA arts. 47–48, input), not below the GNR soldier's scale-1 base pay (parameter); with no link to the State,
that minimum. -/
def pensionBase (linkedToState : Bool) (actual gnrMin : Cents) : Cents :=
  if linkedToState then max actual gnrMin else gnrMin

/-- Source: DL 189/2003 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Household income over twice the SMN: the excess
is deducted from the share, but the deduction stops at the corresponding share of the SMN (never raises it). -/
def deductedShare (share smnShare income smn : Cents) : Cents :=
  if 2 * smn < income then share - min (income - 2 * smn) (max 0 (share - smnShare)) else share

/-- Literal "max" reading of art. 6 n.º 4 (for comparison). -/
def deductedShareLiteral (share smnShare income smn : Cents) : Cents :=
  if 2 * smn < income then max (share - (income - 2 * smn)) smnShare else share

theorem deducted_le_share (share smnShare income smn : Cents) :
    deductedShare share smnShare income smn ≤ share := by
  unfold deductedShare; unfold Cents at *; split <;> omega

theorem deducted_floor (share smnShare income smn : Cents) (h : smnShare ≤ share) :
    smnShare ≤ deductedShare share smnShare income smn := by
  unfold deductedShare; unfold Cents at *; split <;> omega

theorem literal_floor_can_raise :
    deductedShareLiteral 50000 60000 300000 100000 > 50000 := by decide

/-! ## DL 14/2003 -/

/-- Source: DL 14/2003 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Annual list of perks due by 31 December. -/
def annualDeadline (year : Nat) : Date := ⟨year, 12, 31⟩

/-- Source: DL 14/2003 [corpo] art. 7 n.º 2, n.º 3 (vigor 1900-01-01). One-off list of the last four years due
within 30 days of entry into force (parameter); breach of either duty falls under art. 5 n.º 1. -/
def oneOffDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-! ## DL 125/2003 -/

/-- Source: DL 125/2003 [corpo] art. 17 (vigor 1900-01-01). Entry into force 30 days after publication
(DR of 2003-06-20). -/
def dl125EntryIntoForce : Date := (⟨2003, 6, 20⟩ : Date).addDays 30

theorem dl125_entry : dl125EntryIntoForce = ⟨2003, 7, 20⟩ := by decide

/-- Source: DL 125/2003 [corpo] art. 5 n.º 1 a), b) (vigor 1900-01-01). Box-office computerisation deadline:
3 months for cinemas already computerised at entry into force, 12 months for the others. -/
def computerisationDeadline (alreadyComputerised : Bool) : Date :=
  Law.Prazos.addMonths dl125EntryIntoForce (if alreadyComputerised then 3 else 12)

inductive Periodicity | automatic | daily | weekly
  deriving DecidableEq, Repr

/-- Source: DL 125/2003 [corpo] art. 9 n.º 1, n.º 2 a), b), n.º 3 (vigor 1900-01-01). ICAM software: automatic;
XML file: daily if 4 or more sessions a day, weekly if 3 or fewer; non-commercial: weekly. -/
def periodicity (icamSoftware commercial : Bool) (sessionsPerDay : Nat) : Periodicity :=
  if !commercial then .weekly
  else if icamSoftware then .automatic
  else if 4 ≤ sessionsPerDay then .daily else .weekly

/-- Source: DL 125/2003 [corpo] art. 9 n.º 5 (vigor 1900-01-01). The week runs Friday to Thursday: the Thursday
ending the week containing day `n` (day numbers are `Date.toDays`; weekday 3 = Thursday). -/
def weekEnd (n : Nat) : Nat := n + (3 + 7 - Law.Prazos.wd n) % 7

/-- Source: DL 125/2003 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Transmission due by the 2nd working day after
the end of the period (day number), under calendar `C`. -/
def transmissionDue (C : Law.Prazos.Cal) (p : Periodicity) (sessionDay : Nat) : Option Nat :=
  match p with
  | .automatic => none
  | .daily => some (Law.Prazos.addC C.biz sessionDay 2)
  | .weekly => some (Law.Prazos.addC C.biz (weekEnd sessionDay) 2)

/-- A weekly period with a session on Friday 2026-12-04 ends Thursday 10 December; due Monday 14 December. -/
theorem weekly_example :
    transmissionDue Law.Prazos.pt .weekly (Date.toDays ⟨2026, 12, 4⟩) =
      some (Date.toDays ⟨2026, 12, 14⟩) := by decide

/-- Source: DL 125/2003 [corpo] art. 12 (vigor 1900-01-01). Transmitted data and box-office sheets kept for two
years. -/
def archiveUntil (d : Date) : Date := addYears d 2

inductive Art14Offence | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 125/2003 [corpo] art. 14 n.º 1 a), b), c), n.º 2 (vigor 1900-01-01). Coima frame (cents) by offence
and agent; negligence halves both limits. -/
def cinemaFrame (o : Art14Offence) (colectiva negligent : Bool) : Cents × Cents :=
  let f : Cents × Cents := match o, colectiva with
    | .a, false => (75000, 300000) | .a, true => (1000000, 4000000)
    | .b, false => (37500, 187500) | .b, true => (500000, 2500000)
    | .c, false => (15000, 150000) | .c, true => (200000, 2000000)
  if negligent then (f.1 / 2, f.2 / 2) else f

theorem art14_c_gap : (cinemaFrame .c false false).2 < (cinemaFrame .c true false).1 := by decide

theorem art14_frames_ordered (col neg : Bool) :
    (cinemaFrame .c col neg).2 < (cinemaFrame .b col neg).2 ∧
    (cinemaFrame .b col neg).2 < (cinemaFrame .a col neg).2 := by
  cases col <;> cases neg <;> decide

/-- Source: DL 125/2003 [corpo] art. 15 n.º 1, n.º 2 (vigor 1900-01-01). Accessory sanctions last at most two
years from the final decision. -/
def accessoryWithinMax (finalDecision sanctionEnd : Date) : Bool :=
  decide (sanctionEnd ≤ addYears finalDecision 2)

/-- Source: DL 125/2003 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Fine proceeds: 60 % State, 20 % ICAM, 20 % IGAC
(units of 10⁻⁵ cent). -/
def finesSplit (x : Cents) : Int × Int × Int := (scaled x 60000, scaled x 20000, scaled x 20000)

theorem finesSplit_total (x : Cents) :
    (finesSplit x).1 + (finesSplit x).2.1 + (finesSplit x).2.2 = x * 100000 := by
  simp [finesSplit, scaled]; omega

/-! ## DL 72/2004 -/

/-- Source: DL 72/2004 [decreto] art. 5 n.º 1, n.º 3 (vigor 1900-01-01). Fluoride above 1,5 mg/l (µg/l > 1500)
requires the warning and the actual fluoride content on the label. -/
def fluorideWarningRequired (fluorideUgPerL : Nat) : Bool := decide (1500 < fluorideUgPerL)

/-- Source: DL 72/2004 [decreto] art. 5 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Label compliant: warning
near the sales name and actual content when fluoride > 1,5 mg/l; ozone mention when ozone-treated. -/
def labelCompliant (fluorideUgPerL : Nat) (warningNearName contentShown ozoneTreated ozoneMention : Bool) : Bool :=
  (!fluorideWarningRequired fluorideUgPerL || (warningNearName && contentShown)) &&
  (!ozoneTreated || ozoneMention)

inductive Accessory72 | lossOfObjects | interdiction | subsidyLoss | fairBan | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 72/2004 [decreto] art. 8 n.º 1, n.º 2 (vigor 1900-01-01). Maximum duration (years) of each accessory
sanction: alíneas b) to f) at most two years from res judicata; a) (loss of objects) has no duration. -/
def accessoryMaxYears : Accessory72 → Option Nat
  | .lossOfObjects => none
  | _ => some 2

/-- Source: DL 72/2004 [decreto] art. 12 n.º 1, n.º 2 (vigor 1900-01-01). Marketing allowed: conforming products,
or products packed and labelled before entry into force (until stocks run out); otherwise banned from 2004-07-01. -/
def marketingAllowed (today : Date) (conforming packedBeforeEntry : Bool) : Bool :=
  conforming || packedBeforeEntry || decide (today < ⟨2004, 7, 1⟩)

/-- Source: DL 72/2004 [decreto] art. 12 n.º 3, n.º 4 (vigor 1900-01-01). Date from which annex I limits apply on
packaging: 2006-01-01, or 2008-01-01 for fluoride and nickel. -/
def annexILimitsFrom (fluorideOrNickel : Bool) : Date :=
  if fluorideOrNickel then ⟨2008, 1, 1⟩ else ⟨2006, 1, 1⟩

end Law.Acts.Varios.P1940
