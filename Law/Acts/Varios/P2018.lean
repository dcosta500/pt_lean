import Law.Common

/-!
# Varios batch 2018: CMVM complaints and mediation (Regulamento da CMVM 2/2016), Banco de Portugal publication
# deadlines (Aviso 6/2003), Azores port operation (DLR 16/1994/A), Azores passenger road transport companies
# (DLR 17/2002/A), Madeira business-support framework 2007–2014 (DLR 22/2007/M), Madeira IDR, IP-RAM
# (DLR 18/2007/M), Azores budget execution rules (DLR 30/2007/A)

## Articles formalized
* Regulamento da CMVM 2/2016 art. 12 (90 business days to conclude the analysis, extendable by up to 90 more for
  special complexity; suspension while an information deadline runs, and for negotiations up to 45 business days),
  art. 16 (notification of the mediation request within 5 business days; mediator chosen by the parties from the
  list, otherwise designated by the board), art. 17 (protocol only when no immediate conciliation; mediation term
  not above 30 days), art. 19 (150 € fee, additional 150–1 000 € on the board's reasoned decision, none for CMVM
  staff, CMVM covers the share of a non-qualified investor without means).
* Aviso do Banco de Portugal 6/2003 art. 4 (publication within 30 days of approval; proof within 10 days).
* DLR 16/1994/A art. 2 (direct operation by the port authority; fish-handling exemption; minimum share capital per
  port, summed and capped at 500 000 €; concessions ≤ 75 years; coima proceeds 60 % / 40 %).
* DLR 17/2002/A art. 3 (minimum capital 9 000 € + 5 000 € per additional vehicle), art. 5 (coima proceeds 20 % /
  80 %, the 20 % going to the Region when the inspecting body is regional), art. 7 (one-year adaptation deadlines).
* DLR 22/2007/M art. 1 and art. 23 (period of application, entry into force the day after publication), art. 15
  (revocation grounds, repayment, 5-year bar for false information), art. 17 (beneficiaries' obligations, 3-year
  document retention after programme closure).
* DLR 18/2007/M art. 11 (fiscal único: designation pool, 5-year mandate renewable once), art. 18-A (Tesoureiro-Chefe
  with ≥ 4 years eligible for financial middle-management posts), art. 19 n.º 3 and art. 20 (60-day deadlines;
  interim structure).
* DLR 30/2007/A art. 2 (5 % cativação and its release), art. 6 (suspension of secondments until 2008-12-31), art. 9
  (active operations ≤ 4 000 000 €), art. 18 (spending-authorisation ceilings), art. 19 (5 % cut in travel abroad;
  no increase in external consultancy), art. 22 (relevance threshold for contractual tax benefits).

## Modelling choices and readings
* Business-day periods (CMVM 2/2016) are counted on a business-day index (opening = day 0); the holiday calendar is
  outside the text. The extension and suspensions are inputs, capped as the text says.
* CMVM art. 12 n.º 3 applies art. 11 n.º 4 (read: lack of a reply does not prejudice the analysis): when the
  negotiation suspension ends, the analysis resumes; encoded only through the 45-day cap.
* CMVM art. 19: «remuneração adicional de 150 Euros a 1.000 Euros» is inclusive at both ends. Fees in cents.
* Aviso 6/2003 art. 4 n.º 2: the 10 days have no stated trigger; read as running from the publication.
* Days are calendar days (`Date.addDays`, start day not counted); months/years use `addMonths` with the day clamped.
* DLR 16/1994/A art. 2 n.º 5: the capital is the sum over the distinct ports applied for, capped at 500 000 €.
  N.º 8: the 60/40 split is kept exact (scaled by milli-percent), no rounding stated.
* DLR 17/2002/A art. 3: a company with no vehicle yet is treated as the single-vehicle case (9 000 €).
* DLR 17/2002/A art. 7, DLR 18/2007/M arts. 19–20: the entry-into-force date is a parameter (the DB vigor of the
  fragment is not necessarily it).
* DLR 22/2007/M: published 2007-12-07 (DB header), so in force from 2007-12-08 until 2014-06-30 inclusive
  (art. 1 «até 30 de junho de 2014»; art. 23 «até junho de 2014» agrees). Arts. 15 and 17 are spent with the act but
  are encoded as rules; interest under art. 15 n.º 3 is left to regulation (parameter).
