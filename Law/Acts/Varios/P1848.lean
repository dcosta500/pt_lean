import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1848: Portaria 322/2021 (EIP — permanent intervention teams of fire brigades), DL 321/1989
# (air transport liability), DL 274/1990 (customs staff pay), DL 131/2008 (animal disease control), DL 239/2009
# (municipal police), DL 124/2011 (organic law of the Ministry of Health), DL 213/2012 (social-security debt
# agreements)

## Articles formalized
* Portaria 322/2021 arts. 6 (constitution by tripartite homologated protocol; 3-year renewable term with written
  opposition at least 60 days before; specialised EIP protocol), 7 (despacho by 31 January; 5/30/10/10
  business-day timeline; câmara concordance; tie-break by fewer EIP in the municipality; exceptional authorisation;
  specialised EIP proposal), 9 (personal requirements: career, age 18-50, fitness, schooling by birth cohort; team
  chief categories and exception; specialised protocol override), 10 (at least 40 % of each sex), 14 (contract form;
  pay = TRU level 6; +25 % for the team chief; compensation borne by the denouncing party; caducity), 17 (equal
  split ANEPC/câmara; optional split of the câmara share with the AHB; ANEPC ≤ 50 % in specialised EIP), 18
  (suspension grounds; at most three months; mandatory denunciation without indemnity; pay duty unaffected).
* DL 321/1989 arts. 9 and 16 (three-year prescription, with their different starting events).
* DL 274/1990 arts. 4 (12 monthly payments; loss with the remuneração de exercício; 15 % / 4 % earmarked receipts;
  35 % floor top-up), 6 (n.º 1 b) 35 % of the travel allowance with the index-900 limit; n.º 5 table of
  to-be-extinguished indices), 7 (one-year window, 30-day declaration, jury; access to 11.º-ano and 9.º-ano careers;
  placement at equal or next-higher escalão with salary safeguard).
* DL 131/2008 arts. 11 (zones ≥ 3 km / ≥ 10 km, protection inside surveillance), 14 (exit authorisation after the
  30-day prohibition is extended), 17 (reintroduction not before 21 days after disinfection), 25 (accessory
  sanctions b)-f) at most two years from res judicata).
* DL 239/2009 arts. 17 (up to six days of leave per year; who grants), 19 (firearm in service; calibre ≤ 7,65 mm).
* DL 124/2011 art. 27 (60-day deadline for the organic diplomas; old rules until the new ones enter into force).
* DL 213/2012 art. 2 (voluntary settlement agreements: at most three months of debt, not referred for coercive
  collection; the two self-employed cases; whole debt plus interest).

Triaged (organisational): DL 131/2008 art. 26; DL 124/2011 arts. 10, 11, 12.

## Modelling choices and readings
* "No prazo de N dias a contar de X": day of X not counted, last day X + N. Years and months are added on the
  calendar, day clamped to the target month. Business days (Portaria 322/2021 art. 7) are business-day ordinals
  (`Nat`): the calendar is outside the text.
* Entry-into-force dates of DL 274/1990 and DL 124/2011 are parameters (not read here).
* Portaria 322/2021 art. 6 n.º 4: the opposition is timely iff written and at least 60 days before the end of the
  current three-year term; without a timely opposition the protocol renews.
* Portaria 322/2021 art. 9 n.º 1 b): "entre os 18 e os 50 anos" read inclusively; age is in completed years at the
  date of assessment (a parameter).
* Portaria 322/2021 art. 9 n.º 1 d): `art9Eligible` takes ii) and iii) as cumulative for whoever is
  in both cohorts; `art9SchoolingIIFirst` is another reading (see Findings).
* Portaria 322/2021 art. 10 n.º 2 is applied per EIP (`5·min(m, f) ≥ 2·(m + f)`).
* Portaria 322/2021 art. 14 n.º 3: "adicional de 25 % sobre a remuneração de base" = 25 % of the TRU-level-6 amount
  (a parameter). Amounts are kept exact in units of 10⁻⁵ cent.
* DL 321/1989 art. 9: the starting event is the arrival date, else the date the carriage should have arrived, else
  the interruption date, encoded by the outcome of the carriage.
* DL 321/1989 arts. 9 and 16: the action is brought in court, so the end of the three years passes
  from a Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). Other
  readings: a prescription is a duration, and its end does not pass; or the judicial holidays do not
  move it.
* DL 274/1990 art. 6 n.º 1 b): "sem prejuízo do valor limite correspondente ao índice 900" read as a cap on the
  resulting remuneration (index-900 value is a parameter).
* Judgement facts (fundamentação, aptidão, "período adequado", "mérito") are `Bool` inputs.

