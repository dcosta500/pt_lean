import Law.Common
import Law.Prazos.Counting

/-!
# Lei 111/2015 — legal regime of rural land consolidation (emparcelamento), batch 007

## Articles formalized ([corpo])
10 (municipal report on simple emparcelamento by 1 March; forwarding to the ICNF inside the RNAP),
24 (presumption of ownership by possession; DGADR justification process when the titular does not prove title
within a period fixed at no less than 30 days), 26 (productivity-value equivalence with 5 % tolerance, widened by
agreement; pecuniary compensation with and without agreement, 20 % caps), 28 (delivery of new prédios within one
year of the conclusion of the project; pending fruits), 30 (duty to farm; non-fractionation for 15 / 25 years
from registration; 2 × unidade de cultura floor "em qualquer caso"), 40 (approval of valorização fundiária
projects; one-year caducity), 45 (annual report by 31 March of the following year; final report within six
months of the encerramento; who prepares them), 49 (unidade de cultura: sequeiro fallback, update at most every
10 years, irrelevance inside integral emparcelamento), 50 (compulsory annexation of contiguous prédios below the
unidade de cultura; 30-day opposition; registry annexation unless registos obstruct), 51 (emolument, IMT, IS and
IMI exemptions, conditions and the 10-year IMI period), 55 (coima frames; with art. 54 n.º 2 halving), 57 (split
of coima proceeds 60/10/20/10), 62 (transitional regime: which law governs, 90/90/60+30/60-day confirmation
periods from entry into force, 120-day caducity), 63 (90/90/180-day deadlines for the regulations), 65 (entry
into force 30 days after publication on 2015-08-27).

## Modelling choices and readings
* Dates are `Law.Date`; "ano(s)" and "meses" periods use `Law.Prazos.addMonths` (same day, or last day of the
  month); day periods add days to the trigger (trigger excluded). Compliance means acting on or before the end
  date. No weekend rolling is stated, none is applied.
* Art. 65: entry into force = publication (2015-08-27) + 30 days = 2015-09-26 (`entryIntoForce`).
* Areas are in m² (`Nat`), productivity values in abstract integer units, money in cents, rates in milli-percent.
* Art. 26 n.º 2: "a diferença não exceda 5 % do valor de produtividade exato" is read on the absolute
  difference (excess or shortfall). N.º 3 lets the parties agree a higher tolerance (input `agreedTol`, used
  only if higher than 5 %).
* Art. 26 n.º 6 a) "não excedam mais de 20 % do valor indemnizatório das parcelas, acrescido do valor das
  benfeitorias" has two grammatical readings: 20 % of (parcelas + benfeitorias) (reading A, encoded in
  `compNoAgreementOk`) or 20 % of parcelas, plus the benfeitorias (reading B, `capReadingB`). They differ
  whenever benfeitorias are positive (`art26_readings_differ`); under b) the two caps are both below 40 % of the
  parcelas' value (`art26_capB_lt_40`). Noted as an ambiguity, not a finding: both readings yield a coherent rule.
* Art. 30 n.º 3: the 2 × unidade de cultura floor applies "em qualquer caso", read as also after the 25 years.
  N.º 2 (15 years) has no area floor.
* Art. 40 n.º 3 and art. 62 n.º 8 do not say from when the one-year / 120-day caducity periods run; the start is
  an input (`start`).
* Art. 51 n.º 7 a): the IMI exemption for prédios of n.º 2 c) (reserva de terras) has no time limit in the text;
  n.º 7 b) gives 10 years. Encoded as `none` / `some 10`.
* Art. 55: the four types a)–d) of art. 54 n.º 1 (read in this session) as an enumeration; art. 54 n.º 2
  (attempt and negligence: both limits halved) defined locally with its own Source line.

## Notes (not findings)
* Art. 30 n.º 2 speaks of "anexação de prédios rústicos previstas nas alíneas b) e d) do n.º 2 do artigo 51.º";
  art. 51 n.º 2 d) is an acquisition in a partition ending compropriedade, not an annexation. Read literally the
  15-year ban still applies to the resulting prédio; harmless wording.