* DLR 30/2007/A art. 18: «até» is inclusive; the Conselho do Governo has no limit. Art. 19 n.º 1 «reduzidas no
  montante de 5 %» is read as a cut of at least 5 % against the previous year's spending (`prev` is an input).
  Art. 22 «de valor superior a» is strict.

## Findings
None.

## Notes (not findings)
* DLR 16/1994/A art. 2 n.º 5: once Ponta Delgada, Praia da Vitória and Horta are licensed (500 000 €), any further
  port costs no extra capital (`capital_cap_extra_port_free`) — the cap's intended effect.
* CMVM art. 12: without suspensions the analysis may last at most 180 business days (`analysis_max_unsuspended`);
  the information-deadline suspension (n.º 2 a)) has no cap of its own (art. 11 n.º 3 limits those deadlines to
  15 + 5 business days, outside this module).
* DLR 30/2007/A art. 6 and art. 18 n.º 2 tie the act to the 2008 budget year; art. 6 is gated by its own date.
* DLR 30/2007/A art. 22: Pico and Faial are not in the reduced-threshold list of n.º 2.

## Left out
DLR 5/2013/M anexo art. 6 (composition and competences of the board: organisational, triaged).
The national port-operation regime (art. 7 cited by DLR 16/1994/A art. 2 n.º 2), Regulamento (CE) 1828/2006,
Lei 2/2004 and the general eligibility rules for middle-management posts (inputs).
-/

namespace Law.Acts.Varios.P2018

open Law

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Regulamento da CMVM 2/2016 — complaints and mediation -/

/-- Inputs of a complaint analysis, in business days. -/
structure ComplaintAnalysis where
  /-- extension granted for special complexity (business days); only counted when `specialComplexity` -/
  extension : Nat
  specialComplexity : Bool
  /-- business days during which a CMVM deadline for information or documents was running (n.º 2 a)) -/
  infoSuspension : Nat
  /-- business days of suspension for communicated negotiations between the parties (n.º 2 b)) -/
  negotiationSuspension : Nat
  deriving Repr

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 12 (vigor 2019-03-28). Last business day (index from the opening, day 0) for notifying the conclusion of the analysis: 90, plus an extension of at most 90 in cases of special complexity, plus the information-deadline suspension, plus the negotiation suspension capped at 45. -/
def analysisDeadline (c : ComplaintAnalysis) : Nat :=
  90 + (if c.specialComplexity then min c.extension 90 else 0) + c.infoSuspension
    + min c.negotiationSuspension 45

/-- Without suspensions the analysis never exceeds 180 business days. -/
theorem analysis_max_unsuspended (c : ComplaintAnalysis) (h1 : c.infoSuspension = 0) :
    analysisDeadline c ≤ 180 + 45 ∧ (c.negotiationSuspension = 0 → analysisDeadline c ≤ 180) := by
  unfold analysisDeadline
  cases c.specialComplexity <;> simp <;> omega

/-- The negotiation suspension adds at most 45 business days, however long the negotiations last. -/
theorem negotiation_cap (c : ComplaintAnalysis) :
    analysisDeadline c ≤ analysisDeadline { c with negotiationSuspension := 0 } + 45 := by
  unfold analysisDeadline; simp; omega

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The CMVM notifies the mediation request to the respondent(s) at the latest on the 5th business day after receipt (business-day index). -/
def mediationNoticeDeadline (receipt : Nat) : Nat := receipt + 5

