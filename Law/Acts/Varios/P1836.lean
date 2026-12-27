import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1836 — Portaria 348/2015 (vine planting authorisations), Portaria 230/2018 (1.º Direito),
# DLR 32/2008/A (Azores agricultural reserve, RAR), DL 357/1984 (Academia Portuguesa da História)

## Articles formalized (text read from `data/dre.sqlite3`)
* Portaria 348/2015 arts. 4 (1 % annual area cap on one of two bases, DOP/IGP recommendations: ≤ 3 years, a
  justified ground, received by 15 January; despacho by 1 March; regional growth > 0 %), 5 (eligibility, priority
  criteria with i)/ii) exclusion, refusal right below 50 % within one month, 10-year category lock while limitations
  last), 6 (opening by 1 May for ≥ 1 month, decision by 1 August, contents of the application), 7 (exempt
  surfaces: ≤ 105 % of expropriated area, ≤ 0,1 ha family consumption, notification, marketing authorisation,
  end-of-period options), 9 (replanting: conditions, 3-month grant, 6-year non-extendable validity on the same
  parcel, replanting before uprooting with uprooting by the end of the 4th year, € 1500/ha guarantee for 5 years,
  release within 45 days), 10 (30-day declarations).
* Portaria 230/2018 arts. 2 (prior approval of the local housing strategy, regional exception, IHRU verification as a
  precondition), 3 (technical-support aid: 20 working days, cap 160 h × € 120, 20-day suspension, refund triggers,
  6-year cool-down and its exception), 11 (required elements: incapacity certificate at ≥ 60 %, three quotes or
  one), 17 (batches of new applications at intervals of at least 6 months).
* DLR 32/2008/A arts. 5 (exceptions to the RAR ban, definition of «agricultor»), 6 (10-year inalienability, 30-day
  remittance, one dwelling per applicant), 10 (tacit approval after 60 / 90 days), 13 (coima frames), 15 (allocation
  of coima proceeds), 17 (60-day payment of restoration costs, liability of the licensing entity), 20 (entry into
  force 30 days after publication).
* DL 357/1984 (Statutes of the Academia) arts. 7 (40 full members, chairs 1–30 / 31–40, 3 years as correspondent),
  8 (correspondent quotas), 10 (supernumerary status and tacit renunciation), 13 (deliberation timing, two-thirds
  majority), 34 (academic council composition, eligibility, election ≥ 15 days before the term ends).
* Triaged: Portaria 142-B/2012 arts. 10 and 12.

## Modelling choices and readings
* Areas are `Nat` in m² (1 ha = 10 000 m²). Money in cents (`Law.Common`). Percent thresholds are compared by
  cross-multiplication, so nothing is rounded.
* «um mês», «três meses», «seis anos», «10 anos», «6 meses» are counted by calendar (`addMonths`: same day of the
  target month, clamped to its last day). Day periods are calendar days unless the text says «dias úteis»; working
  days (Portaria 230/2018 art. 3 n.º 3) are an input count.
* DL 357/1984 art. 10 n.os 1 and 4 («por período superior a três anos consecutivos», «durante três
  anos ininterruptos»): the absence is counted from the day it began, from date to date (DL
  47344/1966 [anexo] art. 279 c)). More than three years is from the day after the one on which they
  end; the three years of n.º 4 are complete on that day.
* Portaria 348/2015 art. 9 n.º 6 «até ao fim do quarto ano a contar da data em que tenha sido plantada» is read as
  planting date + 4 years. The validity period of Reg. (UE) 1308/2013 art. 62 n.º 3 (arts. 5 n.º 7, 9 n.º 3) is not
  in the DB and is a parameter.
* DLR 32/2008/A art. 15 n.º 3 «reverte integralmente para a Região ou em 50 % para os municípios» is read as: 50 % to
  the municipality and the rest to the Region when the municipality started the procedure, else 100 % to the Region.
* DLR 32/2008/A art. 20: publication 2008-07-28 (DB header); «30 dias após a data da sua publicação» read as
  publication + 30 days.
* Judgments («devidamente justificadas», «sem motivo justificado», «alternativa … viável», «casos excecionais»,
  IVV/IHRU decisions) are `Bool` inputs.

## Findings
* Portaria 348/2015 art. 9 n.os 6–7 (depends on the reading): replanting before uprooting is secured
  by a guarantee «com prazo de 5 anos após a apresentação do pedido», but the uprooting is due «até
  ao fim do quarto ano a contar da data em que tenha sido plantada a nova vinha». Once the new
  vineyard is planted more than about one year after the application, the guarantee expires before
  the uprooting deadline (general: planting in a calendar year ≥ 2 after the application's,
  `art9_guarantee_lapses_before_uproot`; concrete case `art9_gap_example`: application 2025-03-01,
  planting 2026-06-01, guarantee ends 2030-03-01, uprooting due 2030-06-01; «fim do quarto ano» read
  as 4 years after planting). The article itself does not bound the planting date beyond the
  authorisation's validity (n.º 3, EU period, not in the DB; grant within 3 months, n.º 2). It is a
  defect if the guarantee is meant to secure the uprooting up to its deadline. If the 5 years are a
  fixed period that the portaria chose, without covering a planting that takes longer, the
  difference is that choice and the defect disappears.