## Findings
* `art9_ii_iii_overlap`, `art9_readings_differ`, `art9_overlap_cohort_reachable` (depend on the
  reading): Portaria 322/2021 art. 9 n.º 1 d) asks for the «escolaridade mínima obrigatória» of
  three acts. By ii) it is the «9.º ano de escolaridade, para os nascidos entre 1 de janeiro de 1981
  e 31 de dezembro de 2002»; by iii) it is the «12.º ano de escolaridade», also «para os nascidos a
  partir de 1 de janeiro de 1995». Those born from 1995 to 2002, now within the 18-50 age window,
  are in both. If both apply to them, the two points give different requirements for the same
  person: a candidate born in 1998 with the 9.º ano satisfies ii), fails iii) and is refused. If
  only one applies, there is one requirement and the defect disappears: the 9.º ano if ii) governs
  its whole cohort, the 12.º ano if the later Lei 85/2009 of iii) prevails. No paragraph says which.

## Notes (not findings)
* Portaria 322/2021 art. 9 n.º 1 d) says nothing for those born before 1967, but with the 50-year age limit no such
  candidate exists from 2018 on (`art9_pre1967_gap_unreachable`).
* Portaria 322/2021 art. 10 with art. 8 (read from the DB): a standard EIP has 5 members (chief + 4), and the 40 %
  floor forces a 2/3 split (`art10_standard_team_split`). Specialised EIP have «um mínimo de três e um máximo de
  seis» bombeiros (art. 8 n.º 2); a team of exactly 3 can never meet the 40 % floor (`art10_three_impossible`), but
  with the chief (art. 9 n.º 7) a specialised EIP has at least 4 members, so it is not a finding.
* Portaria 322/2021 art. 7 n.º 6 leaves a tie in the number of EIP in the municipality unresolved.
* Portaria 322/2021 art. 14 n.º 5 calls the opposition of art. 6 n.º 4 a «denúncia»; read as the same act.
* Portaria 322/2021 art. 18 n.º 1 a) refers to the missions of art. 2 n.º 2 (an input here).
* DL 131/2008 art. 25 n.º 2 bounds only alíneas b)-f); seizure (a) has no duration, as expected for a seizure.

## Left out
Mapa II of DL 274/1990 (amounts), the TRU level-6 amount, the index-900 value, the content of DL 538/79, Lei 46/86,
Lei 85/2009, the CRC arts. 151-A and 164-A and of the RCM measures (inputs).
-/

namespace Law.Acts.Varios.P1848