/-- Who appoints the mediator. -/
inductive MediatorSource | partiesChoice | boardDesignation
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 16 n.ºs 2–3 (vigor 1900-01-01). With agreement to mediate, the parties' choice from the CMVM list stands; absent a choice (or a listed choice), or if the chosen mediator declares himself impeded, the board of the CMVM designates. -/
def mediatorSource (partiesIndicated chosenOnList chosenImpeded : Bool) : MediatorSource :=
  if partiesIndicated && chosenOnList && !chosenImpeded then .partiesChoice else .boardDesignation

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 17 (vigor 1900-01-01). A mediation protocol is required only when immediate conciliation is not possible; it must be signed by the parties and the mediator and fix a mediation term not above 30 days. Returns whether the procedure's protocol requirement is met. -/
def protocolOk (immediateConciliation signedByAll : Bool) (termDays : Nat) : Bool :=
  immediateConciliation || (signedByAll && decide (termDays ≤ 30))

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 19 n.ºs 3–5, 7 (vigor 1900-01-01). Mediator fee in cents: none for CMVM staff; otherwise 150 € plus, when the board grants it, an additional fee which must lie between 150 € and 1 000 €. `none` = an additional amount outside the frame. -/
def mediatorFee (cmvmStaff boardGrantsAdditional : Bool) (additional : Cents) : Option Cents :=
  if cmvmStaff then some 0
  else if boardGrantsAdditional then
    if 15000 ≤ additional ∧ additional ≤ 100000 then some (15000 + additional) else none
  else some 15000

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 19 n.ºs 3, 6 (vigor 1900-01-01). The fee is paid jointly by all parties; a non-qualified investor without means who asks with grounds has his share assured by the CMVM. Returns whether the CMVM pays this party's share. -/
def cmvmPaysShare (nonQualifiedInvestor lacksMeans groundedRequest : Bool) : Bool :=
  nonQualifiedInvestor && lacksMeans && groundedRequest

/-- Any lawful mediator fee is 0 or between 150 € and 1 150 €. -/
theorem mediator_fee_range (s g : Bool) (a f : Cents) (h : mediatorFee s g a = some f) :
    f = 0 ∨ (15000 ≤ f ∧ f ≤ 115000) := by
  unfold mediatorFee at h
  split at h
  · injection h with h; exact Or.inl h.symm
  · split at h
    · split at h
      · injection h with h; subst h; rename_i hh; right; unfold Cents at *; omega
      · contradiction
    · injection h with h; subst h; right; decide

/-! ## Aviso do Banco de Portugal 6/2003 -/

/-- Source: Aviso do Banco de Portugal 6/2003 [corpo] art. 4 n.º 1 (vigor 2006-08-08). Publication due within 30 days of the approval of the documents. -/
def publicationDeadline (approval : Date) : Date := approval.addDays 30

/-- Source: Aviso do Banco de Portugal 6/2003 [corpo] art. 4 n.º 2 (vigor 2006-08-08). Proof of publication to the Banco de Portugal within 10 days (read: of the publication). -/
def proofDeadline (publication : Date) : Date := publication.addDays 10

/-! ## DLR 16/1994/A — Azores port operation -/

/-- The ports a stevedoring company applies for: the three named ports and a number of other ports. -/
structure PortSet where
  pontaDelgada : Bool
  praiaVitoria : Bool
  horta : Bool
  otherPorts : Nat
  deriving Repr

/-- Source: DLR 16/1994/A [corpo] art. 2 n.º 4 (vigor 2018-11-10). Minimum share capital (cents) per port: 250 000 € Ponta Delgada, 125 000 € Praia da Vitória and Horta, 50 000 € other ports. Source: DLR 16/1994/A [corpo] art. 2 n.º 5 (vigor 2018-11-10). For several ports, the sum of the per-port capitals, capped at 500 000 €. -/
def stevedoreCapital (p : PortSet) : Int :=
  let sum : Int := (if p.pontaDelgada then 25000000 else 0) + (if p.praiaVitoria then 12500000 else 0)
    + (if p.horta then 12500000 else 0) + 5000000 * (p.otherPorts : Int)
  min sum 50000000

/-- Once the three named ports are covered, further ports add no capital. -/
theorem capital_cap_extra_port_free (k : Nat) :
    stevedoreCapital ⟨true, true, true, k⟩ = stevedoreCapital ⟨true, true, true, 0⟩ := by
  simp only [stevedoreCapital, if_true, Int.min_def]
  split <;> split <;> first | rfl | omega

/-- Ten "other" ports alone already reach the cap. -/
theorem capital_cap_ten_small (k : Nat) (h : 10 ≤ k) : stevedoreCapital ⟨false, false, false, k⟩ = 50000000 := by
  simp only [stevedoreCapital, Int.min_def]
  simp only [Bool.false_eq_true, if_false]
  split <;> omega