## Notes (not findings)
* DL 357/1984 art. 8: the four quotas (80 + 20 + 10 + 80) add up exactly to the overall 190, so the global cap is
  redundant (`art8_quotas_sum`).
* DL 357/1984 art. 10: for a correspondent residing in Lisbon, the 3-year tacit renunciation of n.º 4 is reached no
  later than the «superior a três anos» supernumerary rule of n.º 1 (`art10_lisbon_renunciation_first`), so n.º 1's
  softer route (re-entry within 2 years) is in practice pre-empted for Lisbon residents (n.º 4 carries its own
  30-day justification procedure). Read as a deliberate special rule.
* DLR 32/2008/A art. 10 n.º 1 attaches the 60-day tacit approval to the «parecer referido no n.º 2 do artigo 5.º» —
  in the current text the optional opinion the RAR manager may ask for — and the 90 days to the «autorização
  constante do artigo 8.º», which now speaks of confirmation and «parecer favorável». The binding parecer of art. 5
  n.º 3 has no tacit-approval rule. Older versions are not in the DB, so whether this is a renumbering slip cannot be
  checked; modelled literally.
* DLR 32/2008/A art. 13: n.º 3 raises only the maxima for legal persons; the natural-person frame has the same
  maximum for negligence as for intent (n.º 2 only says negligence is punishable).
* Portaria 348/2015 art. 6: no maximum length is fixed for the submission period, so a call opened on 1 May can close
  after the 1 August decision deadline (`art6_window_can_pass_decision_deadline`); in practice the IVV notice must
  close earlier.
* Portaria 230/2018 art. 3 n.º 4: the cap per service contract is 160 × € 120 = € 19 200 (`art3_cap_value`).

## Left out
Lists of documents and contents with no decidable condition (Portaria 230/2018 art. 2 n.º 2, art. 11 n.º 1 a)–f),
i)), the referenced EU sanctions (Reg. Delegado 2018/273) and DL 176/2015 art. 5 n.º 4 penalties.
-/

namespace Law.Acts.Varios.P1836

open Law
open Law.Prazos (addMonths)

/-! ## Calendar helpers -/

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Portaria 348/2015 art. 4 -/

/-- The two alternative bases of art. 4 n.º 1. -/
inductive Art4Base | prevYear | base2015
  deriving DecidableEq, Repr

/-- Source: Portaria 348/2015 [corpo] art. 4 n.º 1 (vigor 2026-02-28). The annual area for new plantings (m²) is at
most 1 % of the planted vineyard area measured on 31 July of the previous year (a) or on 31 July 2015 (b). -/
def art4AreaOk (base : Art4Base) (plantedPrevJul31 planted2015Jul31 area : Nat) : Prop :=
  match base with
  | .prevYear => 100 * area ≤ plantedPrevJul31
  | .base2015 => 100 * area ≤ planted2015Jul31

instance (b : Art4Base) (p q a : Nat) : Decidable (art4AreaOk b p q a) := by
  unfold art4AreaOk; cases b <;> exact inferInstance

/-- A DOP/IGP limitation recommendation (art. 4 n.º 2). -/
structure Recommendation where
  periodYears : Nat
  groundSurplusRisk : Bool      -- i)
  groundDevaluationRisk : Bool  -- ii)
  groundDevelopment : Bool      -- iii)
  dulyJustified : Bool
  received : Date
  effectYear : Nat

/-- Source: Portaria 348/2015 [corpo] art. 4 n.º 2 (vigor 2026-02-28). A recommendation is admissible: period ≤ 3
years, duly justified by at least one of grounds i)–iii), received by the IVV by 15 January of the first year of
effect. -/
def recommendationAccepted (r : Recommendation) : Bool :=
  r.periodYears ≤ 3 && r.dulyJustified &&
  (r.groundSurplusRisk || r.groundDevaluationRisk || r.groundDevelopment) &&
  decide (r.received ≤ ⟨r.effectYear, 1, 15⟩)

/-- Source: Portaria 348/2015 [corpo] art. 4 n.º 4 (vigor 2026-02-28). The yearly despacho is published by 1 March
and any regional growth limitation must leave growth above 0 % (limit area > 0 in every region). -/
def art4DespachoOk (year : Nat) (published : Date) (regionalLimits : List Nat) : Prop :=
  published ≤ ⟨year, 3, 1⟩ ∧ ∀ l ∈ regionalLimits, 0 < l

/-! ## Portaria 348/2015 art. 5 -/

/-- Source: Portaria 348/2015 [corpo] art. 5 n.º 1 (vigor 2026-02-28). Eligibility: a valid title for an area not
smaller than the requested one, and no IVV-recognised risk of misappropriating a DOP/IGP reputation (presumed
absent). -/
def art5Eligible (titledArea requestedArea : Nat) (ivvRecognisesRisk : Bool) : Prop :=
  requestedArea ≤ titledArea ∧ ivvRecognisesRisk = false