open Law
open Law.Prazos (ateFimEmJuizo)

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (29 February clamps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Completed years of age at `ref` for someone born on `birth`. -/
def ageAt (birth ref : Date) : Nat :=
  ref.y - birth.y - (if ref.m * 100 + ref.d < birth.m * 100 + birth.d then 1 else 0)

/-! ## Portaria 322/2021 art. 6 — constitution and term of the protocol -/

/-- Parties to an ordinary EIP protocol. -/
structure EIPProtocol where
  camaraSigns : Bool
  ahbSigns : Bool
  anepcSigns : Bool
  homologatedByMinister : Bool
  deriving Repr

/-- Source: Portaria 322/2021 [corpo] art. 6 n.º 1 (vigor 2025-01-08). An EIP is constituted by a protocol between câmara municipal, AHB and ANEPC, homologated by the civil-protection minister. -/
def art6Constituted (p : EIPProtocol) : Bool :=
  p.camaraSigns && p.ahbSigns && p.anepcSigns && p.homologatedByMinister

/-- Source: Portaria 322/2021 [corpo] art. 6 n.º 5 (vigor 2025-01-08). A specialised EIP: protocol between ANEPC, the AHB and the other relevant entities, homologated by the minister. -/
def art6SpecialisedConstituted (anepc ahbs othersRelevantSign homologated : Bool) : Bool :=
  anepc && ahbs && othersRelevantSign && homologated

/-- Source: Portaria 322/2021 [corpo] art. 6 n.º 4 (vigor 2025-01-08). End of the `k`-th three-year term of a protocol signed on `start` (k ≥ 1). -/
def art6TermEnd (start : Date) (k : Nat) : Date := addYears start (3 * k)

/-- Source: Portaria 322/2021 [corpo] art. 6 n.º 4 (vigor 2025-01-08). An opposition to renewal counts iff in writing and made at least 60 days before the end of the term. -/
def art6OppositionTimely (termEnd : Date) (made : Date) (written : Bool) : Bool :=
  written && decide (made.toDays + 60 ≤ termEnd.toDays)

/-- Source: Portaria 322/2021 [corpo] art. 6 n.º 4 (vigor 2025-01-08). The protocol renews at the end of a term unless some party made a timely written opposition. -/
def art6Renews (termEnd : Date) (oppositions : List (Date × Bool)) : Bool :=
  !(oppositions.any fun o => art6OppositionTimely termEnd o.1 o.2)

/-- An opposition made fewer than 60 days before the term does not prevent renewal. -/
theorem art6_late_opposition_ineffective (e d : Date) (w : Bool) (h : e.toDays < d.toDays + 60) :
    art6Renews e [(d, w)] = true := by
  simp [art6Renews, art6OppositionTimely]
  exact Or.inr h

/-! ## Portaria 322/2021 art. 7 — constitution procedure -/

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 1 (vigor 2025-01-08). The despacho fixing the number of EIP for year `y` is issued by 31 January of `y`. -/
def art7DespachoTimely (y : Nat) (issued : Date) : Bool :=
  decide (issued.y = y) && decide (issued ≤ (⟨y, 1, 31⟩ : Date))

/-- Business-day ordinals of the steps after the despacho (`despacho` = business day of its issue). -/
structure Art7Timeline where
  despacho : Nat
  divulgacao : Nat
  proposal : Nat
  decision : Nat
  deriving Repr

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 4 (vigor 2025-01-08). Last business day for AHB expressions of interest: 30 business days from the divulgação. -/
def art7InterestDeadline (divulgacao : Nat) : Nat := divulgacao + 30

/-- Source: Portaria 322/2021 [corpo] art. 7 n.os 3 e 5 (vigor 2025-01-08). Divulgação within 5 business days of the despacho; ANEPC proposal within 10 business days after the interest period ends; ministerial decision within 10 business days of the proposal. -/
def art7TimelineOk (t : Art7Timeline) : Bool :=
  decide (t.despacho ≤ t.divulgacao ∧ t.divulgacao ≤ t.despacho + 5 ∧
    art7InterestDeadline t.divulgacao ≤ t.proposal ∧ t.proposal ≤ art7InterestDeadline t.divulgacao + 10 ∧
    t.proposal ≤ t.decision ∧ t.decision ≤ t.proposal + 10)

/-- On the ordinary timeline the decision comes at most 55 business days after the despacho. -/
theorem art7_decision_within_55 (t : Art7Timeline) (h : art7TimelineOk t = true) :
    t.decision ≤ t.despacho + 55 := by
  simp [art7TimelineOk, art7InterestDeadline] at h; omega

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 4 (vigor 2025-01-08). An expression of interest counts iff made by the deadline and accompanied by the câmara's declaration of agreement. -/
def art7InterestValid (divulgacao submitted : Nat) (camaraAgreement : Bool) : Bool :=
  decide (submitted ≤ art7InterestDeadline divulgacao) && camaraAgreement

/-- A competing expression of interest. -/
structure Art7Candidate where
  criteriaScore : Nat      -- result of the art. 6 n.º 3 criteria and despacho priorities (judgement, input)
  municipalityEIPs : Nat   -- EIP already constituted in the municipality
  deriving Repr

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 6 (vigor 2025-01-08). When interests exceed the number of EIP and two are equal on the criteria, the one in the municipality with fewer EIP has priority; `none` = not decided by the text. -/
def art7Prefers (oversubscribed : Bool) (a b : Art7Candidate) : Option Bool :=
  if a.criteriaScore ≠ b.criteriaScore then some (decide (a.criteriaScore > b.criteriaScore))
  else if oversubscribed ∧ a.municipalityEIPs ≠ b.municipalityEIPs then
    some (decide (a.municipalityEIPs < b.municipalityEIPs))
  else none

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 7 (vigor 2025-01-08). EIP beyond the despacho number, or outside the deadlines, only by exceptional, duly reasoned ministerial authorisation. -/
def art7ConstitutionAllowed (constituted limit : Nat) (withinDeadlines exceptionalAuthorisation : Bool) : Bool :=
  (decide (constituted ≤ limit) && withinDeadlines) || exceptionalAuthorisation

/-- Source: Portaria 322/2021 [corpo] art. 7 n.º 8 (vigor 2025-01-08). Authorising a specialised EIP requires a reasoned ANEPC proposal with the draft protocol and the parties' declarations of agreement. -/
def art7SpecialisedAuthorisable (reasonedProposal draftProtocol agreements : Bool) : Bool :=
  reasonedProposal && draftProtocol && agreements

/-! ## Portaria 322/2021 art. 9 — personal requirements -/

inductive Career | oficialBombeiro | bombeiroVoluntario | other
  deriving DecidableEq, Repr

structure EIPApplicant where
  inActiveQuadro : Bool
  career : Career
  age : Nat
  fit : Bool          -- n.º 1 c), assessed per n.º 5
  birth : Date
  schoolingYears : Nat
  lei85Enrolled : Bool -- enrolled in 2009/2010 in the 1st/2nd cycle or the 7th year
  deriving Repr

