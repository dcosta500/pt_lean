import Law.Common

/-!
# Varios batch 1849: DL 213/2012 (social-security debt agreements), DL 132/2013 (Conselho Nacional de Cultura),
# DL 34/2020 (cable installations and lifts), DL 61/2022 (Executive Directorate of the SNS), Lei 28/2006 (valid
# transport ticket: offences, coimas)

## Articles formalized
* DL 213/2012 [corpo] art. 2-A (agreements for contracting-entity and excessive-turnover contributions; three months
  from notification; coverage), art. 3 (debt not referred for coercive collection; no debt in coercive collection
  for art. 2 n.º 1 and art. 2-A; one art. 2 n.º 1 agreement per 12 months from the end of the previous one), art. 4
  (whole debt plus interest; at most 6 equal instalments, 12 above 3 060 € / 15 300 €), art. 8 (art. 7 deferred
  payment: at most 12 instalments, no late interest, referral to the IGFSS on one missed instalment).
* DL 132/2013 [corpo] art. 6 (three-year mandate except ex officio members; replacement rules), art. 7 (regulations by
  two thirds of members present with a vote; homologation), art. 8 (quorum: majority of members; simple majority of
  voters, president's casting vote), art. 15 (at most 10 personalities; delegation without subdelegation;
  representation by mandatário except the personalities).
* DL 34/2020 [decreto] art. 1 (scope; definitions of ascensor (> 15º) and funicular (< 90º); historic installations
  in service before 1986-01-01), art. 3 (prior authorisation of construction and significant modifications; 90-day
  decision), art. 4 (prior authorisation of entry into service: documents, independent body, inspection; 90 days),
  art. 5 (declaration of conformity when the operator is unknown; 60 days; does not replace art. 4), art. 10
  (three-yearly verification; suspension of at most six months, then revocation), art. 11 (change of operator;
  90 days).
* DL 61/2022 [anexo] art. 5 (three-year mandate, at most three consecutive renewals; non-delegable competences),
  art. 6 (management board: director plus up to five members; same mandate rule; dissolved with the director),
  art. 16 (non-public-function staff at most 25 % of total staff).
* Lei 28/2006 [corpo] art. 7 (grave/simple offences; coima frames 120-350 € and 250-700 €; reductions 75 % / 40 %;
  seizure of the ticket; coima replaces the fare), art. 8 (notification at the autuação, refusal irrelevant; auto
  proves until contrary proof), art. 9-A (voluntary payment: immediately or within 15 business days, at the
  minimum reduced by 50 %; written defence within 15 business days, decision within 15 business days; archival or
  forwarding), art. 10-A (three-year prescription; no seizure of goods for simple offences), art. 11 (60/30/10 and
  40/20/20/10/10 distributions), art. 13 (concession contracts adapted within 120 days of publication).

Triaged (organisational): DL 132/2013 art. 5.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Coima reductions and distributions are exact in the
  cases computed; distribution shares are kept in units of 10⁻⁵ cent (`scaled`).
* "No prazo de N dias a contar de X" / "N dias após X": last day X + N calendar days. Months and years are calendar
  months (`addMonths`, day clamped). Business days (Lei 28/2006 art. 9-A) are business-day ordinals (`Nat`): the
  holiday calendar is outside the text.
* Lei 28/2006 publication date 2006-07-04 is the DB header date; art. 16 (entry into force, read from the DB) is
  encoded locally to relate it to art. 13.
* Lei 28/2006 art. 7 n.º 3: "percursos urbanos e regionais até 50 km" read with the 50 km limit
  applying to both urban and regional rail routes; whether it also binds urban routes does not
  change the finding below, which uses a regional route.
* Lei 28/2006 art. 7 n.º 2 a): simple iff the title is a pass (monthly, 30-day, subscription), or an occasional
  title not validated from the second boarding of the same trip; other unvalidated titles fall under n.º 1 d).
* Lei 28/2006 art. 9-A n.º 2: "o mínimo" is the minimum of the applicable frame after any art. 7 n.º 5 reduction.
* DL 213/2012 art. 4 n.º 2 "pode ser alargado": the 12-instalment ceiling is a maximum available above the
  thresholds, not an entitlement; "superior a" is strict.
* DL 132/2013 art. 7 "dois terços" read as at least two thirds of those present with a vote.
* DL 61/2022 art. 5 n.º 8 "até ao limite máximo de três renovações consecutivas": at most four consecutive terms.
* Judgement facts ("modificações significativas", "reconhecido mérito", requirements met) are `Bool` inputs.