* Art. 57: the four shares sum to 100 % (`art57_total`); one entity cumulating several roles cumulates shares
  (`art57_single_entity_all`).
* Art. 55: in each frame the legal-person maximum is exactly 3 × the natural-person maximum (`art55_max_triple`).
* Arts. 62 n.ºs 4–6 and 63 are spent: their last deadline (180 days from entry into force) fell on 2016-03-24
  (`art63_last_deadline`).
* Art. 49 n.º 3: the sequeiro fallback makes the category total (`category_total`).

## Findings
None.

## Left out
Art. 24 n.ºs 1, 3, 5, 6 (definitions; procedural effects in registry and tax law, kept only as a flag where
decisive), art. 28 n.º 2 (definition of conclusion, an input date), art. 45 n.º 3 (definition of encerramento,
an input date), art. 49 n.ºs 1–2 (definitional criteria), art. 51 n.ºs 4–6, 8–9 (documentary requirements and
definitions; n.º 5 encoded as Bool inputs), art. 62 n.º 2 (list of articles applied).
-/

namespace Law.Acts.Lei_111_2015.P007

open Law

/-- `a ≤ b` on dates (by sortable key). -/
def onOrBefore (a b : Date) : Bool := decide (a.key ≤ b.key)

/-! ## Art. 65 — entry into force -/

/-- Source: Lei 111/2015 [corpo] art. 65 (vigor 1900-01-01). Publication date of the law (DR 167/2015, 2015-08-27). -/
def publication : Date := ⟨2015, 8, 27⟩

/-- Source: Lei 111/2015 [corpo] art. 65 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForceDays : Nat := 30

/-- Source: Lei 111/2015 [corpo] art. 65 (vigor 1900-01-01). Entry into force = publication + 30 days. -/
def entryIntoForce : Date := publication.addDays entryIntoForceDays

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 9, 26⟩ := by decide +kernel

/-! ## Art. 10 — information on simple emparcelamento -/

/-- Source: Lei 111/2015 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The municipal report is due "até 1 de março de
cada ano". -/
def reportDeadline (year : Nat) : Date := ⟨year, 3, 1⟩

/-- Source: Lei 111/2015 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The report delivered on `d` in year `year` to
DGADR, the competent DRAP and the AT is timely and complete (all four contents present). -/
def reportOk (year : Nat) (d : Date) (toDGADR toDRAP toAT : Bool)
    (hasCount hasOperations hasLocation hasArea : Bool) : Bool :=
  onOrBefore d (reportDeadline year) && toDGADR && toDRAP && toAT &&
    hasCount && hasOperations && hasLocation && hasArea

/-- Source: Lei 111/2015 [corpo] art. 10 n.º 2 (vigor 1900-01-01). DGADR forwards the reports to the ICNF when the
interventions lie in the Rede Nacional de Áreas Protegidas. -/
def forwardToICNF (inRNAP : Bool) : Bool := inRNAP

/-! ## Art. 24 — legal situation of the prédios -/

/-- Source: Lei 111/2015 [corpo] art. 24 n.º 2 (vigor 1900-01-01). In case of doubt, the holder of sufficient title is
owner; failing title, the possessor under the usucapião regime. Returns who is considered owner. -/
inductive Owner | titleHolder | possessor | undetermined
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Owner when doubts arise. -/
def presumedOwner (sufficientTitle possessionUsucapiao : Bool) : Owner :=
  if sufficientTitle then .titleHolder
  else if possessionUsucapiao then .possessor else .undetermined

/-- Source: Lei 111/2015 [corpo] art. 24 n.º 4 (vigor 1900-01-01). The period fixed to the putative titular may not
be less than 30 days. -/
def minProofPeriod : Nat := 30