/-- Priority criteria of art. 5 n.º 2 b). -/
inductive Priority | newEntrant | youngProducer | consolidation | competitiveness | dopQuality | smallFarm
  | producerRecord
  deriving DecidableEq, Repr

/-- Source: Portaria 348/2015 [corpo] art. 5 n.os 3-4 (vigor 2026-02-28). A list of priority criteria is admissible
when i) and ii) are not used together; when v) is applicable it comes first. -/
def priorityListOk (crit : List Priority) (dopQualityApplicable : Bool) : Prop :=
  ¬ (Priority.newEntrant ∈ crit ∧ Priority.youngProducer ∈ crit) ∧
  (dopQualityApplicable = true → crit.head? = some Priority.dopQuality)

/-- Source: Portaria 348/2015 [corpo] art. 5 n.º 5 (vigor 2026-02-28). A producer granted less than 50 % of the
requested area may refuse it, without sanctions, within one month of the grant. -/
def mayRefuseWithoutSanction (granted requested : Nat) (grantDate refusalDate : Date) : Prop :=
  2 * granted < requested ∧ refusalDate ≤ addMonths grantDate 1

/-- Source: Portaria 348/2015 [corpo] art. 5 n.os 8-9 (vigor 2026-02-28). An authorisation for wine without DO/GI in
a region with planting limitations binds the producer to that category for at least 10 years, but only while the
limitations stay in force. -/
def categoryLockBinding (noGIAuthInLimitedRegion limitationsInForce : Bool) (grant today : Date) : Prop :=
  noGIAuthInLimitedRegion = true ∧ limitationsInForce = true ∧ today < addYears grant 10

/-- Exactly half the requested area gives no refusal right: the 50 % threshold is exclusive. -/
theorem art5_half_no_refusal (r : Nat) (g t : Date) :
    ¬ mayRefuseWithoutSanction r (2 * r) g t := by
  unfold mayRefuseWithoutSanction; omega

/-! ## Portaria 348/2015 art. 6 -/

/-- Products of art. 6 n.º 3 c). -/
inductive WineProduct | dop | igp | noGI
  deriving DecidableEq, Repr

/-- Source: Portaria 348/2015 [corpo] art. 6 n.os 1-2 (vigor 2026-02-28). The call opens by 1 May of the year, runs
for at least one month, and each decision is notified by 1 August of the same year. -/
def art6ScheduleOk (year : Nat) (opening closing decision : Date) : Prop :=
  opening ≤ ⟨year, 5, 1⟩ ∧ addMonths opening 1 ≤ closing ∧ decision ≤ ⟨year, 8, 1⟩

/-- Source: Portaria 348/2015 [corpo] art. 6 n.º 3 (vigor 2026-02-28). The application states area and parcel,
proves title to the land and names at least one intended product. -/
def art6ApplicationOk (statesAreaParcel provesTitle : Bool) (products : List WineProduct) : Prop :=
  statesAreaParcel = true ∧ provesTitle = true ∧ products ≠ []

/-- No maximum length: a schedule respecting the opening rules can close after the decision deadline. -/
theorem art6_window_can_pass_decision_deadline :
    ∃ o c : Date, o ≤ ⟨2026, 5, 1⟩ ∧ addMonths o 1 ≤ c ∧ (⟨2026, 8, 1⟩ : Date) < c :=
  ⟨⟨2026, 5, 1⟩, ⟨2026, 9, 1⟩, by decide, by decide, by decide⟩

/-! ## Portaria 348/2015 art. 7 -/

/-- The exempt purposes of art. 7 n.º 1. -/
inductive ExemptPurpose
  | expropriation (lostArea : Nat)   -- a)
  | experimental                      -- b)
  | scionMother                       -- c)
  | familyConsumption (producerCommercial : Bool)  -- d)
  | tableGrapes                       -- e)
  | rootstockMother                   -- f)
  | geneticCollection                 -- g)

/-- Source: Portaria 348/2015 [corpo] art. 7 n.º 1 (vigor 2022-02-05). A planting of `area` m² is outside the
authorisation regime: a) at most 105 % of the expropriated area; d) at most 0,1 ha (1000 m²) and the producer not in
commercial wine production; the other purposes unconditionally. -/
def art7Exempt (p : ExemptPurpose) (area : Nat) : Prop :=
  match p with
  | .expropriation lost => 100 * area ≤ 105 * lost
  | .familyConsumption commercial => area ≤ 1000 ∧ commercial = false
  | _ => True

/-- Source: Portaria 348/2015 [corpo] art. 7 n.os 2 e 4 (vigor 2022-02-05). An exempt planting needs prior
notification in SIvv; its grapes may be marketed only for b) and c) and only with IVV authorisation. -/
def art7MarketingAllowed (p : ExemptPurpose) (ivvAuthorised : Bool) : Bool :=
  match p with
  | .experimental | .scionMother => ivvAuthorised
  | _ => false

