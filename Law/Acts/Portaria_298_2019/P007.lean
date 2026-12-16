import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 298/2019 (reconhecimento de organizações de produtores), batch 007

## Articles formalized
* 7 (VPC): exit-stage value net of discounts, IVA and (beyond 300 km) internal transport; the five criteria
  a)–e) that open the anexo IV VPC columns; the 12-month historical window (3 years, 10 for cork/forest);
  processed-product base value (n.º 7, not for fruit and vegetables, n.º 8); live animals capped at 2/3 of
  turnover (n.º 10).
* 8 (democratic control): cooperatives deemed compliant; otherwise each member ≤ 20 %, producers up to 49 % if
  it matches their VPC contribution; producers jointly ≥ 51 %; indirect holdings through controlled (≥ 50 %)
  member entities.
* 9 (statutes): mandatory clauses (n.º 1–3), minimum stay of one year, deliberations with producer voting
  majority among those present, renúncia effective 1 January / start of accounting period with 60 days' written
  notice, dual membership (n.º 4).
* 10 (sales outside the OP): 10 % cap for the n.º 1 derogations, extra 30 % through a designated OP, non-member
  products only when recognised and below the VPC.
* 11 (artificial conditions): the two listed indicators.
* 14, 15, 16: recognition conditions of transnational OPs, associations of OPs and transnational associations.
* 17: documents required with the request (OPs, cooperatives, new entities, MPB, associations).
* 18: 10 working-day period to fill gaps; decision within four months of receipt.
* 20, 21: outsourcing conditions, assembly vote, three-year exclusion, deemed execution by the OP (≥ 90 %
  subsidiary), 10 working-day communication.
* 22: five-year record retention, 30-day update periods.
* 23: force majeure communicated within 30 working days.
* 24: 12-month bar on joining another OP after expulsion for breach.
* 27: cautionary suspension only for the listed conditions; notice within five days.
* 28: advertência (≤ 2 months after knowledge, correction ≤ 4 months), suspension (regularisation within 12
  months of the advertência), revocation and its effective date; VPC deadline 15 October of the second following
  year (n.º 6); shortened periods for art. 31 communications (n.º 7).
* 29 n.º 3 and n.º 6 a), 30 n.º 5 and n.º 7, 31, 32: reporting and meeting deadlines.
* 34: transitional deadlines and the regime of agrupamentos recognised under Portaria 169/2015.

## Modelling choices and readings
* Shares are exact fractions `part / total` (no rounding); "pelo menos metade" is `2·part ≥ total`, "maioria" is
  `2·part > total`.
* 8 n.º 2 a): "desde que essa percentagem corresponda à contribuição" is read as "does not exceed" the member's
  share of the VPC; the votes/capital test is applied to the larger of the two percentages.
* 8 n.º 3: the whole holding of a controlled member entity is attributed (not pro rata), as the text says.
* "dias úteis" are counted with `Law.Prazos.addC` over a business-day calendar parameter `C`; plain "dias"
  (22, 27, 30 n.º 5) are read as continuous calendar days; months/years use `Law.Prazos.addMonths`.
* 7 n.º 5: "incluído nos 3 anos anteriores ao ano" is read as within 1 January of year−3 to 1 January of the
  request year; the cork/forest window is the 10 years before the request date.
* 7 n.º 10: "dois terços" is applied with floor division in cents.
* Judgment items ("parte substancial", "vantagem económica", "melhor relação qualidade-preço", "valor marginal")
  are `Bool` inputs. The minimum number of producers and VPC columns of anexo IV are parameters.

## Notes (not findings)
* 7 n.º 3 e) "Cumulativo" counts only criteria a), c) and d): b) never contributes (`cumulative_ignores_b`).
  Read as deliberate, since b) has its own column.
* 8 n.º 2: since no member may exceed 49 %, any compliant OP outside cooperatives has at least three members
  (`two_members_cannot_comply`).
* 10 n.º 2–3: together a member may sell up to 40 % outside the OP (`member_keeps_sixty_percent`).
* 17 n.º 1 f): the exception for entities with less than one year does not say what entities with one to three
  years present; the requirement is taken as "the closed exercises".