/-- Source: Lei 111/2015 [corpo] art. 24 n.º 4 (vigor 1900-01-01). A fixed period is lawful iff ≥ 30 days. -/
def proofPeriodLawful (days : Nat) : Bool := decide (minProofPeriod ≤ days)

/-- Source: Lei 111/2015 [corpo] art. 24 n.º 3, n.º 4 (vigor 1900-01-01). DGADR must institute the justification process
iff the prédio is in an integral emparcelamento project, the titular lacks a legal document, and within the
(lawful) period he neither proved title by normal means nor promoted justification under the CN/CRP. -/
def dgadrMustJustify (integral lacksDocument provedTitle promotedJustification : Bool) : Bool :=
  integral && lacksDocument && !provedTitle && !promotedJustification

/-! ## Art. 26 — equivalence and compensation -/

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 2 (vigor 2019-09-08). Default tolerance 5 % (milli-percent). -/
def defaultTol : Rate := 5000

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 2, n.º 3 (vigor 2019-09-08). Tolerance in force: 5 %, or a higher one if
the interested parties agree. -/
def tolerance (agreedTol : Option Rate) : Rate :=
  match agreedTol with
  | some t => max t defaultTol
  | none => defaultTol

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 1, n.º 2, n.º 3 (vigor 2019-09-08). New prédios are equivalent in
productivity value when |new − exact| ≤ tolerance × exact. -/
def equivalent (agreedTol : Option Rate) (newVal exactVal : Int) : Bool :=
  decide ((newVal - exactVal).natAbs * 100000 ≤ tolerance agreedTol * exactVal)

/-- Agreement can only widen equivalence. -/
theorem agreement_widens (t : Option Rate) (n e : Int) (he : 0 ≤ e)
    (h : equivalent none n e = true) : equivalent t n e = true := by
  unfold equivalent tolerance at *
  cases t with
  | none => exact h
  | some t =>
    simp only [decide_eq_true_eq] at *
    have : defaultTol ≤ max t defaultTol := Int.le_max_right _ _
    have h2 := Int.mul_le_mul_of_nonneg_right this he
    exact Int.le_trans h h2

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 4 (vigor 2019-09-08). With agreement, pecuniary compensation is allowed
when equivalence in land is impossible and the unidade de cultura is not affected. -/
def compWithAgreementOk (landEquivImpossible agreement ucAffected : Bool) : Bool :=
  landEquivImpossible && agreement && !ucAffected

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 6 a), b) (vigor 2019-09-08). Without agreement (reading A of a)):
compensation ≤ 20 % × (parcelas + benfeitorias), and benfeitorias < 20 % × parcelas. Values in cents. -/
def compNoAgreementOk (comp parcelas benf : Cents) : Bool :=
  decide (comp * 100 ≤ 20 * (parcelas + benf)) && decide (benf * 100 < 20 * parcelas)

/-- Source: Lei 111/2015 [corpo] art. 26 n.º 6 a) (vigor 2019-09-08). Reading B of a): 20 % of parcelas, plus the
benfeitorias (cap ×100, in cents). -/
def capReadingB (parcelas benf : Cents) : Int := 20 * parcelas + 100 * benf

/-- Reading A cap (×100). -/
def capReadingA (parcelas benf : Cents) : Int := 20 * (parcelas + benf)

theorem art26_readings_differ (p b : Cents) (hb : 0 < b) : capReadingA p b < capReadingB p b := by
  unfold capReadingA capReadingB Cents at *; omega

/-- Under b), both readings of a) stay below 40 % of the parcelas' value. -/
theorem art26_capB_lt_40 (p b : Cents) (hb : b * 100 < 20 * p) (hb0 : 0 ≤ b) :
    capReadingA p b < 40 * p ∧ capReadingB p b < 40 * p := by
  unfold capReadingA capReadingB Cents at *; omega

/-! ## Art. 28 — delivery of the new prédios -/