/-- End-of-period options of art. 7 n.º 5. -/
inductive Art7End | extension | authorisation | uprootAtOwnCost

/-- Source: Portaria 348/2015 [corpo] art. 7 n.º 5 (vigor 2022-02-05). At the end of the experiment or scion period
the producer must have taken one of: extension, an authorisation under arts. 4-5, or uprooting at own cost. -/
def art7EndCompliant (chosen : Option Art7End) : Prop := chosen.isSome

/-! ## Portaria 348/2015 art. 9 -/

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 1 (vigor 2026-02-28). Replanting authorisation: from 1 January 2016,
for holders who uproot a vineyard with a valid title, meeting DL 176/2015 art. 3 n.º 3 (input), indicating areas and
parcels, and the uprooted vineyard not being abandoned. -/
def art9ReplantEligible (request : Date) (validTitle meetsDL176 indicatesParcels abandoned : Bool) : Prop :=
  (⟨2016, 1, 1⟩ : Date) ≤ request ∧ validTitle = true ∧ meetsDL176 = true ∧ indicatesParcels = true ∧
  abandoned = false

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 2 (vigor 2026-02-28). The IVV grants within three months of the
valid request. -/
def art9GrantDeadline (validRequest : Date) : Date := addMonths validRequest 3

/-- Source: Portaria 348/2015 [corpo] art. 9 n.os 3-4 (vigor 2026-02-28). Last day of validity: same parcel(s) as the
uprooting → 6 years from grant, not extendable; otherwise the EU period (parameter, Reg. 1308/2013 art. 62 n.º 3). -/
def art9ValidUntil (grant : Date) (sameParcel : Bool) (euValidityYears : Nat) : Date :=
  if sameParcel then addYears grant 6 else addYears grant euValidityYears

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 6 (vigor 2026-02-28). Replanting before uprooting: the old vineyard
must be uprooted by the end of the fourth year from planting the new one (read: planting + 4 years). -/
def art9UprootDeadline (planting : Date) : Date := addYears planting 4

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 7 (vigor 2026-02-28). Guarantee of € 1500/ha = 15 cents per m². -/
def art9Guarantee (areaM2 : Nat) : Cents := 15 * (areaM2 : Int)

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 7 (vigor 2026-02-28). The guarantee runs for 5 years after the
application. -/
def art9GuaranteeEnd (application : Date) : Date := addYears application 5

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 8 (vigor 2026-02-28). Release within 45 days of notifying the
uprooting to the DRAP. -/
def art9ReleaseDeadline (uprootNotified : Date) : Date := uprootNotified.addDays 45

/-- Source: Portaria 348/2015 [corpo] art. 9 n.º 9 (vigor 2026-02-28). Uprooting not done by the n.º 6 deadline →
notification of breach and EU sanctions. -/
def art9InBreach (planting : Date) (uprooted : Option Date) (today : Date) : Prop :=
  match uprooted with
  | some u => art9UprootDeadline planting < u
  | none => art9UprootDeadline planting < today