/-- Source: Portaria 322/2021 [corpo] art. 9 n.º 1 d) i) (vigor 2025-01-08). Six years for those born 1967-01-01 to 1980-12-31. -/
def art9CohortI (b : Date) : Bool := decide ((⟨1967, 1, 1⟩ : Date) ≤ b ∧ b ≤ (⟨1980, 12, 31⟩ : Date))

/-- Source: Portaria 322/2021 [corpo] art. 9 n.º 1 d) ii) (vigor 2025-01-08). Ninth year for those born 1981-01-01 to 2002-12-31. -/
def art9CohortII (b : Date) : Bool := decide ((⟨1981, 1, 1⟩ : Date) ≤ b ∧ b ≤ (⟨2002, 12, 31⟩ : Date))

/-- Source: Portaria 322/2021 [corpo] art. 9 n.º 1 d) iii) (vigor 2025-01-08). Twelfth year for those enrolled in 2009/2010 in the 1st/2nd cycle or 7th year, and for those born from 1995-01-01. -/
def art9CohortIII (a : EIPApplicant) : Bool := a.lei85Enrolled || decide ((⟨1995, 1, 1⟩ : Date) ≤ a.birth)

/-- Source: Portaria 322/2021 [corpo] art. 9 n.º 1 d) (vigor 2025-01-08). Cumulative reading: every sub-point whose cohort includes the applicant applies. -/
def art9SchoolingCumulative (a : EIPApplicant) : Bool :=
  (!art9CohortI a.birth || decide (6 ≤ a.schoolingYears)) &&
  (!art9CohortII a.birth || decide (9 ≤ a.schoolingYears)) &&
  (!art9CohortIII a || decide (12 ≤ a.schoolingYears))

/-- Another reading: ii) governs its own birth cohort, iii) only those outside it. -/
def art9SchoolingIIFirst (a : EIPApplicant) : Bool :=
  if art9CohortI a.birth then decide (6 ≤ a.schoolingYears)
  else if art9CohortII a.birth then decide (9 ≤ a.schoolingYears)
  else if art9CohortIII a then decide (12 ≤ a.schoolingYears)
  else true

/-- Source: Portaria 322/2021 [corpo] art. 9 n.º 1 (vigor 2025-01-08). Ordinary eligibility (cumulative schooling reading); n.º 7: a specialised EIP protocol may set distinct or additional requirements (`protocolOverride`). -/
def art9Eligible (a : EIPApplicant) (protocolOverride : Option Bool := none) : Bool :=
  match protocolOverride with
  | some ok => ok
  | none =>
    a.inActiveQuadro && decide (a.career ≠ .other) && decide (18 ≤ a.age ∧ a.age ≤ 50) && a.fit &&
      art9SchoolingCumulative a

/-- A 1998-born candidate with the 9.º ano. -/
def art9Witness : EIPApplicant :=
  { inActiveQuadro := true, career := .bombeiroVoluntario, age := 28, fit := true,
    birth := ⟨1998, 6, 1⟩, schoolingYears := 9, lei85Enrolled := false }

/-- Finding (depends on the reading): ii) and iii) both name the 1998 cohort, with different
schooling requirements. There is no defect if only one of them applies to it. -/
theorem art9_ii_iii_overlap :
    art9CohortII art9Witness.birth = true ∧ art9CohortIII art9Witness = true ∧
    9 ≤ art9Witness.schoolingYears ∧ ¬ 12 ≤ art9Witness.schoolingYears := by decide

/-- The candidate fails if ii) and iii) are cumulative and passes if ii) governs its own cohort. -/
theorem art9_readings_differ :
    art9SchoolingCumulative art9Witness = false ∧ art9SchoolingIIFirst art9Witness = true := by decide

/-- The overlap cohort is within the 18-50 window at the DB snapshot date; the candidate is refused
in the cumulative reading, which `art9Eligible` uses. -/
theorem art9_overlap_cohort_reachable :
    ageAt art9Witness.birth snapshot = 28 ∧ art9Eligible art9Witness = false := by decide

/-- Nobody born before 1967 (the uncovered cohort) can be 50 or younger from 2018 on. -/
theorem art9_pre1967_gap_unreachable (b r : Date) (hb : b.y ≤ 1966) (hr : 2018 ≤ r.y) :
    50 < ageAt b r := by
  unfold ageAt; split <;> omega

inductive Rank | oficial1 | oficial2 | chefe | subchefe | bombeiro1 | other
  deriving DecidableEq, Repr