/-- Source: Lei 111/2015 [corpo] art. 28 n.º 1, n.º 2 (vigor 1900-01-01). Delivery deadline: one year after the
conclusion of the project (date the promoter declares all material actions concluded). -/
def deliveryDeadline (conclusion : Date) : Date := Law.Prazos.addMonths conclusion 12

/-- Source: Lei 111/2015 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Delivery on `d` is timely. -/
def deliveryTimely (conclusion d : Date) : Bool := onOrBefore d (deliveryDeadline conclusion)

/-- Source: Lei 111/2015 [corpo] art. 28 n.º 4 (vigor 1900-01-01). After delivery, the owner of pending fruits keeps
the right to harvest them, or to an indemnity substituting the harvest. -/
inductive FruitRemedy | harvest | indemnity
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Remedy owed to the owner of pending fruits. -/
def fruitRemedy (pendingFruits substitutedByIndemnity : Bool) : Option FruitRemedy :=
  if !pendingFruits then none
  else if substitutedByIndemnity then some .indemnity else some .harvest

/-! ## Art. 30 — non-fractionation -/

inductive Origin | simples | annexation51 | integral
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 30 n.º 2, n.º 3 (vigor 2019-09-08). Non-fractionation period in years: 15 for
simple emparcelamento and art. 51 n.º 2 b)/d) annexations, 25 for integral emparcelamento. -/
def banYears : Origin → Nat
  | .simples | .annexation51 => 15
  | .integral => 25

/-- Source: Lei 111/2015 [corpo] art. 30 n.º 2, n.º 3 (vigor 2019-09-08). The ban runs until the
anniversary of the registration (returned date = first day fractionation is no longer barred). -/
def banEnd (o : Origin) (registration : Date) : Date :=
  Law.Prazos.addMonths registration (12 * banYears o)

/-- Source: Lei 111/2015 [corpo] art. 30 n.º 2, n.º 3 (vigor 2019-09-08). Fractionation on date `d` into parts of the
given areas (m²) is allowed: after the ban period, and, for integral emparcelamento, "em qualquer caso" every
resulting prédio ≥ 2 × unidade de cultura `uc` (m²). -/
def fractionationAllowed (o : Origin) (registration d : Date) (uc : Nat) (parts : List Nat) : Bool :=
  !(d.key < (banEnd o registration).key) &&
    (o != .integral || parts.all (fun a => decide (2 * uc ≤ a)))

/-- The integral-emparcelamento area floor survives the 25-year ban. -/
theorem art30_floor_after_ban (r d : Date) (uc a : Nat) (h : a < 2 * uc) :
    fractionationAllowed .integral r d uc [a, a] = false := by
  simp [fractionationAllowed]; omega

/-- Source: Lei 111/2015 [corpo] art. 30 n.º 1 (vigor 2019-09-08). The titulars must farm (or keep farming) the
prédio from integral emparcelamento per the project's deadlines and goals. -/
def farmingDutyBreached (integral farmsPerProject : Bool) : Bool := integral && !farmsPerProject

/-! ## Art. 40 — approval of valorização fundiária projects -/

inductive Approver | municipality | integralProcedure
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 40 n.º 1, n.º 2 (vigor 1900-01-01). Approval by the promoting municipality, or,
when the project includes an integral emparcelamento, under art. 22 with DGADR opinion. -/
def approver (includesIntegral : Bool) : Approver :=
  if includesIntegral then .integralProcedure else .municipality

/-- Source: Lei 111/2015 [corpo] art. 40 n.º 3 (vigor 1900-01-01). The project lapses on `d` if one year has passed
from `start` without approval of the integral emparcelamento action. -/
def vfLapsed (includesIntegral integralApproved : Bool) (start d : Date) : Bool :=
  includesIntegral && !integralApproved && (Law.Prazos.addMonths start 12).key < d.key

/-! ## Art. 45 — monitoring reports -/