## Findings
* Lei 28/2006 [corpo] art. 7 n.os 3 e 4 (depends on the reading): n.º 3 covers rail only «em
  percursos urbanos e regionais até 50 km» and n.º 4 only «comboios inter-regionais e de longo
  curso». If n.º 4 covers only the trains it names, an offence committed on a regional (not
  inter-regional) train on a route longer than 50 km has no coima frame at all
  (`art7_regional_over_50km_no_frame`), although it is still an offence under n.º 1
  (`art7_regional_over_50km_is_offence`). If the two numbers divide all rail transport between them,
  so that n.º 4 takes whatever exceeds 50 km, the frame is that of n.º 4 and the defect disappears.
  `art7BaseFrame` encodes the first reading; no definition encodes the second.
* DL 213/2012 [corpo] art. 2-A n.º 2 (depends on the reading): n.º 1 allows agreements for two
  sources of debt (a) contracting entity, b) excessive-turnover additional contribution), but the
  deadline runs only «a contar da data da notificação do apuramento da entidade contratante», and
  n.º 3 defines coverage only by the entity-qualification process. If n.º 2 binds only case a), a b)
  agreement has no application deadline (`art2A_turnover_no_deadline`), while an a) agreement filed
  one day late is refused (`art2A_contracting_late_refused`). If the three months apply to both
  debts, by analogy, or if the law chose to set no deadline for b), the defect disappears.
  `art2ARequestTimely` encodes the first reading; no definition encodes the extension to b).

## Notes (not findings)
* DL 213/2012 art. 4 n.º 1 b) says the number of instalments must «não exceda seis meses» (instalments counted in
  months): a drafting slip, read as six monthly instalments.
* DL 213/2012 art. 8 n.º 2 (no late interest) does not clash with art. 4 n.º 1 a) (interest included): art. 4
  covers the plans of the preceding articles only, art. 8 the art. 7 deferred payments.
* Lei 28/2006 art. 7 n.º 5: a repeat offender who is not legally a "reincidente" fits neither a) nor b); the text
  gives no reduction for that case (`art7SimpleFrame` returns `none`). "Reincidência" is not defined in the batch.
* Lei 28/2006 art. 11: a coima paid after the file is forwarded (art. 9-A n.º 5) but before the AT opens the
  process fits neither n.º 1 nor n.º 3. Both distributions add up to 100 % (`art11_sums`).
* Lei 28/2006 art. 13 deadline falls on the day the rest of the law enters into force under art. 16
  (`art13_deadline_eq_entry_into_force`).
* DL 34/2020 art. 1 n.º 4: an urban cable-hauled rail system inclined between 15º and 90º can meet both the ascensor
  (a) i)) and the funicular definition (`art1_ascensor_funicular_overlap`); the text does not say which regime
  prevails.

## Left out
The content of the EU Regulation 2016/424, the CRC, the RGIT art. 75, the EGP arts. 12-13, the Estatuto do SNS and
DL 309/2009 (inputs). DL 132/2013 art. 15 n.º 1 a)-u) lists the plenary members by office: only the cap of v) and
the representation rule are encoded.
-/

namespace Law.Acts.Varios.P1849

open Law

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `d` is on or before the last day `last`. -/
def onOrBefore (d last : Date) : Bool := decide (d.toDays ≤ last.toDays)

/-! ## DL 213/2012 art. 2-A — agreements for contracting-entity and turnover contributions -/

inductive DebtSource2A | contractingEntity | excessiveTurnover
  deriving DecidableEq, Repr

/-- Source: DL 213/2012 [corpo] art. 2-A n.º 1 (vigor 2020-04-01). Deferred payment by agreement for legal persons and individuals with business activity, for contributions assessed as contracting entity or as excessive-turnover additional contribution. -/
def art2AEligibleDebtor (legalPerson individualWithBusiness : Bool) : Bool := legalPerson || individualWithBusiness

/-- Source: DL 213/2012 [corpo] art. 2-A n.º 2 (vigor 2020-04-01). The request must be made within three months of the notification of the contracting-entity assessment; the text sets no deadline for case b) (`true` = timely). -/
def art2ARequestTimely (src : DebtSource2A) (notification request : Date) : Bool :=
  match src with
  | .contractingEntity => onOrBefore request (addMonths notification 3)
  | .excessiveTurnover => true

/-- Source: DL 213/2012 [corpo] art. 2-A n.º 3 (vigor 2020-04-01). The agreement covers the contributions of the qualification process immediately before the request plus late interest due and falling due until full payment. -/
def art2ACovers (contributionsLastProcess interestToDate interestUntilPayment covered : Cents) : Bool :=
  decide (covered = contributionsLastProcess + interestToDate + interestUntilPayment)

/-- Finding (depends on the reading): if art. 2-A n.º 2 binds only case a), a turnover-contribution
agreement is timely however late it is requested. If the three months apply to both cases, it is
not. -/
theorem art2A_turnover_no_deadline (n r : Date) : art2ARequestTimely .excessiveTurnover n r = true := rfl