/-- Finding (depends on the reading): planting in a calendar year at least two years after the
application's year puts the uprooting deadline after the guarantee's end. It is a defect if the
guarantee has to last until that deadline, and not if its 5 years are a fixed period by choice. -/
theorem art9_guarantee_lapses_before_uproot (a p : Date) (ha : a.m ≤ 12) (hd : a.d ≤ 31)
    (hp : a.y + 2 ≤ p.y) : art9GuaranteeEnd a < art9UprootDeadline p := by
  show (addMonths a (12 * 5)).key < (addMonths p (12 * 4)).key
  unfold addMonths Date.key
  simp only
  have h1 : (a.m - 1 + 12 * 5) / 12 = (a.m - 1) / 12 + 5 := by omega
  have h2 : (p.m - 1 + 12 * 4) / 12 = (p.m - 1) / 12 + 4 := by omega
  have h3 : (a.m - 1 + 12 * 5) % 12 = (a.m - 1) % 12 := by omega
  rw [h1, h2, h3]
  have ha' : (a.m - 1) / 12 = 0 := by omega
  rw [ha']
  have hmin : min a.d (Date.daysInMonth (a.y + (0 + 5)) ((a.m - 1) % 12 + 1)) ≤ 31 :=
    Nat.le_trans (Nat.min_le_left _ _) hd
  have hm : (a.m - 1) % 12 + 1 ≤ 12 := by omega
  generalize min a.d _ = x at hmin
  omega

/-- Finding (depends on the reading, as `art9_guarantee_lapses_before_uproot`), concrete case:
planting 15 months after the application. -/
theorem art9_gap_example :
    art9GuaranteeEnd ⟨2025, 3, 1⟩ = ⟨2030, 3, 1⟩ ∧ art9UprootDeadline ⟨2026, 6, 1⟩ = ⟨2030, 6, 1⟩ ∧
    art9GuaranteeEnd ⟨2025, 3, 1⟩ < art9UprootDeadline ⟨2026, 6, 1⟩ := by decide

/-! ## Portaria 348/2015 art. 10 -/

/-- Declarations of art. 10 n.os 1-2. -/
inductive Declaration | uprooting | planting | holdingChange

/-- Source: Portaria 348/2015 [corpo] art. 10 n.os 1-2 (vigor 1900-01-01). Uprooting and planting declarations, and
any change in the vine holding, are due within 30 consecutive days of the event. -/
def art10Deadline (_ : Declaration) (event : Date) : Date := event.addDays 30

def art10Timely (d : Declaration) (event filed : Date) : Prop := filed ≤ art10Deadline d event

/-! ## Portaria 230/2018 art. 2 -/

/-- Source: Portaria 230/2018 [corpo] art. 2 n.os 1 e 4 (vigor 2023-08-24). Applying under 1.º Direito requires prior
municipal approval of the local housing strategy; regional administrations need only fit the municipal strategies. -/
def art2MayApply (regionalAdmin elhApproved fitsMunicipalELH : Bool) : Bool :=
  if regionalAdmin then fitsMunicipalELH else elhApproved

/-- Source: Portaria 230/2018 [corpo] art. 2 n.º 9 (vigor 2023-08-24). IHRU's verification of the strategy is a
precondition of agreements or approvals, save the case of DL 37/2018 art. 62 n.º 5 (input). -/
def art2IhruMayApprove (verified art62n5Case : Bool) : Bool := verified || art62n5Case

/-- Source: Portaria 230/2018 [corpo] art. 2 n.º 6 (vigor 2023-08-24). Amendments to a strategy do not affect
applications already approved for financing, save exceptional cases accepted by IHRU. -/
def art2AmendmentAffects (financingApproved exceptionAccepted : Bool) : Bool :=
  !financingApproved || exceptionAccepted

/-! ## Portaria 230/2018 art. 3 -/

/-- Source: Portaria 230/2018 [corpo] art. 3 n.º 4 (vigor 2023-08-24). Aid per service contract ≤ 160 hours at
€ 120 per hour. -/
def art3Cap : Cents := 160 * 12000

def art3AidOk (aid : Cents) : Prop := 0 ≤ aid ∧ aid ≤ art3Cap

theorem art3_cap_value : art3Cap = 1920000 := by decide

/-- Source: Portaria 230/2018 [corpo] art. 3 n.º 3 (vigor 2023-08-24). IHRU decides within 20 working days of
receiving complete information (working days elapsed are an input). -/
def art3DecisionTimely (workingDaysElapsed : Nat) : Prop := workingDaysElapsed ≤ 20

/-- Source: Portaria 230/2018 [corpo] art. 3 n.º 8 (vigor 2023-08-24). Payments made after disbursement: missing
proofs 20 days after the disbursement suspend the aid. -/
def art3Suspended (disbursed : Date) (proofDelivered : Option Date) (today : Date) : Prop :=
  match proofDelivered with
  | some p => disbursed.addDays 20 < p
  | none => disbursed.addDays 20 < today

/-- Source: Portaria 230/2018 [corpo] art. 3 n.º 9 (vigor 2023-08-24). Immediate refund (with interest from
disbursement) if the suspension is not cured in IHRU's term, if proofs b)/c) arrive more than 30 days after the
contract's end date, or if the aid is diverted. -/
def art3MustRefund (suspensionNotCured : Bool) (contractEnd : Date) (finalProofs : Option Date) (today : Date)
    (diverted : Bool) : Prop :=
  suspensionNotCured = true ∨ diverted = true ∨
  (match finalProofs with
   | some p => contractEnd.addDays 30 < p
   | none => contractEnd.addDays 30 < today)

/-- Source: Portaria 230/2018 [corpo] art. 3 n.º 10 (vigor 2023-08-24). New aid for the same purpose only 6 years
after the last use, except for strategy updates (or new applications from an update that adds housing solutions). -/
def art3NewAidAllowed (lastUse request : Date) (updateException : Bool) : Prop :=
  updateException = true ∨ addYears lastUse 6 ≤ request

/-! ## Portaria 230/2018 art. 11 -/

/-- Source: Portaria 230/2018 [corpo] art. 11 n.º 1 a) (vigor 2023-08-24). A multipurpose medical certificate is
required for a member indicated with permanent incapacity of 60 % or more. -/
def art11CertificateRequired (indicatedIncapacityPct : Nat) : Bool := 60 ≤ indicatedIncapacityPct

/-- Source: Portaria 230/2018 [corpo] art. 11 n.º 1 h) e n.º 5 (vigor 2023-08-24). For works, three quotes, or one
when IHRU accepts it on the municipality's declaration of difficulty (n.º 5); none when there are no works. -/
def art11QuotesRequired (works singleAccepted : Bool) : Nat :=
  if !works then 0 else if singleAccepted then 1 else 3