* 18: the four-month decision period is not stated to be suspended by the 10-day request for documents.
* 28 n.º 6 applies "sem prejuízo" of n.ºs 1–5, so the general procedure can revoke a VPC failure before the
  15 October deadline of n.º 6 (`general_can_end_before_vpc_deadline`); both rules are encoded and the earliest
  wins. Not reported as a finding: the text expressly cumulates them.
* 34 n.ºs 1–4 deadlines (2019 controls, 2020-12-31, 2023-12-31) have passed; encoded as data.

## Findings
None.

## Left out
Purely organisational content: competent bodies and composition (29 n.º 1–2, 4–5, 7–8; 30 n.º 1–4, 6, 8–9),
IFAP platform and publication duties (17 n.º 5–6, 31 n.º 4, 24 n.º 2), cooperation duties (22 n.º 2–3), the
reference to Reg. 2017/891 art. 22 (7 n.º 4) and the national report contents (32 a)–c)).
-/

namespace Law.Acts.Portaria_298_2019.P007

open Law Law.Prazos

/-- `n` business days (calendar `C`) after date `d`, as a day number. -/
def bizAfter (C : Cal) (d : Date) (n : Nat) : Nat := addC C.biz d.toDays n

/-- An act on `act` is within `n` business days of `d`. -/
def withinBiz (C : Cal) (d act : Date) (n : Nat) : Bool := decide (act.toDays ≤ bizAfter C d n)

/-- An act on `act` is within `n` calendar days of `d`. -/
def withinDays (d act : Date) (n : Nat) : Bool := decide (act.toDays ≤ d.toDays + n)

/-! ## Article 7 — valor da produção comercializada -/

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The VPC counts only production of the
sectors/products for which recognition is requested, of the OP and its producer members, net of discounts. -/
def grossVpc (ownRecognised membersRecognised discounts : Cents) : Cents :=
  ownRecognised + membersRecognised - discounts

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 2 a) b) (vigor 1900-01-01). At the exit stage, IVA is excluded,
and internal transport costs are excluded when the collection/packing point is more than 300 km from the
distribution point. -/
def transportThresholdKm : Nat := 300

def vpcExitStage (gross vat transport : Cents) (distanceKm : Nat) : Cents :=
  gross - vat - (if distanceKm > transportThresholdKm then transport else 0)

/-- Inputs of the art. 7 n.º 3 criteria. -/
structure CriteriaInput where
  vpc : Nat
  qualityVpc : Nat          -- PRODI, DOP, IGP, ETG or certified sustainable forest
  organicVpc : Nat          -- MPB
  herd : Nat
  autochthonousHerd : Nat
  planUsesAutochthonous : Bool
  animalPlanAllExtensive : Bool
  producers : Nat
  minProducers : Nat        -- anexo IV minimum (parameter)

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 3 a) (vigor 1900-01-01). «Produções de qualidade»: at least half
of the VPC from PRODI, DOP, IGP, ETG or certified sustainable forest. -/
def critQuality (x : CriteriaInput) : Bool := decide (2 * x.qualityVpc ≥ x.vpc)

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 3 b) (vigor 1900-01-01). «Biológico e raças autóctones»: at least
half of the VPC in MPB, or at least half of the herd autochthonous with the plan providing for those breeds. -/
def critOrganic (x : CriteriaInput) : Bool :=
  decide (2 * x.organicVpc ≥ x.vpc) || (decide (2 * x.autochthonousHerd ≥ x.herd) && x.planUsesAutochthonous)

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 3 c) (vigor 1900-01-01). «Pecuária extensiva»: the animal plan
defines the extensive regime for all production phases on the members' holdings. -/
def critExtensive (x : CriteriaInput) : Bool := x.animalPlanAllExtensive

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 3 d) (vigor 1900-01-01). «Número de produtores»: more than three
times the anexo IV minimum. -/
def critProducers (x : CriteriaInput) : Bool := decide (x.producers > 3 * x.minProducers)

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 3 e) (vigor 1900-01-01). «Cumulativo»: two or more of criteria
a), c) and d). -/
def critCumulative (x : CriteriaInput) : Bool :=
  decide (2 ≤ [critQuality x, critExtensive x, critProducers x].countP id)