/-- The other side of the finding: in case a), a request filed one day after the three months is
refused. -/
theorem art2A_contracting_late_refused :
    art2ARequestTimely .contractingEntity ⟨2024, 1, 15⟩ ⟨2024, 4, 16⟩ = false ∧
    art2ARequestTimely .contractingEntity ⟨2024, 1, 15⟩ ⟨2024, 4, 15⟩ = true := by decide

/-! ## DL 213/2012 art. 3 — access conditions -/

inductive AgreementKind | art2n1 | art2n2 | art2A | other
  deriving DecidableEq, Repr

/-- Source: DL 213/2012 [corpo] art. 3 n.os 1 e 2 (vigor 2020-04-01). The debt must not be referred for coercive collection; for art. 2 n.º 1 and art. 2-A agreements the contributor must also have no contribution debt in coercive collection (judicial or extrajudicial conciliation). -/
def art3DebtConditions (k : AgreementKind) (debtReferred otherDebtInCoerciveCollection : Bool) : Bool :=
  !debtReferred && (match k with
    | .art2n1 | .art2A => !otherDebtInCoerciveCollection
    | _ => true)

/-- Source: DL 213/2012 [corpo] art. 3 n.º 3 (vigor 2020-04-01). An art. 2 n.º 1 agreement only once per 12 months, counted from the end or resolution of the previous one. -/
def art3FrequencyOk (k : AgreementKind) (previousEnd : Option Date) (authorisation : Date) : Bool :=
  match k, previousEnd with
  | .art2n1, some e => decide ((addMonths e 12).toDays ≤ authorisation.toDays)
  | _, _ => true

/-- Source: DL 213/2012 [corpo] art. 3 (vigor 2020-04-01). All access conditions together. -/
def art3Access (k : AgreementKind) (debtReferred otherDebt : Bool) (previousEnd : Option Date) (auth : Date) : Bool :=
  art3DebtConditions k debtReferred otherDebt && art3FrequencyOk k previousEnd auth

/-- The 12-month bar binds only art. 2 n.º 1 agreements: an art. 2-A agreement the day after a previous one ends is not barred. -/
theorem art3_frequency_only_art2n1 (e a : Date) : art3FrequencyOk .art2A (some e) a = true := rfl

/-! ## DL 213/2012 art. 4 — instalment plan -/

inductive PersonType | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 213/2012 [corpo] art. 4 n.º 2 (vigor 2016-07-01). Thresholds above which 12 instalments may be allowed: 3 060 € (individuals), 15 300 € (legal persons). -/
def art4Threshold : PersonType → Cents
  | .singular => 306000
  | .coletiva => 1530000

/-- Source: DL 213/2012 [corpo] art. 4 n.os 1 b) e 2 (vigor 2016-07-01). Maximum number of equal instalments: 6, or up to 12 when the total debt is above the threshold. -/
def art4MaxInstalments (p : PersonType) (totalDebt : Cents) : Nat :=
  if totalDebt > art4Threshold p then 12 else 6

/-- Source: DL 213/2012 [corpo] art. 4 n.º 1 (vigor 2016-07-01). A valid plan: `n` equal instalments of `amount` paying the whole debt plus late interest due and falling due, within the maximum. -/
def art4PlanValid (p : PersonType) (debt interest : Cents) (n : Nat) (amount : Cents) : Bool :=
  decide (1 ≤ n) && decide (n ≤ art4MaxInstalments p debt) && decide ((n : Int) * amount = debt + interest)

theorem art4_max_monotone (p : PersonType) (a b : Cents) (h : a ≤ b) :
    art4MaxInstalments p a ≤ art4MaxInstalments p b := by
  unfold art4MaxInstalments
  unfold Cents at *
  by_cases h1 : a > art4Threshold p <;> by_cases h2 : b > art4Threshold p <;> simp [h1, h2] <;> omega

/-- Cliff: one cent more than the threshold doubles the maximum number of instalments. -/
theorem art4_cliff (p : PersonType) :
    art4MaxInstalments p (art4Threshold p) = 6 ∧ art4MaxInstalments p (art4Threshold p + 1) = 12 := by
  cases p <;> decide

/-! ## DL 213/2012 art. 8 — art. 7 deferred payment -/

/-- Source: DL 213/2012 [corpo] art. 8 n.os 1 e 2 (vigor 2020-04-01). An art. 7 agreement: at most 12 monthly instalments and no late interest charged. -/
def art8AgreementValid (n : Nat) (interestCharged : Cents) : Bool := decide (1 ≤ n ∧ n ≤ 12) && decide (interestCharged = 0)