/-- Source: Portaria 230/2018 [corpo] art. 11 n.º 1 e) e g) (vigor 2023-08-24). Title proof needed for construction
or rehabilitation; loan-charge proof needed when a mortgage-backed loan on the property is running. -/
def art11ProofsRequired (constructionOrRehab hasMortgageLoan : Bool) : Bool × Bool :=
  (constructionOrRehab, hasMortgageLoan)

/-! ## Portaria 230/2018 art. 17 -/

/-- Source: Portaria 230/2018 [corpo] art. 17 n.º 1 (vigor 1900-01-01). New sets of applications are sent to IHRU at
intervals of not less than 6 months. -/
def art17IntervalOk (previous next : Date) : Prop := addMonths previous 6 ≤ next

/-! ## DLR 32/2008/A art. 5 -/

/-- Source: DLR 32/2008/A [corpo] art. 5 n.º 5 a) (vigor 2019-09-06). «Agricultor»: a natural person with farm gross
income ≥ 50 % of total income and ≥ 50 % of working time on the farm; never a pensioner (retirement or invalidity),
nor someone whose other activity takes more than half of a full-time schedule. -/
def isAgricultor (farmIncome totalIncome : Int) (farmTimePct : Nat) (pensioner otherActivityOverHalf : Bool) :
    Prop :=
  2 * farmIncome ≥ totalIncome ∧ 50 ≤ farmTimePct ∧ pensioner = false ∧ otherActivityOverHalf = false

/-- The exceptions of art. 5 n.º 1, with their decidable conditions as inputs. -/
inductive RarException
  | agriculturalWorks                                             -- a)
  | farmerHouse (yearsInstalled : Nat) (firstInstallProject ownRustic permanentResidence : Bool) -- b)
  | rebuildHousing (wasAndStaysOwnHousing : Bool)                  -- c)
  | agrotourism                                                   -- d)
  | renewables (noAlternative energyOpinionFavourable : Bool)     -- e)
  | regularisation (needJustified : Bool)                         -- f)
  | publicInterest (councilResolution noAlternative : Bool)       -- g)
  | heritage                                                      -- h)
  | telecomFuel (noAlternative : Bool)                            -- i)

/-- Source: DLR 32/2008/A [corpo] art. 5 n.os 1, 3 e 4 (vigor 2019-09-06). An exception applies when its own
condition holds (b: an «agricultor» installed ≥ 3 years or under a first-installation project, on own rustic land,
for permanent residence), the RAR manager's binding prior opinion is favourable, and the PDM admits it (if the PDM
lists admitted exceptions). -/
def rarExceptionApplies (e : RarException) (agricultor bindingOpinion pdmAdmits : Bool) : Prop :=
  bindingOpinion = true ∧ pdmAdmits = true ∧
  match e with
  | .agriculturalWorks | .agrotourism | .heritage => True
  | .farmerHouse y first own perm =>
      agricultor = true ∧ (3 ≤ y ∨ first = true) ∧ own = true ∧ perm = true
  | .rebuildHousing h => h = true
  | .renewables na op => na = true ∧ op = true
  | .regularisation j => j = true
  | .publicInterest r na => r = true ∧ na = true
  | .telecomFuel na => na = true

/-- A pensioner is never an «agricultor», whatever the farm share of income and time. -/
theorem pensioner_not_agricultor (fi ti : Int) (t : Nat) (o : Bool) : ¬ isAgricultor fi ti t true o := by
  unfold isAgricultor; simp

/-! ## DLR 32/2008/A art. 6 -/

/-- Source: DLR 32/2008/A [corpo] art. 6 n.º 1 (vigor 2012-07-26). A farmer's house (art. 5 n.º 1 b) cannot be sold
for 10 years from the use licence, unless sold with the whole farm to a buyer meeting the seller's requirements. -/
def art6SaleAllowed (useLicence saleDate : Date) (wholeFarm buyerQualifies : Bool) : Prop :=
  addYears useLicence 10 ≤ saleDate ∨ (wholeFarm = true ∧ buyerQualifies = true)

/-- Source: DLR 32/2008/A [corpo] art. 6 n.º 3 (vigor 2012-07-26). The licence and registration go to the RAR
manager within 30 days of issue. -/
def art6RemitDeadline (issued : Date) : Date := issued.addDays 30

/-- Source: DLR 32/2008/A [corpo] art. 6 n.º 4 (vigor 2012-07-26). At most one dwelling per applicant in the RAR. -/
def art6DwellingOk (existingDwellings : Nat) : Prop := existingDwellings = 0

/-! ## DLR 32/2008/A art. 10 -/

/-- Source: DLR 32/2008/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Without notification, the art. 5 n.º 2 opinion is
deemed favourable after 60 days and the art. 8 authorisation granted after 90 days. -/
def art10TacitDate (isArt8Authorisation : Bool) (request : Date) : Date :=
  request.addDays (if isArt8Authorisation then 90 else 60)

def art10TacitlyGranted (isArt8 : Bool) (request : Date) (notified : Option Date) (today : Date) : Prop :=
  art10TacitDate isArt8 request ≤ today ∧
  (match notified with | some n => art10TacitDate isArt8 request < n | none => True)