/-- Which anexo IV column a)–e) the OP may request (any that holds). -/
def availableColumns (x : CriteriaInput) : List Char :=
  [('a', critQuality x), ('b', critOrganic x), ('c', critExtensive x), ('d', critProducers x),
   ('e', critCumulative x)].filterMap fun p => if p.2 then some p.1 else none

/-- Criterion b) never contributes to the cumulative criterion. -/
theorem cumulative_ignores_b (x : CriteriaInput) (o : Nat) :
    critCumulative { x with organicVpc := o } = critCumulative x := rfl

example : critCumulative ⟨100, 60, 60, 0, 0, false, false, 5, 10⟩ = false := by decide

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 5 (vigor 1900-01-01). With insufficient history, a 12-month
period within the 3 years before the request year, or for cork and forest within the 10 years before the request. -/
def historyWindowOk (corkOrForest : Bool) (request start : Date) : Bool :=
  let stop := addMonths start 12
  if corkOrForest then
    decide ((⟨request.y - 10, request.m, request.d⟩ : Date) ≤ start) && decide (stop ≤ request)
  else
    decide ((⟨request.y - 3, 1, 1⟩ : Date) ≤ start) && decide (stop ≤ (⟨request.y, 1, 1⟩ : Date))

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- The cork/forest window contains the general one (for valid request dates, year ≥ 10). -/
theorem forest_window_contains_general (request start : Date) (hy : 10 ≤ request.y)
    (hm : 1 ≤ request.m ∧ request.m ≤ 12) (hd : 1 ≤ request.d ∧ request.d ≤ 31)
    (h : historyWindowOk false request start = true) : historyWindowOk true request start = true := by
  simp only [historyWindowOk, Bool.false_eq_true, ite_false, ite_true, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢
  obtain ⟨h1, h2⟩ := h
  rw [date_le_iff] at h1 h2 ⊢
  rw [date_le_iff]
  simp only [Date.key] at *
  constructor <;> omega

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 7 n.º 8 (vigor 1900-01-01). The VPC of a processed product may
be computed on the base product when processing starts only after recognition, except for fruit and vegetables. -/
def baseProductVpcAllowed (processingStartsAfterRecognition fruitVeg : Bool) : Bool :=
  processingStartsAfterRecognition && !fruitVeg

/-- Source: Portaria 298/2019 [decreto] art. 7 n.º 10 (vigor 1900-01-01). For animal productions (anexos I and IV),
live animals count only up to two thirds of the OP's total turnover. -/
def liveAnimalsCountable (liveValue turnover : Nat) : Nat := min liveValue (2 * turnover / 3)

theorem liveAnimals_bounds (l t : Nat) :
    liveAnimalsCountable l t ≤ l ∧ 3 * liveAnimalsCountable l t ≤ 2 * t := by
  unfold liveAnimalsCountable; constructor <;> omega

/-! ## Article 8 — controlo democrático -/

/-- Source: Portaria 298/2019 [decreto] art. 8 n.º 3 (vigor 2021-07-09). Control of a member legal person exists
when the member holds ≥ 50 % of its capital or votes. -/
def controls (heldPart total : Nat) : Bool := decide (2 * heldPart ≥ total)

/-- An intermediate member legal person: the member's stake in it, and its own holding in the OP. -/
structure Intermediate where
  stake : Nat
  stakeTotal : Nat
  holdingInOp : Nat

/-- Source: Portaria 298/2019 [decreto] art. 8 n.º 3 (vigor 2021-07-09). Direct holding plus the holdings of the
controlled member legal persons. -/
def attributedHolding (direct : Nat) (via : List Intermediate) : Nat :=
  direct + ((via.filter fun i => controls i.stake i.stakeTotal).map (·.holdingInOp)).sum

/-- Source: Portaria 298/2019 [decreto] art. 8 n.º 2 a) (vigor 2021-07-09). Any member ≤ 20 % of votes and of
capital; a producer member may reach 49 % if it does not exceed its share of the VPC. Holdings as parts of
`total` (votes or capital, the test is applied to each). -/
def memberHoldingOk (producer : Bool) (holding total contribution vpc : Nat) : Bool :=
  decide (100 * holding ≤ 20 * total) ||
    (producer && decide (100 * holding ≤ 49 * total) && decide (holding * vpc ≤ contribution * total))