/-- Source: DL 213/2012 [corpo] art. 8 n.º 3 (vigor 2020-04-01). Failure to pay any one instalment sends the amount owed to the IGFSS for coercive collection. -/
def art8ReferredToIGFSS (instalmentsPaid : List Bool) : Bool := instalmentsPaid.any (· = false)

/-! ## DL 132/2013 arts. 6, 7, 8, 15 — Conselho Nacional de Cultura -/

/-- Source: DL 132/2013 [corpo] art. 6 n.º 1 (vigor 2026-09-08). End of the mandate: three years after designation, except for the plenary president, section presidents and ex officio members (no fixed term); renunciation is possible at any time. -/
def art6MandateEnd (exOfficioOrPresident : Bool) (designation : Date) (renounced : Option Date) : Option Date :=
  match renounced with
  | some r => if exOfficioOrPresident then some r
              else if r.toDays ≤ (addYears designation 3).toDays then some r else some (addYears designation 3)
  | none => if exOfficioOrPresident then none else some (addYears designation 3)

/-- Source: DL 132/2013 [corpo] art. 6 n.º 2 a) e c) (vigor 2026-09-08). On a vacancy of the 1st-degree post, the legal substitute represents until the new holder is designated; personalities proposed by the outgoing holder stay until a new designation. -/
def art6Representative (vacant newHolderDesignated : Bool) : String :=
  if vacant && !newHolderDesignated then "substituto legal" else "titular do cargo"

/-- Source: DL 132/2013 [corpo] art. 7 n.º 1 (vigor 2026-09-08). Regulations and their amendments: qualified majority of two thirds of the members present with a vote. -/
def art7RegulationApproved (votesFor presentVoters : Nat) : Bool := decide (3 * votesFor ≥ 2 * presentVoters)

/-- Source: DL 132/2013 [corpo] art. 7 n.º 2 (vigor 2026-09-08). Approval and amendment of regulations take effect with homologation by the culture minister. -/
def art7RegulationEffective (approved homologated : Bool) : Bool := approved && homologated

/-- Source: DL 132/2013 [corpo] art. 8 n.º 1 (vigor 2026-09-08). Quorum: a majority of the members present. -/
def art8Quorum (members present : Nat) : Bool := decide (2 * present > members)

/-- Source: DL 132/2013 [corpo] art. 8 n.º 2 (vigor 2026-09-08). Simple majority of voters; on a tie the president's vote decides. -/
def art8Passed (votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  if votesFor = votesAgainst then presidentFor else decide (votesFor > votesAgainst)

/-- With quorum, a regulation needs the votes of more than one third of all members. -/
theorem art7_8_regulation_needs_third (members present votesFor : Nat)
    (hq : art8Quorum members present = true) (hr : art7RegulationApproved votesFor present = true) :
    3 * votesFor > members := by
  simp [art8Quorum, art7RegulationApproved] at hq hr
  omega

inductive PlenaryCategory | byOffice | personality
  deriving DecidableEq, Repr

/-- Source: DL 132/2013 [corpo] art. 15 n.º 1 v) (vigor 2026-09-08). At most 10 personalities of recognised merit, designated by published despacho. -/
def art15PersonalitiesOk (n : Nat) (published : Bool) : Bool := decide (n ≤ 10) && (n == 0 || published)

/-- Source: DL 132/2013 [corpo] art. 15 n.º 2 (vigor 2026-09-08). The minister may delegate representation in another government member with culture competences, without subdelegation. -/
def art15DelegationValid (delegateIsCultureMinister isSubdelegation : Bool) : Bool :=
  delegateIsCultureMinister && !isSubdelegation

/-- Source: DL 132/2013 [corpo] art. 15 n.º 4 (vigor 2026-09-08). Every member except the v) personalities may exceptionally be represented by a mandatário designated for that meeting. -/
def art15MayBeRepresented : PlenaryCategory → Bool
  | .byOffice => true
  | .personality => false

/-! ## DL 34/2020 art. 1 — scope and definitions -/

/-- Source: DL 34/2020 [decreto] art. 1 n.º 4 a) (vigor 2026-11-12). Ascensor: urban public passenger lift with fixed frequencies, timetables and fares, either (i) cabin on rigid guides inclined more than 15º, or (ii) defined path used outside built structures. -/
def art1IsAscensor (urbanPublicScheduled rigidGuides : Bool) (inclinationDeg : Nat) (definedPathOutdoors : Bool) : Bool :=
  urbanPublicScheduled && ((rigidGuides && decide (inclinationDeg > 15)) || definedPathOutdoors)

/-- Source: DL 34/2020 [decreto] art. 1 n.º 4 b) (vigor 2026-11-12). Funicular: cable-hauled vehicles on rails, inclined below 90º, fixed drive, safety resting on cable-track-vehicle. -/
def art1IsFunicular (onRails cableFixedDrive : Bool) (inclinationDeg : Nat) : Bool :=
  onRails && cableFixedDrive && decide (inclinationDeg < 90)