/-- Source: Lei 111/2015 [corpo] art. 45 n.º 2 a) (vigor 1900-01-01). Annual report for `refYear` due 31 March of the
following year. -/
def annualReportDeadline (refYear : Nat) : Date := ⟨refYear + 1, 3, 31⟩

/-- Source: Lei 111/2015 [corpo] art. 45 n.º 2 b) (vigor 1900-01-01). Final report due six months after the
encerramento of the project. -/
def finalReportDeadline (encerramento : Date) : Date := Law.Prazos.addMonths encerramento 6

inductive ReportAuthor | dgadrForMinisterApproval | municipalityToDGADR
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 45 n.º 1, n.º 4, n.º 5 (vigor 1900-01-01). Integral emparcelamento: DGADR
prepares, the minister approves; valorização fundiária: the municipality prepares and sends to DGADR. -/
def reportAuthor (integral : Bool) : ReportAuthor :=
  if integral then .dgadrForMinisterApproval else .municipalityToDGADR

/-! ## Art. 49 — unidade de cultura -/

inductive Land | regadio | sequeiro | floresta
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 49 n.º 2, n.º 3 (vigor 2019-09-08). Category used for the unidade de cultura; if
the type cannot be recognised, sequeiro. -/
def category (recognised : Option Land) : Land := recognised.getD .sequeiro

theorem category_total (r : Option Land) : category r = .sequeiro ∨ r = some (category r) := by
  cases r <;> simp [category]

/-- Source: Lei 111/2015 [corpo] art. 49 n.º 4 (vigor 2019-09-08). Maximum interval between updates of the portaria: 10
years. -/
def ucUpdateMaxYears : Nat := 10

/-- Source: Lei 111/2015 [corpo] art. 49 n.º 4 (vigor 2019-09-08). The unidade de cultura fixed on `last` is overdue
for update on `d`. -/
def ucUpdateOverdue (last d : Date) : Bool :=
  (Law.Prazos.addMonths last (12 * ucUpdateMaxYears)).key < d.key

/-- Source: Lei 111/2015 [corpo] art. 49 n.º 5 (vigor 2019-09-08). Transfers within integral emparcelamento are not
bound by the unidade de cultura; otherwise the result must respect it (`respectsUC`, from other law). -/
def transferUCOk (withinIntegral respectsUC : Bool) : Bool := withinIntegral || respectsUC

/-! ## Art. 50 — annexation of contiguous prédios -/

/-- Source: Lei 111/2015 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Contiguous rústicos of the same owner with global
area below the unidade de cultura must be annexed (areas in m²). -/
def mustAnnex (contiguous sameOwner : Bool) (areas : List Nat) (uc : Nat) : Bool :=
  contiguous && sameOwner && decide (areas.foldl (· + ·) 0 < uc)

/-- Source: Lei 111/2015 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Opposition period when the tax office acts
officiously: 30 days from notification. -/
def oppositionDays : Nat := 30

/-- Source: Lei 111/2015 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Opposition on day `d` (day number) to a notification
on day `n` is timely; only relevant for officious annexation. -/
def oppositionTimely (officious : Bool) (n d : Nat) : Bool :=
  officious && decide (n ≤ d ∧ d ≤ n + oppositionDays)

/-- Source: Lei 111/2015 [corpo] art. 50 n.º 4 (vigor 1900-01-01). The conservador annexes the descriptions, officiously
and free of charge, unless registos in force obstruct it. -/
def registryAnnexes (presented obstructingRegistos : Bool) : Bool := presented && !obstructingRegistos

/-! ## Art. 51 — exemptions -/

inductive Op
  | consolidation   -- n.º 2 a)
  | adjacentPurchase -- n.º 2 b)
  | landReserve     -- n.º 2 c)
  | partitionExcess -- n.º 2 d)
  deriving DecidableEq, Repr