/-- Source: Portaria 298/2019 [decreto] art. 8 n.º 1 n.º 2 b) (vigor 2021-07-09). Credentialled agricultural or
forestry cooperatives are deemed compliant; otherwise producers jointly ≥ 51 % of capital and of votes, and
every member passes `memberHoldingOk` on both. -/
def democraticControlOk (credentialledCoop : Bool) (producersCapital capital producersVotes votes : Nat)
    (allMembersOk : Bool) : Bool :=
  credentialledCoop ||
    (decide (100 * producersCapital ≥ 51 * capital) && decide (100 * producersVotes ≥ 51 * votes) && allMembersOk)

/-- Two members can never both satisfy the 49 % ceiling. -/
theorem two_members_cannot_comply (a b total : Nat) (hpos : 0 < total) (hsum : a + b = total)
    (pa : Bool) (ca va : Nat) (pb : Bool) (cb vb : Nat) :
    ¬ (memberHoldingOk pa a total ca va = true ∧ memberHoldingOk pb b total cb vb = true) := by
  intro ⟨h1, h2⟩
  simp only [memberHoldingOk, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  have : 100 * a ≤ 49 * total := by rcases h1 with h | ⟨⟨_, h⟩, _⟩ <;> omega
  have : 100 * b ≤ 49 * total := by rcases h2 with h | ⟨⟨_, h⟩, _⟩ <;> omega
  omega

/-! ## Article 9 — estatutos -/

/-- Source: Portaria 298/2019 [decreto] art. 9 n.º 1 a)–f) n.º 2 a)–c) n.º 3 a)–d) (vigor 1900-01-01). Statutes
must identify the geographic area and contain every mandatory clause (each given as present or not). -/
def statutesComplete (areaIdentified : Bool) (clauses : List Bool) (nClauses : Nat) : Bool :=
  areaIdentified && clauses.length == nClauses && clauses.all id

/-- Number of mandatory clauses: n.º 1 (6), n.º 2 (3), n.º 3 (4). -/
def mandatoryClauses : Nat := 6 + 3 + 4

/-- Source: Portaria 298/2019 [decreto] art. 9 n.º 1 d) (vigor 1900-01-01). Minimum stay of one year; statutes may
set a longer period (in months). -/
def stayPeriodOk (statutoryMonths : Nat) : Bool := decide (12 ≤ statutoryMonths)

def earliestExit (join : Date) (statutoryMonths : Nat) : Date := addMonths join (max 12 statutoryMonths)

/-- Source: Portaria 298/2019 [decreto] art. 9 n.º 2 b) (vigor 1900-01-01). On recognition and non-producer
participation in management, deliberations need the producers present to hold more votes than the non-producers
present. -/
def producerMajorityPresent (producerVotesPresent nonProducerVotesPresent : Nat) : Bool :=
  decide (producerVotesPresent > nonProducerVotesPresent)

/-- Source: Portaria 298/2019 [decreto] art. 9 n.º 2 c) (vigor 1900-01-01). Renúncia takes effect on 1 January or
at the start of the accounting period, with written notice at least 60 days before; combined with the minimum
stay of n.º 1 d). -/
def renunciaOk (join notice effect accountingStart : Date) (statutoryMonths : Nat) (written : Bool) : Bool :=
  written &&
  ((effect.m == 1 && effect.d == 1) || effect == accountingStart) &&
  decide (notice.toDays + 60 ≤ effect.toDays) &&
  decide (earliestExit join statutoryMonths ≤ effect)

/-- Source: Portaria 298/2019 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Statutes may allow membership of another
OP to a producer with at least two distinct production units, one outside the OP's area. -/
def dualMembershipAllowed (statutesAllow : Bool) (units unitsOutsideArea : Nat) : Bool :=
  statutesAllow && decide (2 ≤ units) && decide (1 ≤ unitsOutsideArea) && decide (unitsOutsideArea ≤ units)