theorem art1_ascensor_funicular_overlap :
    art1IsAscensor true true 20 false = true ∧ art1IsFunicular true true 20 = true := by decide

/-- Source: DL 34/2020 [decreto] art. 1 n.º 2 b) (vigor 2026-11-12). Adapted regime: historic installations (DL 309/2009) in service before 1986-01-01, still operating and without an entry-into-service authorisation. -/
def art1HistoricAdapted (classifiedHistoric : Bool) (enteredService : Date) (operating authorised : Bool) : Bool :=
  classifiedHistoric && decide (enteredService.toDays < (Date.toDays ⟨1986, 1, 1⟩)) && operating && !authorised

/-- Source: DL 34/2020 [decreto] art. 1 n.º 3 (vigor 2026-11-12). Scope: new installations, modifications needing a new authorisation, and subsystems and safety components, for cable installations and for ascensores. -/
def art1InScope (cableOrAscensor newOrModifiedNeedingAuth orSubsystemComponent : Bool) : Bool :=
  cableOrAscensor && (newOrModifiedNeedingAuth || orSubsystemComponent)

/-! ## DL 34/2020 arts. 3, 4, 5, 11 — authorisations and deadlines -/

/-- Source: DL 34/2020 [decreto] art. 3 n.os 1 e 7 (vigor 1900-01-01). Construction, and changes that may materially affect fitness, capacity or safety, need prior IMT authorisation. -/
def art3NeedsAuthorisation (newConstruction materiallyAffectsSafety : Bool) : Bool :=
  newConstruction || materiallyAffectsSafety

/-- Source: DL 34/2020 [decreto] art. 3 n.os 2 a 4 (vigor 1900-01-01). Authorisation conditions: project meets essential requirements, project and test plan filed, conformity checked by an independent body accepted by the IMT. -/
def art3Authorisable (meetsRequirements projectFiled testPlanFiled independentBodyAccepted : Bool) : Bool :=
  meetsRequirements && projectFiled && testPlanFiled && independentBodyAccepted

/-- Source: DL 34/2020 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The IMT decides within 90 days of receiving the last information or complementary document. -/
def art3DecisionDeadline (lastInfo : Date) : Date := lastInfo.addDays 90

/-- Documents of art. 4 n.º 2 a)-f). -/
structure Art4Dossier where
  safetyAnalysisAndReport : Bool
  ownerDeclaration : Bool
  conformityDocs : Bool
  technicalDossier : Bool
  euDeclarations : Bool
  capacityAndInsurance : Bool
  deriving Repr

/-- Source: DL 34/2020 [decreto] art. 4 n.os 1 a 4 (vigor 1900-01-01). Entry into service of new or significantly modified installations: prior authorisation, issued after full dossier, independent body accepted by the IMT, and IMT inspection. -/
def art4Authorisable (d : Art4Dossier) (independentBodyAccepted inspectionPassed : Bool) : Bool :=
  d.safetyAnalysisAndReport && d.ownerDeclaration && d.conformityDocs && d.technicalDossier &&
  d.euDeclarations && d.capacityAndInsurance && independentBodyAccepted && inspectionPassed

/-- Source: DL 34/2020 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Decision within 90 days of the last information. -/
def art4DecisionDeadline (lastInfo : Date) : Date := lastInfo.addDays 90

/-- Source: DL 34/2020 [decreto] art. 5 n.os 1 a 3 (vigor 1900-01-01). Declaration of conformity: installation finished, operator unknown, requested by the owner, independent body accepted; issued within 60 days of the last information. -/
def art5DeclarationAvailable (finished operatorUnknown requestedByOwner independentBodyAccepted : Bool) : Bool :=
  finished && operatorUnknown && requestedByOwner && independentBodyAccepted

def art5Deadline (lastInfo : Date) : Date := lastInfo.addDays 60

/-- Source: DL 34/2020 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The declaration does not dispense the art. 4 authorisation: entry into service depends only on the latter. -/
def art5MayEnterService (_declarationIssued art4Authorised : Bool) : Bool := art4Authorised

theorem art5_declaration_not_enough : art5MayEnterService true false = false := rfl

/-- Source: DL 34/2020 [decreto] art. 11 (vigor 1900-01-01). A new operator may operate only after the IMT verifies technical capacity and civil-liability cover; decision within 90 days of the last information. -/
def art11NewOperatorMayOperate (sameAsAtEntry imtVerified : Bool) : Bool := sameAsAtEntry || imtVerified

def art11Deadline (lastInfo : Date) : Date := lastInfo.addDays 90

/-! ## DL 34/2020 art. 10 — operation -/

/-- Source: DL 34/2020 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Verification for continued service every three years, after inspection. -/
def art10NextVerification (last : Date) : Date := addYears last 3