/-! ## DLR 32/2008/A art. 13 -/

/-- Source: DLR 32/2008/A [corpo] art. 13 n.os 1-3 (vigor 1900-01-01). Coima frame in cents: € 2500 – € 25 000 for
natural persons (negligence punishable, same frame); for legal persons the maximum rises to € 75 000 (intent) or
€ 50 000 (negligence). -/
def art13Frame (legalPerson negligent : Bool) : Cents × Cents :=
  (250000, if legalPerson then (if negligent then 5000000 else 7500000) else 2500000)

def art13CoimaOk (legalPerson negligent : Bool) (c : Cents) : Prop :=
  (art13Frame legalPerson negligent).1 ≤ c ∧ c ≤ (art13Frame legalPerson negligent).2

/-- Every frame is non-empty, and for legal persons negligence never caps above intent. -/
theorem art13_frames_ok (lp n : Bool) :
    (art13Frame lp n).1 ≤ (art13Frame lp n).2 ∧ (art13Frame true true).2 ≤ (art13Frame true false).2 := by
  cases lp <;> cases n <;> decide

/-- The natural-person maximum is the same for negligence as for intent. -/
theorem art13_natural_negligence_same_max : art13Frame false true = art13Frame false false := rfl

/-! ## DLR 32/2008/A art. 15 -/

/-- Source: DLR 32/2008/A [corpo] art. 15 n.º 3 (vigor 2019-09-06). Coima proceeds: (Region, municipality); 50 % to
the municipality when it started the procedure, otherwise all to the Region. Exact halves in units of ½ cent. -/
def art15SplitHalfCents (coima : Cents) (municipalityInitiated : Bool) : Int × Int :=
  if municipalityInitiated then (coima, coima) else (2 * coima, 0)

theorem art15_split_total (c : Cents) (m : Bool) :
    (art15SplitHalfCents c m).1 + (art15SplitHalfCents c m).2 = 2 * c := by
  cases m <;> simp [art15SplitHalfCents] <;> omega

/-! ## DLR 32/2008/A art. 17 -/

/-- Source: DLR 32/2008/A [corpo] art. 17 n.os 2-4 (vigor 2012-07-26). Restoration costs: billed to the offenders,
or to the public entity that illegally licensed the use; unpaid 60 days after the bill → fiscal execution. -/
def art17Debtor (illegallyLicensed : Bool) : String :=
  if illegallyLicensed then "licensing entity" else "offender"

def art17FiscalExecution (billed today : Date) (paid : Bool) : Prop :=
  paid = false ∧ billed.addDays 60 < today

/-! ## DLR 32/2008/A art. 20 -/

/-- Source: DLR 32/2008/A [corpo] art. 20 (vigor 1900-01-01). Entry into force 30 days after publication
(DR 2008-07-28). -/
def dlr32EntryIntoForce : Date := Date.addDays ⟨2008, 7, 28⟩ 30

theorem dlr32_entry_value : dlr32EntryIntoForce = ⟨2008, 8, 27⟩ := by decide

/-! ## DL 357/1984 art. 7 -/

/-- Source: DL 357/1984 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Chairs 1-30 for Portuguese residents, 31-40 for
Brazilians; at most 40 full members. -/
def chairNationality (chair : Nat) : Option String :=
  if 1 ≤ chair ∧ chair ≤ 30 then some "PT" else if 31 ≤ chair ∧ chair ≤ 40 then some "BR" else none

/-- Source: DL 357/1984 [corpo] art. 7 n.º 2 (vigor 1900-01-01). A full member is chosen among correspondents with at
least 3 years of academic activity. -/
def fullMemberEligible (isCorrespondent : Bool) (yearsActivity : Nat) : Prop :=
  isCorrespondent = true ∧ 3 ≤ yearsActivity

theorem art7_chairs_partition :
    ((List.range 41).filter (fun c => chairNationality c = some "PT")).length = 30 ∧
    ((List.range 41).filter (fun c => chairNationality c = some "BR")).length = 10 := by decide

/-! ## DL 357/1984 art. 8 -/

/-- Correspondent categories of art. 8 n.º 1. -/
inductive CorrCategory | portuguese | brazilian | lusophone | other

/-- Source: DL 357/1984 [corpo] art. 8 n.º 1 (vigor 1995-07-23). Correspondent quotas (overall ≤ 190). -/
def corrQuota : CorrCategory → Nat
  | .portuguese => 80 | .brazilian => 20 | .lusophone => 10 | .other => 80

def corrCountsOk (p b l o : Nat) : Prop :=
  p ≤ corrQuota .portuguese ∧ b ≤ corrQuota .brazilian ∧ l ≤ corrQuota .lusophone ∧ o ≤ corrQuota .other ∧
  p + b + l + o ≤ 190