/-- Facts of an operation relevant to art. 51. -/
structure OpFacts where
  op : Op
  /-- b): acquirer owns a confinante/contiguous rústico (n.º 5 a)) -/
  ownsAdjacent : Bool := false
  /-- b): improves the land structure, per municipal document (n.º 5 b), n.º 6) -/
  improvesStructure : Bool := false
  /-- b): respects the portaria on maximum redimensioning area -/
  withinMaxArea : Bool := false
  /-- d): ends compropriedade and the unit cannot be divided without inconvenience (DRAP binding opinion, n.º 5 c)) -/
  endsCoownershipIndivisible : Bool := false
  /-- b), d): exemption was requested under CIMT art. 10 n.º 1 (n.º 4) -/
  requested : Bool := false

/-- Source: Lei 111/2015 [corpo] art. 51 n.º 2, n.º 4, n.º 5 (vigor 2019-09-08). IMT and Imposto do Selo exemption;
b) and d) need the substantive conditions and a request with the supporting documents. -/
def imtIsExempt (f : OpFacts) : Bool :=
  match f.op with
  | .consolidation | .landReserve => true
  | .adjacentPurchase => f.ownsAdjacent && f.improvesStructure && f.withinMaxArea && f.requested
  | .partitionExcess => f.endsCoownershipIndivisible && f.requested

/-- Source: Lei 111/2015 [corpo] art. 51 n.º 7 (vigor 2019-09-08). IMI exemption once the n.º 2 exemption is
recognised: c) with no period stated (`some none`), a), b), d) for ten years (`some (some 10)`); `none` = no
exemption. -/
def imiExemptionYears (f : OpFacts) : Option (Option Nat) :=
  if !imtIsExempt f then none
  else match f.op with
    | .landReserve => some none
    | _ => some (some 10)

/-- Source: Lei 111/2015 [corpo] art. 51 n.º 1, n.º 3, n.º 8 (vigor 2019-09-08). Acts and contracts needed for rural
emparcelamento and the registration of rights on the new prédios are exempt from emoluments; credit for the n.º 2
operations and its interest from IS; cadastral claims from art. 50 annexation from fees. -/
def emolumentExempt (neededForEmparcelamento registrationOnNewPredio : Bool) : Bool :=
  neededForEmparcelamento || registrationOnNewPredio

theorem imi_requires_imt (f : OpFacts) : imiExemptionYears f ≠ none → imtIsExempt f = true := by
  unfold imiExemptionYears; cases imtIsExempt f <;> simp

/-! ## Arts. 54–55 — coimas -/

/-- Contraordenações of art. 54 n.º 1 a)–d). -/
inductive Offence | a_noClarification | b_noConsentUse | c_noFarming | d_impedeDelivery
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 55 n.º 1, n.º 2, n.º 3 (vigor 2019-09-08). Coima frame (min, max) in cents for a
natural person (`legal = false`) or legal person. -/
def frame (o : Offence) (legal : Bool) : Cents × Cents :=
  match o, legal with
  | .a_noClarification, false => (20000, 175000)
  | .a_noClarification, true => (40000, 525000)
  | .b_noConsentUse, false => (20000, 200000)
  | .b_noConsentUse, true => (40000, 600000)
  | .c_noFarming, false | .d_impedeDelivery, false => (80000, 350000)
  | .c_noFarming, true | .d_impedeDelivery, true => (200000, 1050000)

/-- Source: Lei 111/2015 [corpo] art. 54 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable, with both
limits halved. -/
def frameReduced (o : Offence) (legal attemptOrNegligence : Bool) : Cents × Cents :=
  let f := frame o legal
  if attemptOrNegligence then (f.1 / 2, f.2 / 2) else f

theorem frames_nonempty (o : Offence) (l r : Bool) :
    (frameReduced o l r).1 < (frameReduced o l r).2 := by
  cases o <;> cases l <;> cases r <;> decide

theorem art55_max_triple (o : Offence) : (frame o true).2 = 3 * (frame o false).2 := by
  cases o <;> decide

/-! ## Art. 57 — proceeds -/