/-- Source: DLR 16/1994/A [corpo] art. 2 n.ºs 1–3 (vigor 2018-11-10). The port authority may operate directly only on islands where cargo handling does not justify stevedoring companies. -/
def directOperationAllowed (cargoJustifiesStevedores : Bool) : Bool := !cargoJustifiesStevedores

/-- Source: DLR 16/1994/A [corpo] art. 2 n.ºs 2–3 (vigor 2018-11-10). Loading/unloading of fresh, chilled or frozen fish is outside art. 7 n.º 1 of the port-operation regime (and needs no port workers) when done in the fishing company's private facilities, or in any transhipment, provided the presentation of the goods for transport is not modified. -/
def fishOperationExempt (inPrivateFacility transhipment presentationUnchanged : Bool) : Bool :=
  (inPrivateFacility || transhipment) && presentationUnchanged

/-- Source: DLR 16/1994/A [corpo] art. 2 n.º 6 (vigor 2018-11-10). A cargo-handling concession term is valid if it does not exceed 75 years and is set by the amortisation/remuneration period (judgment input). -/
def concessionTermValid (years : Nat) (setByAmortisation : Bool) : Bool :=
  decide (years ≤ 75) && setByAmortisation

/-- Source: DLR 16/1994/A [corpo] art. 2 n.º 8 (vigor 2018-11-10). Coima proceeds: (regional cohesion fund, port authority) = 60 % / 40 %, exact, in units of 10⁻⁵ cent. -/
def portCoimaSplit (amount : Cents) : Int × Int := (scaled amount 60000, scaled amount 40000)

theorem port_coima_split_total (a : Cents) :
    (portCoimaSplit a).1 + (portCoimaSplit a).2 = scaled a 100000 := by
  simp [portCoimaSplit, scaled]; omega

/-! ## DLR 17/2002/A — Azores passenger road transport -/

/-- Source: DLR 17/2002/A [corpo] art. 3 (vigor 1900-01-01). Minimum share capital (cents): 9 000 € for a single licensed vehicle plus 5 000 € per additional licensed vehicle. -/
def transportMinCapital (vehicles : Nat) : Cents := 900000 + 500000 * ((vehicles - 1 : Nat) : Int)

/-- Recipient of the inspecting share of coima proceeds. -/
inductive InspectorShareTo | inspectingBody | region
  deriving DecidableEq, Repr

/-- Source: DLR 17/2002/A [corpo] art. 5 (vigor 1900-01-01). Coima proceeds: 20 % to the inspecting body (to the Region when that body belongs to the regional administration) and 80 % to the Fundo Regional de Transportes; amounts exact in units of 10⁻⁵ cent. -/
def transportCoimaSplit (amount : Cents) (regionalInspector : Bool) : InspectorShareTo × Int × Int :=
  (if regionalInspector then .region else .inspectingBody, scaled amount 20000, scaled amount 80000)

/-- Source: DLR 17/2002/A [corpo] art. 7 (vigor 1900-01-01). One year from entry into force for operators to adopt a company form (n.º 1) and for under-capitalised companies to raise capital (n.º 2); afterwards the concession is suspended and then terminated. Returns whether the sanction applies at `t`. -/
def adaptationSanction (entry t : Date) (compliant : Bool) : Bool :=
  !compliant && decide (addMonths entry 12 < t)

/-! ## DLR 22/2007/M — Madeira business-support framework -/

/-- Publication date of DLR 22/2007/M (Diário da República n.º 236/2007, Série I, 2007-12-07). -/
def dlr22Publication : Date := ⟨2007, 12, 7⟩

/-- Source: DLR 22/2007/M [corpo] art. 23 (vigor 2014-03-28). In force from the day after publication. Source: DLR 22/2007/M [corpo] art. 1 (vigor 2014-03-28). Applies until 30 June 2014. -/
def supportFrameworkInForce (t : Date) : Bool :=
  decide (dlr22Publication.addDays 1 ≤ t) && decide (t ≤ ⟨2014, 6, 30⟩)

/-- Revocation grounds of art. 15 n.º 1. -/
inductive RevocationGround
  | contractBreachImputable  -- a)
  | legalOrTaxBreach         -- b)
  | falseInformation         -- c)
  deriving DecidableEq, Repr