/-- Source: Portaria 322/2021 [corpo] art. 9 n.os 2 e 3 (vigor 2025-01-08). Team chief: oficial bombeiro de 1.ª/2.ª, chefe or subchefe; exceptionally a bombeiro de 1.ª on the commander's reasoned proposal and ANEPC president's authorisation. -/
def art9ChiefEligible (r : Rank) (commanderProposal presidentAuthorisation : Bool) : Bool :=
  match r with
  | .oficial1 | .oficial2 | .chefe | .subchefe => true
  | .bombeiro1 => commanderProposal && presidentAuthorisation
  | .other => false

/-! ## Portaria 322/2021 art. 10 — gender balance -/

/-- Source: Portaria 322/2021 [corpo] art. 10 n.º 2 (vigor 2025-01-08). Each sex makes up at least 40 % of the EIP. -/
def art10Balanced (men women : Nat) : Bool :=
  decide (5 * men ≥ 2 * (men + women) ∧ 5 * women ≥ 2 * (men + women))

/-- A five-member EIP (art. 8 n.º 1) is balanced exactly with 2 or 3 of either sex. -/
theorem art10_standard_team_split (m : Nat) (h : m ≤ 5) :
    art10Balanced m (5 - m) = true ↔ (m = 2 ∨ m = 3) := by
  revert m; decide

/-- A team of three can never meet the 40 % floor. -/
theorem art10_three_impossible (m : Nat) (h : m ≤ 3) : art10Balanced m (3 - m) = false := by
  revert m; decide

/-! ## Portaria 322/2021 art. 14 — contract and pay -/

inductive ContractForm | amendmentOfExisting | newContractMayBeFixedTerm
  deriving DecidableEq, Repr

/-- Source: Portaria 322/2021 [corpo] art. 14 n.º 1 (vigor 2025-01-08). Prior employees of the AHB work under an amendment of their contract; others under a new contract with the AHB, possibly fixed-term. -/
def art14Form (priorEmploymentWithAHB : Bool) : ContractForm :=
  if priorEmploymentWithAHB then .amendmentOfExisting else .newContractMayBeFixedTerm

/-- Source: Portaria 322/2021 [corpo] art. 14 n.os 2 e 3 (vigor 2025-01-08). Monthly pay in 10⁻⁵ cent: TRU level 6, plus 25 % of it for the team chief. -/
def art14Pay (truLevel6 : Cents) (isChief : Bool) : Int :=
  scaled truLevel6 100000 + (if isChief then scaled truLevel6 25000 else 0)

/-- The chief earns exactly 125 % of a team member. -/
theorem art14_chief_ratio (t : Cents) : 4 * art14Pay t true = 5 * art14Pay t false := by
  simp [art14Pay, scaled]; omega

inductive Party | anepc | camara | ahb
  deriving DecidableEq, Repr

/-- Source: Portaria 322/2021 [corpo] art. 14 n.º 5 (vigor 2025-01-08). Compensation for a contract terminated because of the denunciation of the protocol is borne by the denouncing party. -/
def art14CompensationPayer (denouncer : Party) : Party := denouncer

/-- Source: Portaria 322/2021 [corpo] art. 14 n.º 6 (vigor 2025-01-08). The contract lapses when the bombeiro stops meeting the art. 9 requirements (returning to the previous situation). -/
def art14ContractSubsists (stillMeetsArt9 : Bool) : Bool := stillMeetsArt9

/-! ## Portaria 322/2021 art. 17 — costs -/

/-- Shares of the art. 17 n.º 1 costs, in milli-percent. -/
structure CostShares where
  anepc : Rate
  camara : Rate
  ahb : Rate
  deriving Repr

/-- Source: Portaria 322/2021 [corpo] art. 17 n.os 1 e 4 (vigor 2024-02-21). ANEPC and câmara bear equal parts; the protocol may split the câmara's half with the AHB in a proportion `ahbPart` (milli-percent of the câmara's half). -/
def art17Shares (ahbPart : Rate) : CostShares :=
  { anepc := 50000, camara := 50000 - 50000 * ahbPart / 100000, ahb := 50000 * ahbPart / 100000 }

/-- The n.º 4 split never touches ANEPC's half, and the shares still add up to 100 %. -/
theorem art17_split_keeps_anepc (p : Rate) :
    (art17Shares p).anepc = 50000 ∧
    (art17Shares p).anepc + (art17Shares p).camara + (art17Shares p).ahb = 100000 := by
  refine ⟨rfl, ?_⟩
  show (50000 : Int) + (50000 - 50000 * p / 100000) + 50000 * p / 100000 = 100000
  omega