inductive OperationStatus | active | suspended | revoked
  deriving DecidableEq, Repr

/-- Source: DL 34/2020 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Breach found: operation suspended until conditions are restored, at most six months, else the authorisation is revoked. -/
def art10Status (breachFound : Option Date) (restored : Option Date) (now : Date) : OperationStatus :=
  match breachFound with
  | none => .active
  | some s =>
    let limit := addMonths s 6
    match restored with
    | some r => if r.toDays ≤ limit.toDays then (if r.toDays ≤ now.toDays then .active else .suspended)
                else (if now.toDays ≤ limit.toDays then .suspended else .revoked)
    | none => if now.toDays ≤ limit.toDays then .suspended else .revoked

theorem art10_revoked_after_six_months :
    art10Status (some ⟨2025, 1, 31⟩) none ⟨2025, 7, 31⟩ = .suspended ∧
    art10Status (some ⟨2025, 1, 31⟩) none ⟨2025, 8, 1⟩ = .revoked := by decide

/-! ## DL 61/2022 arts. 5, 6, 16 — Executive Directorate of the SNS -/

/-- Source: DL 61/2022 [anexo] art. 5 n.º 8 (vigor 2023-11-08). Three-year mandate, renewable up to three consecutive renewals: term number `k` (1-based) is allowed iff k ≤ 4. -/
def art5TermAllowed (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 4)

/-- Source: DL 61/2022 [anexo] art. 5 n.º 8 (vigor 2023-11-08). End of the k-th consecutive term (the holder stays until a successor is designated). -/
def art5TermEnd (start : Date) (k : Nat) : Date := addYears start (3 * k)

theorem art5_max_twelve_years (k : Nat) (h : art5TermAllowed k = true) : 3 * k ≤ 12 := by
  simp [art5TermAllowed] at h; omega

inductive DirectorCompetence | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DL 61/2022 [anexo] art. 5 n.º 7 (vigor 2023-11-08). Competences delegable in a management-board member: all except n.º 4 a) to c), e) and f). -/
def art5Delegable : DirectorCompetence → Bool
  | .a | .b | .c | .e | .f => false
  | _ => true

/-- Source: DL 61/2022 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Management board: the executive director plus up to five members. -/
def art6BoardSizeOk (otherMembers : Nat) : Bool := decide (otherMembers ≤ 5)

/-- Source: DL 61/2022 [anexo] art. 6 n.os 4 e 5 (vigor 1900-01-01). Board members' terms: three years, at most three consecutive renewals, following the director's mandate; the board dissolves when the director leaves (members stay until replaced). -/
def art6BoardTermAllowed (k : Nat) (directorInOffice : Bool) : Bool := art5TermAllowed k && directorInOffice

/-- Source: DL 61/2022 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Staff not in public functions at most 25 % of the total, at every moment. -/
def art16StaffOk (nonPublic total : Nat) : Bool := decide (4 * nonPublic ≤ total)

/-! ## Lei 28/2006 art. 7 — offences and coimas -/

inductive Offence
  | noTicket | refusal | invalidForRoute
  | unvalidated (isPass : Bool) (fromSecondBoarding : Bool)
  | expired | reductionNoProof | nominativeNotOwn | nominativeMissingElements | adulterated | subscriberNumber
  | damagedNominative
  deriving DecidableEq, Repr

/-- Source: Lei 28/2006 [corpo] art. 7 n.os 1 e 2 (vigor 2017-09-13). Simple offences: unvalidated passes or occasional titles unvalidated from the second boarding (n.º 2 a)), damaged nominative title (n.º 2 b)); all others grave. -/
def art7IsSimple : Offence → Bool
  | .unvalidated p s => p || s
  | .damagedNominative => true
  | _ => false

/-- Source: Lei 28/2006 [corpo] art. 7 n.º 6 (vigor 2017-09-13). Immediate seizure of the title for n.º 1 f) to j) and n.º 2 b). -/
def art7Seizure : Offence → Bool
  | .reductionNoProof | .nominativeNotOwn | .nominativeMissingElements | .adulterated | .subscriberNumber
  | .damagedNominative => true
  | _ => false

inductive TransportMode
  | bus | trolleybus | tram | river | metro | lightMetro | cable
  | urbanRail | regionalRail | interRegionalTrain | longDistanceTrain
  deriving DecidableEq, Repr

/-- Source: Lei 28/2006 [corpo] art. 7 n.os 3 e 4 (vigor 2017-09-13). Base coima frame (cents): 120-350 € in road, river, metro, cable and rail up to 50 km urban/regional routes; 250-700 € in inter-regional and long-distance trains; `none` where no frame applies. -/
def art7BaseFrame (m : TransportMode) (routeKm : Nat) : Option (Cents × Cents) :=
  match m with
  | .urbanRail | .regionalRail => if routeKm ≤ 50 then some (12000, 35000) else none
  | .interRegionalTrain | .longDistanceTrain => some (25000, 70000)
  | _ => some (12000, 35000)