/-! ## Article 10 — comercialização fora da OP -/

/-- Source: Portaria 298/2019 [decreto] art. 10 n.º 2 (vigor 2021-07-09). The OP's cap for the n.º 1 derogations
cannot exceed 10 % of the member's production (volume or value, `prod`); sales under n.º 1 within the OP cap. -/
def derogationSalesOk (opCapPct : Nat) (outside prod : Nat) : Bool :=
  decide (opCapPct ≤ 10) && decide (100 * outside ≤ opCapPct * prod)

/-- Source: Portaria 298/2019 [decreto] art. 10 n.º 3 (vigor 2021-07-09). In addition, up to 30 % through another
OP designated by the member's OP, if the OP provides for it. -/
def designatedOpSalesOk (opProvides : Bool) (viaOther prod : Nat) : Bool :=
  decide (viaOther = 0) || (opProvides && decide (100 * viaOther ≤ 30 * prod))

theorem member_keeps_sixty_percent (cap outside viaOther prod : Nat) (b : Bool)
    (h1 : derogationSalesOk cap outside prod = true) (h2 : designatedOpSalesOk b viaOther prod = true) :
    100 * (outside + viaOther) ≤ 40 * prod := by
  simp only [derogationSalesOk, designatedOpSalesOk, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at h1 h2
  obtain ⟨hc, ho⟩ := h1
  have : cap * prod ≤ 10 * prod := Nat.mul_le_mul_right _ hc
  rcases h2 with h | ⟨_, h⟩ <;> omega

/-- Source: Portaria 298/2019 [decreto] art. 10 n.º 4 (vigor 2021-07-09). Products of non-members count as OP
activity only if the OP is recognised for them and that activity's value is below its art. 7 VPC. -/
def nonMemberTradeCounts (recognisedForProduct : Bool) (nonMemberValue vpc : Nat) : Bool :=
  recognisedForProduct && decide (nonMemberValue < vpc)

/-! ## Article 11 — condições artificiais -/

/-- Source: Portaria 298/2019 [decreto] art. 11 a) b) (vigor 2021-07-09). Indicators of artificial creation:
a) one member holds more than 50 % of the productive assets and absence of abuse cannot be shown; b) all or a
substantial part of production is sold to members (or entities they control) holding together more than 10 %. -/
def artificialIndicator (assetsHeld assetsTotal : Nat) (absenceOfAbuseShown : Bool)
    (substantialSoldToMembers : Bool) (buyersHolding total : Nat) : Bool :=
  (decide (2 * assetsHeld > assetsTotal) && !absenceOfAbuseShown) ||
    (substantialSoldToMembers && decide (10 * buyersHolding > total))

/-- Source: Portaria 298/2019 [decreto] art. 11 (vigor 2021-07-09). Recognition is not granted or kept when
artificial creation is shown (the list is illustrative: `otherEvidence`). -/
def recognitionBlocked (indicator otherEvidence : Bool) : Bool := indicator || otherEvidence

/-! ## Articles 14–16 — transnational OPs and associations -/

/-- Source: Portaria 298/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Transnational OP: seat in Portugal, at
least one producer member farming in another Member State, majority of VPC obtained in Portugal, arts. 5 and 9. -/
def transnationalOpOk (seatPt : Bool) (foreignProducers : Nat) (vpcPt vpc : Nat) (art5 art9 : Bool) : Bool :=
  seatPt && decide (1 ≤ foreignProducers) && decide (2 * vpcPt > vpc) && art5 && art9

/-- Source: Portaria 298/2019 [decreto] art. 15 n.º 1 a)–d) n.º 2 b) (vigor 1900-01-01). Association of OPs: mostly
recognised OPs, an art. 6 n.º 1 legal form, art. 5 n.º 2 a) b), seat in Portugal, and ≥ 51 % of capital and votes
held by recognised OPs. -/
def associationOk (recognisedOps members : Nat) (form art5ab seatPt : Bool)
    (opsCapital capital opsVotes votes : Nat) : Bool :=
  decide (2 * recognisedOps > members) && form && art5ab && seatPt &&
    decide (100 * opsCapital ≥ 51 * capital) && decide (100 * opsVotes ≥ 51 * votes)