/-- Source: Portaria 322/2021 [corpo] art. 17 n.º 5 (vigor 2024-02-21). In a specialised EIP the protocol sets the shares, ANEPC bearing at most 50 %. -/
def art17SpecialisedOk (anepcShare : Rate) : Bool := decide (0 ≤ anepcShare ∧ anepcShare ≤ 50000)

/-! ## Portaria 322/2021 art. 18 — suspension of transfers -/

/-- Source: Portaria 322/2021 [corpo] art. 18 n.º 1 (vigor 2025-01-08). Grounds for suspending the monthly transfers: missions outside art. 2 n.º 2, breach of the protocol, misuse of funds, above-market insurance/OHS costs. -/
def art18MaySuspend (outsideMissions breachProtocol misuse aboveMarket : Bool) : Bool :=
  outsideMissions || breachProtocol || misuse || aboveMarket

/-- Source: Portaria 322/2021 [corpo] art. 18 n.º 2 (vigor 2025-01-08). The suspension lasts until regularisation, at most three months. -/
def art18SuspensionEnd (start : Date) (regularised : Option Date) : Date :=
  let cap := addMonths start 3
  match regularised with
  | some r => if r ≤ cap then r else cap
  | none => cap

/-- Source: Portaria 322/2021 [corpo] art. 18 n.º 3 (vigor 2025-01-08). If not regularised within three months the protocol must be denounced, with no indemnity from ANEPC or the câmara. -/
def art18MustDenounce (start : Date) (regularised : Option Date) : Bool :=
  match regularised with
  | some r => decide (addMonths start 3 < r)
  | none => true

/-- Source: Portaria 322/2021 [corpo] art. 18 n.º 4 (vigor 2025-01-08). The AHB's duty to pay wages, contributions, insurance and OHS on time is unaffected by a suspension. -/
def art18PayDutyDuringSuspension (_suspended : Bool) : Bool := true

/-- The suspension never outlasts three months. -/
theorem art18_end_le_cap (s : Date) (r : Option Date) : art18SuspensionEnd s r ≤ addMonths s 3 := by
  unfold art18SuspensionEnd
  cases r with
  | none => exact Nat.le_refl _
  | some r =>
    simp only
    split
    · assumption
    · exact Nat.le_refl _

/-! ## DL 321/1989 arts. 9 and 16 — prescription -/

/-- Outcome of a carriage, for art. 9. -/
inductive Carriage
  | arrived (on : Date)
  | notArrived (due : Date)
  | interrupted (on : Date)
  deriving Repr

/-- Source: DL 321/1989 [corpo] art. 9 (vigor 1900-01-01). Start of the three-year period: arrival date, the date it should have arrived, or the interruption date. -/
def art9Start : Carriage → Date
  | .arrived d => d
  | .notArrived d => d
  | .interrupted d => d

/-- An action for the damages of art. 3 is timely iff brought within three years of the starting
event. It is brought in court: the end passes from a Sunday, a holiday or the judicial holidays.

Source: DL 321/1989 [corpo] art. 9 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def art9ActionTimely (c : Carriage) (filed : Date) : Bool :=
  ateFimEmJuizo (addYears (art9Start c) 3) filed

/-- An action for an art. 10 aviation accident is timely iff brought against the owner or operator
within three years of the occurrence, the end passed as for art. 9.

Source: DL 321/1989 [corpo] art. 16 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def art16ActionTimely (occurrence filed : Date) (againstOwnerOrOperator : Bool) : Bool :=
  againstOwnerOrOperator && ateFimEmJuizo (addYears occurrence 3) filed

/-- From 3 August 2022 the three years end on Sunday, 3 August 2025, in the judicial holidays: the
last day to sue is 1 September. -/
example : [1, 2].map (fun d => art9ActionTimely (.arrived ⟨2022, 8, 3⟩) ⟨2025, 9, d⟩) =
      [true, false] ∧
    [1, 2].map (fun d => art16ActionTimely ⟨2022, 8, 3⟩ ⟨2025, 9, d⟩ true) = [true, false] := by
  decide +kernel

/-! ## DL 274/1990 art. 4 — supplement and its funding -/

/-- Source: DL 274/1990 [corpo] art. 4 n.os 2 e 3 (vigor 2012-07-12). The monthly supplement (amount from mapa II, input) is paid in 12 monthly instalments and lost with the remuneração de exercício. -/
def art4MonthlySupplement (mapaAmount : Cents) (lostExerciseRemuneration : Bool) : Cents :=
  if lostExerciseRemuneration then 0 else mapaAmount

def art4AnnualSupplement (mapaAmount : Cents) : Cents := 12 * mapaAmount