/-- Source: DLR 22/2007/M [corpo] art. 15 n.ºs 2–3 (vigor 1900-01-01). After revocation the contract is resolved and the support received must be returned, plus interest set by specific regulation (parameter, cents). -/
def amountToReturn (received interest : Cents) : Cents := received + interest

/-- Source: DLR 22/2007/M [corpo] art. 15 n.º 4 (vigor 1900-01-01). After a resolution for false information (n.º 1 c)) the beneficiary may not apply for any support for five years. -/
def applicationBarred (ground : RevocationGround) (resolution t : Date) : Bool :=
  ground == .falseInformation && decide (t < addMonths resolution 60)

theorem bar_only_false_info (g : RevocationGround) (r t : Date) (h : g ≠ .falseInformation) :
    applicationBarred g r t = false := by
  cases g <;> simp_all [applicationBarred]

/-- Source: DLR 22/2007/M [corpo] art. 17 b) (vigor 1900-01-01). Expense and audit documents are kept until three years after the closure of the operational programme. -/
def retentionEnd (programmeClosure : Date) : Date := addMonths programmeClosure 36

/-- Source: DLR 22/2007/M [corpo] art. 17 (vigor 1900-01-01). A beneficiary complies when it allows access for control, keeps the documents until `retentionEnd`, keeps in activity and does not divert, lease, sell or encumber the supported assets during the contract without prior IDE-RAM authorisation, and publicises the support. -/
def beneficiaryCompliant (allowsAccess : Bool) (programmeClosure keptUntil : Date)
    (inActivity assetsDealtWithoutAuthorisation publicised : Bool) : Bool :=
  allowsAccess && decide (retentionEnd programmeClosure ≤ keptUntil) && inActivity
    && !assetsDealtWithoutAuthorisation && publicised

/-! ## DLR 18/2007/M — IDR, IP-RAM -/

/-- Source: DLR 18/2007/M [corpo] art. 11 n.º 2 (vigor 2012-12-14). The fiscal único is chosen among CMVM-registered auditors, or, only when that is not adequate (judgment), among statutory auditors (ROC/SROC). -/
def fiscalEligible (cmvmAuditor roc cmvmChoiceAdequate : Bool) : Bool :=
  cmvmAuditor || (!cmvmChoiceAdequate && roc)

/-- Source: DLR 18/2007/M [corpo] art. 11 n.º 4 (vigor 2012-12-14). Five-year mandate, renewable once: the renewal is allowed only if there was none before; the end of the mandate. -/
def fiscalRenewalAllowed (priorRenewals : Nat) : Bool := priorRenewals == 0

def fiscalMandateEnd (start : Date) (renewed : Bool) : Date :=
  addMonths start (if renewed then 120 else 60)

/-- Source: DLR 18/2007/M [corpo] art. 18-A (vigor 2012-12-14). Recruitment for middle-management posts of units with financial-management duties is widened to Tesoureiro-Chefe workers with at least 4 years in the category, even without a degree. -/
def middleManagementEligible (generalRulesMet financialUnit tesoureiroChefe : Bool) (yearsInCategory : Nat) :
    Bool :=
  generalRulesMet || (financialUnit && tesoureiroChefe && decide (4 ≤ yearsInCategory))

/-- Source: DLR 18/2007/M [corpo] art. 19 n.º 3 (vigor 1900-01-01). The IDR sends its asset list to the Direcção Regional de Património within 60 days of entry into force. -/
def assetListDeadline (entry : Date) : Date := entry.addDays 60

/-- Source: DLR 18/2007/M [corpo] art. 20 (vigor 2012-12-14). Statutes approved within 60 days of entry into force (n.º 1); until approved, the current organic structure and appointments remain (n.º 2). -/
def statutesDeadline (entry : Date) : Date := entry.addDays 60

def interimStructureApplies (statutesApproved : Bool) : Bool := !statutesApproved

/-! ## DLR 30/2007/A — Azores budget execution -/

/-- Source: DLR 30/2007/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). Cativação of 5 % of the appropriations for goods and services, exact in units of 10⁻⁵ cent. -/
def cativo (appropriation : Cents) : Int := scaled appropriation 5000