/-- Source: Portaria 298/2019 [decreto] art. 16 n.º 1 a)–c) n.º 2 b) (vigor 1900-01-01). Transnational association:
as above, with the majority of VPC obtained in Portugal and at least one OP recognised in another Member State. -/
def transnationalAssociationOk (recognisedOps members foreignOps : Nat) (vpcPt vpc : Nat) (form art5ab seatPt : Bool)
    (opsCapital capital opsVotes votes : Nat) : Bool :=
  associationOk recognisedOps members form art5ab seatPt opsCapital capital opsVotes votes &&
    decide (2 * vpcPt > vpc) && decide (1 ≤ foreignOps)

/-! ## Article 17 — documents -/

inductive Doc
  | minutes | casesCredential | description | statutes | registryCert | accounts3y | budgetAndStart
  | memberList | normalisationPlan | controlContract | foreignTitles
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2019 [decreto] art. 17 n.º 1 a)–h) n.º 3 n.º 4 (vigor 2021-07-09). Documents with the
request: for an association, a), c)–g) and the foreign recognition titles; for an OP all of a)–h), b) only for
cooperatives; f) is a provisional budget and start declaration if activity began less than a year ago; the
control-body contract when claiming art. 7 n.º 3 a) or b) (MPB). -/
def requiredDocs (association coop newEntity claimsQualityOrOrganic : Bool) : List Doc :=
  let f := if newEntity then Doc.budgetAndStart else Doc.accounts3y
  if association then
    [.minutes, .description, .statutes, .registryCert, f, .memberList, .foreignTitles]
  else
    [.minutes] ++ (if coop then [.casesCredential] else []) ++
      [.description, .statutes, .registryCert, f, .memberList, .normalisationPlan] ++
      (if claimsQualityOrOrganic then [.controlContract] else [])

theorem association_docs_omit_plan (c n q : Bool) : Doc.normalisationPlan ∉ requiredDocs true c n q := by
  cases n <;> simp [requiredDocs]

/-! ## Article 18 — análise e decisão -/

/-- Source: Portaria 298/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The period granted to fill gaps is at
most 10 working days. -/
def gapPeriodOk (granted : Nat) : Bool := decide (granted ≤ 10)

/-- Source: Portaria 298/2019 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The decision is communicated within four
months of receipt of the request. -/
def decisionDeadline (receipt : Date) : Date := addMonths receipt 4

/-! ## Articles 20–21 — externalização -/

/-- Source: Portaria 298/2019 [decreto] art. 20 n.º 1 a)–d) n.º 2 n.º 3 (vigor 1900-01-01). Outsourcing of any
activity but production, related to the art. 5 n.º 1 b) objectives, with the four conditions, approved in a general
assembly where producers present hold more votes than non-producers present, and a written contract. -/
def outsourcingOk (isProduction related advantage aptitude bestValue keepsResponsibility : Bool)
    (producerVotesPresent nonProducerVotesPresent : Nat) (writtenContractWithClauses : Bool) : Bool :=
  !isProduction && related && advantage && aptitude && bestValue && keepsResponsibility &&
    producerMajorityPresent producerVotesPresent nonProducerVotesPresent && writtenContractWithClauses

/-- Source: Portaria 298/2019 [decreto] art. 20 n.º 5 (vigor 1900-01-01). An entity whose recognition was revoked
for reasons tied to the activity cannot be contractor during the three years after the loss. -/
def contractorBarred (revokedForActivity : Bool) (loss contractDate : Date) : Bool :=
  revokedForActivity && decide (contractDate < addMonths loss 36)

/-- Source: Portaria 298/2019 [decreto] art. 20 n.º 6 (vigor 1900-01-01). Activity deemed executed by the OP if done
by an association of OPs, a cooperative of cooperatives of which it is member, or a subsidiary ≥ 90 % owned by OPs
or associations. -/
def deemedExecutedByOp (byAssociation byCoopOfCoopsMember : Bool) (opsOwned capital : Nat) : Bool :=
  byAssociation || byCoopOfCoopsMember || decide (100 * opsOwned ≥ 90 * capital)