/-- Source: DL 274/1990 [corpo] art. 4 n.º 8 b) e d) (vigor 2012-07-12). Earmarked receipts in 10⁻⁵ cent: 15 % of the listed customs fees and 4 % of the amounts retained as collection costs. -/
def art4ReceiptsBD (fees retained : Cents) : Int := scaled fees 15000 + scaled retained 4000

/-- Source: DL 274/1990 [corpo] art. 4 n.º 9 (vigor 2012-07-12). Transfer to the stabilisation fund (10⁻⁵ cent) when the b)+d) receipts fall below 35 % of the cost of the supplement. -/
def art4TopUp (receiptsBD : Int) (cost : Cents) : Int :=
  max 0 (scaled cost 35000 - receiptsBD)

/-- After the top-up the b)+d) funding always reaches 35 % of the cost. -/
theorem art4_floor_reached (r : Int) (c : Cents) : scaled c 35000 ≤ r + art4TopUp r c := by
  unfold art4TopUp; omega

/-! ## DL 274/1990 art. 6 — transition -/

/-- Source: DL 274/1990 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Integration remuneration (10⁻⁵ cent): base plus 35 % of the travel allowance, limited to the index-900 value. -/
def art6Integration (base allowance value900 : Cents) : Int :=
  min (scaled base 100000 + scaled allowance 35000) (scaled value900 100000)

inductive CustomsCategory
  | reverificadorAssessor | inspectorPrincipal | primeiroVerificadorSuperior | segundoVerificadorSuperior
  | tecSupLab1 | tecSupLab2 | analistaEspecialista | analistaPrincipal | adjuntoEspecialista | adjuntoPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 274/1990 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Index of the to-be-extinguished escalão when n.º 1 b) exceeds the category's top index (j: trainee secretário aduaneiro, 285 or 300, left out). -/
def art6ExtinctIndex : CustomsCategory → Nat
  | .reverificadorAssessor | .inspectorPrincipal => 890
  | .primeiroVerificadorSuperior => 735
  | .segundoVerificadorSuperior => 665
  | .tecSupLab1 => 690
  | .tecSupLab2 => 620
  | .analistaEspecialista => 685
  | .analistaPrincipal => 620
  | .adjuntoEspecialista => 480
  | .adjuntoPrincipal => 455

/-- Every special index stays below the index-900 limit of n.º 1 b). -/
theorem art6_indices_below_900 (c : CustomsCategory) : art6ExtinctIndex c < 900 := by
  cases c <;> decide

/-! ## DL 274/1990 art. 7 — special transition rules -/

/-- Source: DL 274/1990 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Integration in a special customs or IT career: within one year of entry into force, availability declared within 30 days, required qualification, favourable jury. -/
def art7IntegrationOk (entry declared integrated : Date) (qualification jury withinQuadro : Bool) : Bool :=
  decide (integrated ≤ addYears entry 1) && decide (declared.toDays ≤ entry.toDays + 30) &&
    qualification && jury && withinQuadro

/-- Source: DL 274/1990 [corpo] art. 7 n.º 3 a) (vigor 1900-01-01). Access to an 11.º-ano career: staff of that level with the 9.º ano and 3 years of good service in the DGA, or tesoureiros with 15 years of public service, 9 in the DGA. -/
def art7Access11 (sameLevel : Bool) (schooling dgaGoodService : Nat) (tesoureiro : Bool)
    (publicService dgaService : Nat) : Bool :=
  (sameLevel && decide (9 ≤ schooling ∧ 3 ≤ dgaGoodService)) ||
  (tesoureiro && decide (15 ≤ publicService ∧ 9 ≤ dgaService))

/-- Source: DL 274/1990 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Placement at the base category, in the escalão with equal or the next higher remuneration; current pay is safeguarded if above the last escalão. -/
def art7Placement (escaloes : List Nat) (current : Nat) : Nat :=
  match escaloes.find? (fun s => current ≤ s) with
  | some s => s
  | none => current

/-- Placement never lowers pay. -/
theorem art7_placement_no_loss (es : List Nat) (c : Nat) : c ≤ art7Placement es c := by
  unfold art7Placement
  split
  · rename_i s h
    have := List.find?_some h
    simpa using this
  · exact Nat.le_refl _

/-! ## DL 131/2008 -/

/-- Source: DL 131/2008 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Protection zone radius ≥ 3 km, surveillance zone radius ≥ 10 km, protection zone inside the surveillance zone (radii in metres). -/
def art11ZonesOk (protection surveillance : Nat) : Bool :=
  decide (3000 ≤ protection ∧ 10000 ≤ surveillance ∧ protection ≤ surveillance)

/-- The two minima alone do not guarantee the inclusion required by n.º 1. -/
theorem art11_minima_not_enough : ¬ (12000 ≤ 10000) ∧ art11ZonesOk 12000 10000 = false := by decide