/-- Source: Lei 111/2015 [corpo] art. 57 a)–d) (vigor 1900-01-01). Shares in milli-percent: 60 % to the State (or to
the municipality whose câmara is the authority that raised and instructed), 10 % to the entity that raised the auto,
20 % to the instructing entity, 10 % to the deciding entity. -/
def shareState : Rate := 60000
def shareAuto : Rate := 10000
def shareInstr : Rate := 20000
def shareDecide : Rate := 10000

theorem art57_total : shareState + shareAuto + shareInstr + shareDecide = 100000 := by decide

/-- Source: Lei 111/2015 [corpo] art. 57 a)–d) (vigor 1900-01-01). Share (milli-percent) of an entity given its roles;
`municipalAutuanteInstrutor` is the a) condition for a municipality to take the 60 %. -/
def shareOf (isState municipalAutuanteInstrutor raisedAuto instructed decided : Bool) : Rate :=
  (if isState || municipalAutuanteInstrutor then shareState else 0) +
  (if raisedAuto then shareAuto else 0) + (if instructed then shareInstr else 0) +
  (if decided then shareDecide else 0)

theorem art57_single_entity_all : shareOf false true true true true = 100000 := by decide

/-! ## Art. 62 — transitional regime -/

inductive Regime | old384_103 | lei111 | lapsed
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 1, n.º 7, n.º 8 (vigor 1900-01-01). Governing regime of a pre-existing
integral emparcelamento project: approved by RCM → DL 384/88 and DL 103/90; bases fixed under DL 103/90 and
confirmed → this law; bases not fixed, or not confirmed → caducity (after 120 days). -/
def regime (approvedRCM basesFixed confirmed : Bool) : Regime :=
  if approvedRCM then .old384_103
  else if basesFixed && confirmed then .lei111 else .lapsed

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 8 (vigor 1900-01-01). Caducity period: 120 days. -/
def caducityDays : Nat := 120

inductive Initiative | state | municipality | privateOrParish
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 4 a), b), c), n.º 6 (vigor 1900-01-01). Days from entry into force for the
promoter's step: 90 (DGADR, State projects), 90 (municipalities), 60 (private/parish promoters to the municipality). -/
def promoterDays : Initiative → Nat
  | .state => 90
  | .municipality => 90
  | .privateOrParish => 60

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 4 c) (vigor 1900-01-01). The municipality forwards to DGADR within 30 days. -/
def municipalForwardDays : Nat := 30

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 5 (vigor 1900-01-01). DGADR has 60 days to give its opinion on b)/c)
projects and send them for confirmation. -/
def dgadrOpinionDays : Nat := 60

/-- Source: Lei 111/2015 [corpo] art. 62 n.º 4, n.º 6 (vigor 1900-01-01). Last day of the promoter's step. -/
def promoterDeadline (i : Initiative) : Date := entryIntoForce.addDays (promoterDays i)

theorem art62_promoter_deadlines :
    promoterDeadline .state = ⟨2015, 12, 25⟩ ∧ promoterDeadline .privateOrParish = ⟨2015, 11, 25⟩ := by
  decide +kernel

/-! ## Art. 63 — regulations -/

inductive Regulation | portarias4_49 | despacho29 | despacho53
  deriving DecidableEq, Repr

/-- Source: Lei 111/2015 [corpo] art. 63 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Maximum days from entry into force
for the portarias of arts. 4 n.º 3 and 49 n.º 1 (90), the despacho of art. 29 n.º 7 (90) and of art. 53 (180). -/
def regulationDays : Regulation → Nat
  | .portarias4_49 => 90
  | .despacho29 => 90
  | .despacho53 => 180

/-- Source: Lei 111/2015 [corpo] art. 63 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Last day for each regulation. -/
def regulationDeadline (r : Regulation) : Date := entryIntoForce.addDays (regulationDays r)

theorem art63_last_deadline : regulationDeadline .despacho53 = ⟨2016, 3, 24⟩ := by decide +kernel

end Law.Acts.Lei_111_2015.P007