/-- The quotas sum exactly to 190, so the overall cap adds nothing. -/
theorem art8_quotas_sum (p b l o : Nat) (h : p ≤ 80 ∧ b ≤ 20 ∧ l ≤ 10 ∧ o ≤ 80) : corrCountsOk p b l o := by
  simp only [corrCountsOk, corrQuota]; omega

/-! ## DL 357/1984 art. 10 -/

/-- Source: DL 357/1984 [corpo] art. 10 n.º 1 (vigor 1995-07-23). A correspondent residing in the country who, without
justified reason, takes no part for more than three consecutive years becomes supernumerary. -/
def becomesSupernumerary (residesInCountry unjustified : Bool) (absentSince today : Date) : Prop :=
  residesInCountry = true ∧ unjustified = true ∧ addMonths absentSince 36 < today

/-- Absent since 10 January 2023: supernumerary from 11 January 2026 on. -/
example : ¬ becomesSupernumerary true true ⟨2023, 1, 10⟩ ⟨2026, 1, 10⟩ ∧
    becomesSupernumerary true true ⟨2023, 1, 10⟩ ⟨2026, 1, 11⟩ := by
  unfold becomesSupernumerary
  decide

/-- Source: DL 357/1984 [corpo] art. 10 n.º 2 (vigor 1995-07-23). A supernumerary may re-enter the former category if
active again within the following two years. -/
def mayReenter (monthsSinceSupernumerary : Nat) (resumedActivity : Bool) : Prop :=
  resumedActivity = true ∧ monthsSinceSupernumerary ≤ 24

/-- Source: DL 357/1984 [corpo] art. 10 n.os 4-5 (vigor 1995-07-23). A member residing in Lisbon absent for three
uninterrupted years without justification (own initiative or within 30 days of the council's request) tacitly
renounces and can never be readmitted. -/
def tacitRenunciation (residesInLisbon unjustified : Bool) (absentSince today : Date) : Prop :=
  residesInLisbon = true ∧ unjustified = true ∧ addMonths absentSince 36 ≤ today

/-- For a Lisbon resident, renunciation (n.º 4) is triggered whenever the supernumerary rule (n.º 1) is. -/
theorem art10_lisbon_renunciation_first (u : Bool) (since today : Date) :
    becomesSupernumerary true u since today → tacitRenunciation true u since today := by
  unfold becomesSupernumerary tacitRenunciation
  intro ⟨_, hu, hm⟩
  exact ⟨rfl, hu, Nat.le_of_lt hm⟩

/-! ## DL 357/1984 art. 13 -/

/-- Source: DL 357/1984 [corpo] art. 13 n.os 1-2 (vigor 1995-07-23). The restricted assembly hears the proposal
within 15 days of delivery (or of drafting, if the council proposes); the vote session is at least 15 days later. -/
def art13TimingOk (delivered firstSession voteSession : Date) : Prop :=
  firstSession ≤ delivered.addDays 15 ∧ firstSession.addDays 15 ≤ voteSession

/-- Source: DL 357/1984 [corpo] art. 13 n.º 4 (vigor 1995-07-23). A proposal passes with at least two thirds of the
votes cast; secret ballot except for honorary president, merit or honorary members and benefactor title. -/
def proposalApproved (yes cast : Nat) : Prop := 3 * yes ≥ 2 * cast

instance (y c : Nat) : Decidable (proposalApproved y c) := by unfold proposalApproved; exact inferInstance

def secretBallotRequired (honoraryPresidentOrMeritOrHonoraryOrBenefactor : Bool) : Bool :=
  !honoraryPresidentOrMeritOrHonoraryOrBenefactor

/-- With 40 votes cast, 27 are needed; 26 fail. -/
theorem art13_forty_votes : proposalApproved 27 40 ∧ ¬ proposalApproved 26 40 := by decide

/-! ## DL 357/1984 art. 34 -/

/-- Offices of the academic council (art. 34 n.º 1). -/
inductive Office | president | vicePresident | secretaryGeneral | viceSecretaryGeneral | member

/-- Source: DL 357/1984 [corpo] art. 34 n.º 1 (vigor 1995-07-23). Seats per office: president, 2 vice-presidents,
secretary-general, vice-secretary-general, 2 members. -/
def seats : Office → Nat
  | .president => 1 | .vicePresident => 2 | .secretaryGeneral => 1 | .viceSecretaryGeneral => 1 | .member => 2

/-- Source: DL 357/1984 [corpo] art. 34 n.º 2 (vigor 1995-07-23). Offices a) and b) only for full members residing in
the Lisbon district. -/
def officeEligible (o : Office) (fullMember residesLisbonDistrict : Bool) : Bool :=
  match o with
  | .member => true
  | _ => fullMember && residesLisbonDistrict

/-- Source: DL 357/1984 [corpo] art. 34 n.º 3 (vigor 1995-07-23). Elected every three years, in a session called at
least 15 days before the end of the council's term (earlier if the date falls in holidays). -/
def electionTimely (termEnd election : Date) : Prop := election.addDays 15 ≤ termEnd

end Law.Acts.Varios.P1836