/-- Source: DL 131/2008 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Exit authorisation when the alínea d) prohibitions last beyond 30 days because of new cases and cause housing problems: justified request and conditions a)-e). -/
def art14ExitAuthorisable (prohibitionDays : Nat) (newCases housingProblem justifiedRequest vetConfirmed
    allInspected clinicalNegative identified destInZone : Bool) : Bool :=
  decide (30 < prohibitionDays) && newCases && housingProblem && justifiedRequest &&
    vetConfirmed && allInspected && clinicalNegative && identified && destInZone

/-- Source: DL 131/2008 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Sensitive species may be reintroduced only after approved disinfectants, official control, vet verification and an adequate period of not less than 21 days. -/
def art17ReintroductionOk (approvedProducts officialControl vetVerified adequatePeriod : Bool)
    (daysSinceOperations : Nat) : Bool :=
  approvedProducts && officialControl && vetVerified && adequatePeriod && decide (21 ≤ daysSinceOperations)

inductive AccessorySanction | seizure | interdiction | subsidyLoss | fairsBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 131/2008 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Maximum duration (years from res judicata) of each accessory sanction; seizure (a) has none. -/
def art25MaxYears : AccessorySanction → Option Nat
  | .seizure => none
  | _ => some 2

/-- Source: DL 131/2008 [decreto] art. 25 n.os 1 e 2 (vigor 1900-01-01). A sanction ending on `ends` respects the cap counted from the conviction becoming final. -/
def art25DurationOk (s : AccessorySanction) (final ends : Date) : Bool :=
  match art25MaxYears s with
  | none => true
  | some n => decide (ends ≤ addYears final n)

/-! ## DL 239/2009 -/

/-- Who proposes a reward. -/
inductive Initiative | commanderProposal | presidentInitiative | none
  deriving DecidableEq, Repr

/-- Source: DL 239/2009 [corpo] art. 17 n.os 1 e 3 (vigor 1900-01-01). Leave of up to six days a year may be granted by the câmara municipal, on the commander's proposal or the president's initiative, to agents who distinguished themselves. -/
def art17LeaveOk (distinguished : Bool) (init : Initiative) (daysThisYear : Nat) : Bool :=
  distinguished && decide (init ≠ .none) && decide (daysThisYear ≤ 6)

/-- Source: DL 239/2009 [corpo] art. 19 (vigor 2019-09-22). Agents may hold and use a municipal firearm in service; calibre set by the câmara, at most 7,65 mm (hundredths of mm). -/
def art19FirearmOk (inService municipalWeapon : Bool) (calibreHundredthsMm : Nat) : Bool :=
  inService && municipalWeapon && decide (calibreHundredthsMm ≤ 765)

/-! ## DL 124/2011 art. 27 -/

/-- Source: DL 124/2011 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Last day to approve the organic diplomas: 60 days after entry into force (parameter). -/
def art27Deadline (entry : Date) : Date := entry.addDays 60

/-- Source: DL 124/2011 [decreto] art. 27 n.º 2 (vigor 1900-01-01). A service keeps its previous rules until its new organic diploma enters into force. -/
def art27OldRulesApply (newDiplomaInForce : Option Date) (t : Date) : Bool :=
  match newDiplomaInForce with
  | none => true
  | some d => decide (t < d)

/-! ## DL 213/2012 art. 2 -/

/-- Source: DL 213/2012 [corpo] art. 2 n.º 1 (vigor 2020-04-01). Deferred payment by voluntary agreement: RCM revitalisation measures in place, debt covering at most three months, not referred for coercive collection. -/
def art2AgreementAllowed (rcmMeasures : Bool) (monthsOfDebt : Nat) (referredForCoerciveCollection : Bool) : Bool :=
  rcmMeasures && decide (monthsOfDebt ≤ 3) && !referredForCoerciveCollection

inductive SelfEmployedDebtSource | januaryCorrection151A | annualRevision164A | other
  deriving DecidableEq, Repr

/-- Source: DL 213/2012 [corpo] art. 2 n.º 2 (vigor 2020-04-01). For self-employed workers, agreements cover debts from the January quarterly-declaration correction (CRC art. 151-A n.º 5) or the annual revision of the base (art. 164-A). -/
def art2SelfEmployedEligible (s : SelfEmployedDebtSource) : Bool := s ≠ .other

/-- Source: DL 213/2012 [corpo] art. 2 n.º 3 (vigor 2020-04-01). An agreement covers the whole debt plus late interest due and falling due until full payment. -/
def art2AgreementCovers (debt interestToDate interestUntilPayment covered : Cents) : Bool :=
  decide (covered = debt + interestToDate + interestUntilPayment)

end Law.Acts.Varios.P1848