inductive History | first | reincident | otherRepeat
  deriving DecidableEq, Repr

/-- Source: Lei 28/2006 [corpo] art. 7 n.º 5 (vigor 2017-09-13). Reduction for simple offences (milli-percent): 75 % for a first offence, 40 % on reincidence; `none` where the text gives none. -/
def art7Reduction : History → Option Rate
  | .first => some 75000
  | .reincident => some 40000
  | .otherRepeat => none

/-- Source: Lei 28/2006 [corpo] art. 7 n.os 3 a 5 (vigor 2017-09-13). Applicable frame (cents) for an offence: base frame, reduced for simple offences. -/
def art7Frame (o : Offence) (m : TransportMode) (km : Nat) (h : History) : Option (Cents × Cents) :=
  match art7BaseFrame m km with
  | none => none
  | some (lo, hi) =>
    if art7IsSimple o then
      match art7Reduction h with
      | some r => some (lo * (100000 - r) / 100000, hi * (100000 - r) / 100000)
      | none => none
    else some (lo, hi)

/-- The simple-offence frame alone (for the n.º 5 note). -/
def art7SimpleFrame (m : TransportMode) (km : Nat) (h : History) : Option (Cents × Cents) :=
  art7Frame .damagedNominative m km h

/-- Source: Lei 28/2006 [corpo] art. 7 n.º 8 (vigor 2017-09-13). Paying the coima dispenses paying the fare owed. -/
def art7FareDue (coimaPaid : Bool) (fare : Cents) : Cents := if coimaPaid then 0 else fare

theorem art7_frames_table :
    art7Frame .noTicket .bus 0 .first = some (12000, 35000) ∧
    art7Frame .damagedNominative .bus 0 .first = some (3000, 8750) ∧
    art7Frame .damagedNominative .bus 0 .reincident = some (7200, 21000) ∧
    art7Frame .damagedNominative .longDistanceTrain 0 .first = some (6250, 17500) ∧
    art7Frame .damagedNominative .longDistanceTrain 0 .reincident = some (15000, 42000) := by decide

/-- Finding (depends on the reading): if n.º 4 covers only the trains it names, a regional train on
a route over 50 km has no coima frame. If n.º 4 takes whatever exceeds 50 km, it has the frame of
n.º 4. -/
theorem art7_regional_over_50km_no_frame (o : Offence) (h : History) (km : Nat) (hk : 50 < km) :
    art7Frame o .regionalRail km h = none := by
  have : ¬ km ≤ 50 := by omega
  simp [art7Frame, art7BaseFrame, this]

/-- ... although travelling without a ticket there is still a grave offence. -/
theorem art7_regional_over_50km_is_offence : art7IsSimple .noTicket = false := rfl

/-- Simple-offence frames (both reductions) stay strictly below the grave frame, for every mode (short route). -/
theorem art7_simple_below_grave :
    [History.first, .reincident].all (fun h =>
      [TransportMode.bus, .trolleybus, .tram, .river, .metro, .lightMetro, .cable, .urbanRail, .regionalRail,
        .interRegionalTrain, .longDistanceTrain].all (fun m =>
        match art7Frame .damagedNominative m 0 h, art7Frame .noTicket m 0 h with
        | some (lo, hi), some (glo, ghi) => decide (lo < glo ∧ hi < ghi)
        | _, _ => false)) = true := by decide

/-! ## Lei 28/2006 arts. 8 and 9-A — notification and voluntary payment -/

/-- Source: Lei 28/2006 [corpo] art. 8 n.os 6 e 7 (vigor 2017-09-13). Notification happens at the autuação by delivery of the payment notice; refusing it does not prevent the process (the notification date stays the autuação date). -/
def art8NotificationDay (autuacao : Date) (_refused : Bool) : Date := autuacao

/-- Source: Lei 28/2006 [corpo] art. 8 n.º 2 (vigor 2017-09-13). The auto proves the facts witnessed by the agent unless proven otherwise. -/
def art8FactsProven (contraryProof : Bool) : Bool := !contraryProof

/-- Source: Lei 28/2006 [corpo] art. 9-A n.º 2 (vigor 2017-09-13). Voluntary payment = minimum of the applicable frame reduced by 50 %. -/
def art9AVoluntaryAmount (frameMin : Cents) : Cents := frameMin * 50000 / 100000

inductive Art9AStep | payAgent | payOperator | defence
  deriving DecidableEq, Repr