/-- Source: Portaria 298/2019 [decreto] art. 21 (vigor 1900-01-01). Communication to the DRAP within 10 working days
after the outsourcing contract. -/
def outsourcingCommunicationOk (C : Cal) (contract sent : Date) : Bool := withinBiz C contract sent 10

/-! ## Articles 22–24 — obligations, force majeure, members' breaches -/

/-- Source: Portaria 298/2019 [decreto] art. 22 n.º 1 c) d) (vigor 1900-01-01). Records and outsourcing contracts
and reports are kept at least five years. -/
def retainUntil (recordDate : Date) : Date := addMonths recordDate 60

/-- Source: Portaria 298/2019 [decreto] art. 22 n.º 1 f) g) (vigor 1900-01-01). Registry update (from the change's
effect) and communication to the DRAP (from the change) within 30 days. -/
def changeReportedInTime (trigger reported : Date) : Bool := withinDays trigger reported 30

/-- Source: Portaria 298/2019 [decreto] art. 23 (vigor 1900-01-01). Force majeure communicated with proof within 30
working days of the occurrence. -/
def forceMajeureInTime (C : Cal) (occurrence sent : Date) (withProof : Bool) : Bool :=
  withProof && withinBiz C occurrence sent 30

/-- Source: Portaria 298/2019 [decreto] art. 24 n.º 1 (vigor 1900-01-01). A member who ceased membership for breach
of the statutes cannot join another OP for 12 months after leaving. -/
def joinBarred (leftForBreach : Bool) (exit joinDate : Date) : Bool :=
  leftForBreach && decide (joinDate < addMonths exit 12)

/-! ## Article 27 — suspensão cautelar -/

/-- Recognition conditions of art. 5 that art. 27 lists. -/
inductive Art5Cond | n1b | n1cMinProducers | n1cOther | n1d | n2a | n2b | other
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2019 [decreto] art. 27 (vigor 1900-01-01). IFAP may suspend payment of public support
only for nonconformities on art. 5 n.º 1 b), c) (minimum producers), d) and n.º 2 a) b); notice within five days of
the suspension. -/
def cautionarySuspensionAllowed : Art5Cond → Bool
  | .n1b | .n1cMinProducers | .n1d | .n2a | .n2b => true
  | _ => false

def suspensionNoticeOk (suspension notice : Date) : Bool := withinDays suspension notice 5

/-! ## Article 28 — advertência, suspensão, revogação -/

/-- Source: Portaria 298/2019 [decreto] art. 28 n.º 1 (vigor 2021-07-09). Advertência notified within two months
of knowledge; correction period at most four months from the notification. -/
def warningNoticeDeadline (knowledge : Date) : Date := addMonths knowledge 2

def correctionPeriodOk (months : Nat) : Bool := decide (months ≤ 4)

/-- Source: Portaria 298/2019 [decreto] art. 28 n.º 2 n.º 4 (vigor 2021-07-09). After suspension, regularisation by
12 months from the advertência notification, else revocation. -/
def regularisationDeadline (warningNotice : Date) : Date := addMonths warningNotice 12

/-- Source: Portaria 298/2019 [decreto] art. 28 n.º 4 (vigor 2021-07-09). Revocation takes effect when the
conditions ceased to be met or, if that date cannot be identified, from the date the breach became known. -/
def revocationEffect (ceased : Option Date) (knowledge : Date) : Date := ceased.getD knowledge

/-- Source: Portaria 298/2019 [decreto] art. 28 n.º 6 (vigor 2021-07-09). For VPC minimum failures, revocation
unless regularisation is shown by 15 October of the second year after the failure year. -/
def vpcRegularisationDeadline (failureYear : Nat) : Date := ⟨failureYear + 2, 10, 15⟩

/-- Source: Portaria 298/2019 [decreto] art. 28 n.º 7 (vigor 2021-07-09). For the art. 31 n.º 1–2 communications:
advertência within 15 working days, correction within 7 working days, regularisation within six months. -/
def commWarningInTime (C : Cal) (knowledge notice : Date) : Bool := withinBiz C knowledge notice 15
def commCorrectionInTime (C : Cal) (notice corrected : Date) : Bool := withinBiz C notice corrected 7
def commRegularisationDeadline (warningNotice : Date) : Date := addMonths warningNotice 6