/-- Source: DLR 30/2007/A [corpo] art. 2 n.º 2 (vigor 1900-01-01). A release of frozen funds is lawful only for exceptional reasons, with authorisation of the regional finance member, and within the frozen amount (same units as `cativo`). -/
def releaseLawful (appropriation : Cents) (released : Int) (exceptional authorised : Bool) : Bool :=
  exceptional && authorised && decide (0 ≤ released ∧ released ≤ cativo appropriation)

/-- Source: DLR 30/2007/A [corpo] art. 6 (vigor 1900-01-01). Secondment, requisition or transfer from the central or local administration to the regional administration is suspended until 2008-12-31, save a reasoned order of both the President and the Vice-President. -/
def secondmentAllowed (t : Date) (presidentOrder vicePresidentOrder : Bool) : Bool :=
  decide ((⟨2008, 12, 31⟩ : Date) < t) || (presidentOrder && vicePresidentOrder)

/-- Source: DLR 30/2007/A [corpo] art. 9 (vigor 1900-01-01). Active financial operations authorised up to 4 000 000 €. -/
def activeOperationsAuthorised (total : Cents) : Bool := decide (total ≤ 400000000)

/-- Spending authorities of art. 18 n.º 1. -/
inductive SpendingAuthority
  | directorRegional        -- a) and heads of administratively autonomous services
  | autonomousBodyHead      -- b)
  | secretary               -- c) Vice-Presidente, secretários e subsecretário regionais
  | president               -- d)
  | council                 -- e)
  deriving DecidableEq, Repr

/-- Source: DLR 30/2007/A [corpo] art. 18 n.º 1 (vigor 1900-01-01). Ceiling (cents) up to which each authority may authorise works, leasing and procurement expenditure; `none` = no limit. -/
def spendingCeiling : SpendingAuthority → Option Cents
  | .directorRegional => some 10000000
  | .autonomousBodyHead => some 20000000
  | .secretary => some 100000000
  | .president => some 400000000
  | .council => none

def canAuthorise (a : SpendingAuthority) (amount : Cents) : Bool :=
  match spendingCeiling a with
  | some c => decide (amount ≤ c)
  | none => true

/-- Rank of each authority. -/
def SpendingAuthority.rank : SpendingAuthority → Nat
  | .directorRegional => 0 | .autonomousBodyHead => 1 | .secretary => 2 | .president => 3 | .council => 4

/-- The ceilings are nested: a higher authority may authorise everything a lower one may. -/
theorem spending_monotone (a b : SpendingAuthority) (amount : Cents) (h : a.rank ≤ b.rank)
    (ha : canAuthorise a amount = true) : canAuthorise b amount = true := by
  cases a <;> cases b <;> simp_all [canAuthorise, spendingCeiling, SpendingAuthority.rank] <;>
    exact Int.le_trans ha (by decide)

/-- Source: DLR 30/2007/A [corpo] art. 19 (vigor 1900-01-01). Per organism: travel abroad cut by (at least) 5 % against the previous level, and no increase in external consultancy except one resulting from public works contracts. -/
def austerityCompliant (travelPrev travelCur consultPrev consultCur consultFromWorks : Cents) : Bool :=
  decide (100 * travelCur ≤ 95 * travelPrev) && decide (consultCur - consultFromWorks ≤ consultPrev)

/-- Azores islands. -/
inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 30/2007/A [corpo] art. 22 (vigor 1900-01-01). Investment projects in productive units are relevant for contractual tax benefits when worth more than 2 500 000 €, or more than 500 000 € in Corvo, Flores, São Jorge, Graciosa and Santa Maria. -/
def taxBenefitThreshold : Island → Cents
  | .corvo | .flores | .saoJorge | .graciosa | .santaMaria => 50000000
  | _ => 250000000

def projectRelevant (i : Island) (value : Cents) : Bool := decide (taxBenefitThreshold i < value)

/-- A project relevant on São Miguel is relevant on any island. -/
theorem relevant_everywhere (j : Island) (v : Cents) (h : projectRelevant .saoMiguel v = true) :
    projectRelevant j v = true := by
  simp only [projectRelevant, taxBenefitThreshold, decide_eq_true_eq] at h ⊢
  cases j <;> simp only <;> first | exact h | exact Int.lt_trans (by decide) h

end Law.Acts.Varios.P2018