/-- Source: Lei 28/2006 [corpo] art. 9-A n.º 1 (vigor 2017-09-13). Timeliness in business-day ordinals from notification: immediate payment to the agent, or payment/defence at the operator within 15 business days. -/
def art9ATimely (s : Art9AStep) (notifBD actBD : Nat) : Bool :=
  match s with
  | .payAgent => actBD == notifBD
  | .payOperator | .defence => decide (notifBD ≤ actBD ∧ actBD ≤ notifBD + 15)

/-- Source: Lei 28/2006 [corpo] art. 9-A n.º 1 c) (vigor 2017-09-13). The operator decides the defence within 15 business days of its filing. -/
def art9ADecisionDeadline (defenceBD : Nat) : Nat := defenceBD + 15

inductive Art9AOutcome | archived | forwarded
  deriving DecidableEq, Repr

/-- Source: Lei 28/2006 [corpo] art. 9-A n.os 4 e 5 (vigor 2017-09-13). Timely voluntary payment or a favourable decision archives the file; otherwise the auto (and defence) are forwarded via IMT to the competent entity. -/
def art9AOutcome (paidTimely defenceUpheld : Bool) : Art9AOutcome :=
  if paidTimely || defenceUpheld then .archived else .forwarded

theorem art9A_amounts :
    art9AVoluntaryAmount 12000 = 6000 ∧ art9AVoluntaryAmount 3000 = 1500 ∧
    art9AVoluntaryAmount 6250 = 3125 ∧ art9AVoluntaryAmount 25000 = 12500 := by decide

/-! ## Lei 28/2006 art. 10-A — prescription and collection -/

/-- Source: Lei 28/2006 [corpo] art. 10-A n.º 1 (vigor 2017-09-13). The procedure is extinguished
once three years have passed since the offence.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def art10APrescribed (offence now : Date) : Bool :=
  decide ((addYears offence 3).toDays < now.toDays)

/-- The three years from 10 March 2022 end on 10 March 2025. -/
example :
    art10APrescribed ⟨2022, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    art10APrescribed ⟨2022, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide

/-- Source: Lei 28/2006 [corpo] art. 10-A n.º 2 (vigor 2017-09-13). In coercive collection of coimas for simple offences, seizure of goods (penhora) is barred. -/
def art10ASeizureAllowed (o : Offence) : Bool := !art7IsSimple o

/-! ## Lei 28/2006 art. 11 — distribution of the coima -/

/-- Source: Lei 28/2006 [corpo] art. 11 n.º 1 (vigor 2017-09-13). Voluntary payment to the operator: 60 % State, 30 % operator, 10 % transport fund (milli-percent). -/
def art11VoluntaryShares : List Rate := [60000, 30000, 10000]

/-- Source: Lei 28/2006 [corpo] art. 11 n.º 3 (vigor 2017-09-13). Payment after the AT opens the process: 40 % State, 20 % AT, 20 % operator, 10 % IMT, 10 % fund. -/
def art11ATShares : List Rate := [40000, 20000, 20000, 10000, 10000]

/-- Shares in units of 10⁻⁵ cent. -/
def art11Split (shares : List Rate) (coima : Cents) : List Int := shares.map (scaled coima)

theorem art11_sums : art11VoluntaryShares.sum = 100000 ∧ art11ATShares.sum = 100000 := by
  simp [art11VoluntaryShares, art11ATShares]

theorem art11_split_complete (c : Cents) :
    (art11Split art11VoluntaryShares c).sum = c * 100000 ∧
    (art11Split art11ATShares c).sum = c * 100000 := by
  simp only [art11Split, art11VoluntaryShares, art11ATShares, scaled, List.map, List.sum_cons, List.sum_nil]
  unfold Cents Rate at *
  constructor <;> omega

/-! ## Lei 28/2006 art. 13 — concession contracts -/

/-- Publication date (DB header of Lei 28/2006). -/
def lei28Publication : Date := ⟨2006, 7, 4⟩

/-- Source: Lei 28/2006 [corpo] art. 13 (vigor 1900-01-01). Concession contracts in force adapt within 120 days of publication; failing that, the law applies anyway. -/
def art13AdaptationDeadline : Date := lei28Publication.addDays 120

def art13LawApplies (_adapted : Bool) : Bool := true

/-- Source: Lei 28/2006 [corpo] art. 16 (vigor 1900-01-01). Entry into force 120 days after publication, except art. 13, the day after publication. -/
def art16EntryIntoForce (isArt13 : Bool) : Date :=
  if isArt13 then lei28Publication.addDays 1 else lei28Publication.addDays 120

theorem art13_deadline_eq_entry_into_force :
    art13AdaptationDeadline = art16EntryIntoForce false ∧ art13AdaptationDeadline = ⟨2006, 11, 1⟩ := by
  decide +kernel

end Law.Acts.Varios.P1849