/-- Under n.ºs 1–4 a VPC failure of 2025 known on 2026-01-15 can lead to revocation in March 2027, before the
n.º 6 deadline of 2027-10-15. -/
theorem general_can_end_before_vpc_deadline :
    let notice := warningNoticeDeadline ⟨2026, 1, 15⟩
    regularisationDeadline notice < vpcRegularisationDeadline 2025 := by decide

/-! ## Articles 29–32 — coordination, commission, communications, reports -/

/-- Source: Portaria 298/2019 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Representatives indicated within 10
working days of publication (2019-09-09). -/
def publication : Date := ⟨2019, 9, 9⟩

def gctRepresentativesInTime (C : Cal) (sent : Date) : Bool := withinBiz C publication sent 10

/-- Source: Portaria 298/2019 [decreto] art. 29 n.º 6 a) (vigor 1900-01-01). Annual analysis report by the end of
the first half of the following year. -/
def gctReportDeadline (year : Nat) : Date := ⟨year + 1, 6, 30⟩

/-- Source: Portaria 298/2019 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Representatives indicated to the GPP
within 10 days of publication. -/
def commissionRepresentativesInTime (sent : Date) : Bool := withinDays publication sent 10

/-- Source: Portaria 298/2019 [decreto] art. 30 n.º 7 (vigor 1900-01-01). The Commission meets at least twice a
year, and when convened by the GPP or requested by at least two of the entities d)–h) of n.º 3. -/
def commissionMeetingsOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

def meetingMustBeConvened (gppConvenes : Bool) (requestingEntitiesDH : Nat) : Bool :=
  gppConvenes || decide (2 ≤ requestingEntitiesDH)

/-- Source: Portaria 298/2019 [decreto] art. 31 n.º 1 n.º 3 (vigor 1900-01-01). OPs and associations report to IFAP
by 31 March; IFAP informs the Commission of the previous year's decisions by 31 March. -/
def annualReportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: Portaria 298/2019 [decreto] art. 31 n.º 2 (vigor 1900-01-01). IFAP asks for missing information within
20 working days of receipt; the report counts as delivered only if completed within 7 working days of the request. -/
def missingInfoRequestInTime (C : Cal) (receipt request : Date) : Bool := withinBiz C receipt request 20

def reportDelivered (C : Cal) (onTimeAndComplete : Bool) (request : Option Date) (completed : Date) : Bool :=
  match request with
  | none => onTimeAndComplete
  | some r => withinBiz C r completed 7

/-- Source: Portaria 298/2019 [decreto] art. 32 a) b) (vigor 1900-01-01). DRAP regional reports to the GPP by 31 May;
IFAP national report to the Commission and GPP by 15 November. -/
def regionalReportDeadline (year : Nat) : Date := ⟨year, 5, 31⟩
def nationalReportDeadline (year : Nat) : Date := ⟨year, 11, 15⟩

/-! ## Article 34 — transitional -/

/-- Source: Portaria 298/2019 [decreto] art. 34 n.º 1 n.º 3 (vigor 1900-01-01). Existing OPs adapt by 2020-12-31;
revocation for lacking an anexo II activity by the same date. -/
def adaptationDeadline : Date := ⟨2020, 12, 31⟩

/-- Source: Portaria 298/2019 [decreto] art. 34 n.º 4 (vigor 1900-01-01). ACE and SAG-IP OPs change legal form and
request new recognition by 2023-12-31. -/
def formChangeDeadline : Date := ⟨2023, 12, 31⟩

/-- Source: Portaria 298/2019 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Producer groups recognised under Portaria
169/2015 keep the conditions in force at recognition until their title expires. -/
def oldGroupUsesOldConditions (recognisedUnder169_2015 : Bool) (titleExpiry today : Date) : Bool :=
  recognisedUnder169_2015 && decide (today ≤ titleExpiry)

end Law.Acts.Portaria_298_2019.P007
