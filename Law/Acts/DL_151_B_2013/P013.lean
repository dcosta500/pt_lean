import Law.Common

/-!
# DL 151-B/2013 (regime jurídico da avaliação de impacte ambiental, AIA), batch 013

## Articles formalized
1 (which projects and which alterations or extensions are subject to AIA; exclusions of n.ºs 5, 6, 9, 10; refusal
of licensing without a prior AIA decision), 3 (screening: who decides, 25 days, silence in sensitive areas,
hydrocarbon consultation of at least 30 working days), 4 (exemption: 10 / 20 / 65 / 20 days and the 50 / 95-day
action periods), 7 d) (5 days to inform the AIA authority), 9 (seats of the CA; sectoral opinions 10 / 30 / 20 days
before the end of the main periods; one extension; silence = favourable), 12 (scoping: mandatory PDA for renewable
power plants, 5 / 15 / 30 / 40 days, tacit scoping after 35 / 45 days, binding for two years), 14 (instruction:
1 / 3 / 3 / 30 / 20 / 20 days, elements in at least 10 days, rejection), 15 (5 days, 30-day consultation, report in
7 days), 16 (CA final opinion 15 days before the DIA term, interruption of at most six months, DIA in 50 days,
repeated consultation of 10 days), 18 (kinds of DIA, extinction, when pre-licensing / pre-construction conditions
are allowed, n.º 10), 19 (DIA in 150 / 90 / 70 days or tacit approval, suspension from the 7th day, proposal 10 days
before), 20 (RECAPE: when required, rejection, 15-day consultation, report in 7 days, opinion 10 days before),
21 (conformity decision in 50 days or tacit, proposal 5 days before), 23 (lapse after 2 / 4 years), 24 (extension:
before lapse, 60 / 50 days, once only, tacit), 25 (alteration of the DIA: 45 / 40 days, suspension, tacit).

## Modelling choices and readings
* Day periods are abstract day indices counted as art. 46 directs («contam-se nos termos previstos no CPA», read
  from the DB); the CPA count itself is not applied. So the «30 dias úteis» of 3 n.º 9 are 30 counted days, the
  same unit as every other period. Periods in months and years (16 n.º 3, 12 n.º 10, 23) use `Date`; a term ending
  on 29 February of a non-leap year is compared by key, which is the same as ending on 1 March for `≥`.
* Facts left to judgment (significant impact on a case-by-case analysis, «circunstâncias excecionais», «motivo
  fundamentado», conditions still valid) are `Bool` inputs. Annex I-IV contents and thresholds are not in the batch:
  being in an annex, a typology, or above a threshold are inputs; thresholds are a number in the typology's unit.
* 1 n.º 3 b) iii) / n.º 4: «corresponder / corresponda ao limiar» is read as reaching it (`≥`); 20 % comparisons
  are exact (`100·x ≥ 20·y`).
* 1 n.º 7 is read as the rule for annex I projects used only for research and testing for at most two years: they are
  subject only on a case-by-case finding, i.e. n.º 7 carves them out of n.º 3 a) (otherwise n.º 7 would be idle).
* 1 n.º 10 «sempre que ... reconheçam ... respetivamente» is read as governing both defence and civil protection.
* 9 n.º 2: whether the president is one of the two AIA representatives of a) is not said; seats are listed, not
  counted.
* 16 n.º 6: the DIA term runs from the earlier of the end of the interruption fixed under n.º 3 and the delivery of
  the reformulated elements.
* 19 n.º 2 b) and c) overlap (an industrial project whose EIA conformity is checked by an accredited entity); no
  priority is given. `dia_deadline` applies c) (70 days) first, as the more specific route; `art19_b_c_overlap`
  shows the two readings differ by 20 days.

## Findings
* 3 n.º 1 assigns to the licensing entity the decision on projects «submetidos a uma análise caso a
  caso, nos termos previstos [...] no n.º 5 do artigo 1.º», but 1 n.º 5 says of those alterations
  «Não estão sujeitas a AIA nem a análise caso a caso»; the case-by-case analysis is the one of 1
  n.º 7 («com base em análise caso a caso nos termos do artigo 3.º»), which 3 n.º 1 does not list
  (`art3_n1_lists_excluded_route`, `art3_n1_omits_rd_route`). The reference to 1 n.º 5 is the same
  in the republication of DL 11/2023 (anexo XII), and art. 8 n.º 3 b) (read from the DB, not in this
  batch) repeats «no n.º 5»; 7 d) («n.os 3 a 5 do artigo 1.º») does not cover n.º 7 either. The
  reading that no entity decides on the n.º 7 projects is not taken: 1 n.º 7 itself sends them to
  art. 3.

## Notes (not findings)
* Withdrawn as a finding: 3 n.º 10 reads in the database «o prazo referido no n.º 5 inicia-se uma
  vez concluído o período de consulta pública», and n.º 5 sets no period. Declaração de Retificação
  7-A/2023, n.º 1, corrected it to «o prazo referido no n.º 4», the 25 days of the screening
  decision, and the database text of DL 11/2023 (art. 3 and the republication, anexo XII) already
  has «n.º 4». So the 25 days start when the consultation ends, and no silence counts before that.
  `art3_hydrocarbon_deadline_before_consultation_end` and
  `art3_hydrocarbon_silence_subjects_during_consultation` stay as properties of the uncorrected
  text.
* 1 n.º 3 a) «sem prejuízo do disposto no n.º 5»: n.º 5 is about alterations of annex II projects, so it never
  limits a new annex I project; harmless.
* 3 n.º 9 «documentação referida no n.º 1» (the elements are in n.º 3) and 3 n.º 11 «decisões a que se referem os
  n.os 1 e 3» (decisions are in n.ºs 1 and 6): slips with no effect on a period.
* 4 n.º 11: the 50 / 95 days equal the sum of the steps 10 + 20 + 20 and 10 + 65 + 20 when the AIA authority receives
  the request with the entity's opinion (`art4_chain_fits_n11`, `art4_chain_tight`).
* 12 n.º 9 matches n.ºs 7-8 (30 + 5, 40 + 5) (`art12_tacit_matches_steps`).
* 19 n.º 5 lets 7 days of an elements request run against the DIA term; on the 90-day route the steps of
  arts. 14-15 at their maxima plus those 7 days reach exactly the CA final-opinion date of 16 n.º 1
  (`industrial_route_no_slack`). Periods are maxima, so this is a tight schedule, not a conflict.
* 24 n.º 8 makes «os respetivos pedidos» tacitly granted after 60 / 50 days without excluding a second request,
  which n.º 7 forbids (`art24_second_request_tacit`). General administrative law on tacit acts against the law is not
  in the batch; left as a note.

## Left out
* Duties to remit, publish or communicate without a period (7 a)-c), 9 n.º 1, 18 n.º 3, 20 n.º 5,
  21 n.ºs 1, 4-6), the content of portarias, and the art. 17 hearing referred to in 21 n.º 3.
-/

namespace Law.Acts.DL_151_B_2013.P013

/-! ## Art. 1 — subjection to AIA -/

/-- Inputs for a new project under art. 1 n.ºs 3, 7, 9, 10. -/
structure NewProject where
  annexI : Bool
  annexII : Bool
  aboveThreshold : Bool          -- within the annex II thresholds
  sensitiveArea : Bool           -- partly or wholly in a sensitive area (art. 2 a))
  aiaAuthoritySignificant : Bool -- AIA authority decision under art. 3 n.º 6
  generalExclusion : Bool        -- annex II exclusions «para o caso geral»
  licensingSignificant : Bool    -- licensing entity decision under art. 3
  jointMinisterialDecision : Bool
  researchOnly : Bool            -- exclusively or essentially to develop and test new methods or products
  useMonths : Nat                -- period of use
  caseByCaseSignificant : Bool   -- case-by-case finding under n.º 7
  zerEstablishment : Bool        -- industrial establishment in a ZER
  zerEiaCovers : Bool            -- the ZER EIA included the information required for the establishment
  defenceOrCivilProtectionOnly : Bool
  ministersRecogniseAdverse : Bool

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 7 (vigor 2023-02-11). Annex I research and testing projects not used for more than two years. -/
def isShortResearch (p : NewProject) : Bool := p.annexI && p.researchOnly && p.useMonths ≤ 24

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 3 (vigor 2023-02-11). Annex I, annex II (thresholds / sensitive area / case-by-case outside thresholds) and joint ministerial decision. -/
def subjectN3 (p : NewProject) : Bool :=
  (p.annexI && !isShortResearch p) ||
  (p.annexII && (p.aboveThreshold || (p.sensitiveArea && p.aiaAuthoritySignificant) ||
    (!p.aboveThreshold && !p.sensitiveArea && !p.generalExclusion && p.licensingSignificant))) ||
  p.jointMinisterialDecision

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 9 (vigor 2023-02-11). ZER establishments covered by the ZER EIA are not subject. Source: DL 151-B/2013 [decreto] art. 1 n.º 10 (vigor 2023-02-11). Defence / civil protection projects excluded when the ministers recognise adverse effects. -/
def newProjectSubject (p : NewProject) : Bool :=
  !(p.zerEstablishment && p.zerEiaCovers) &&
  !(p.defenceOrCivilProtectionOnly && p.ministersRecogniseAdverse) &&
  (subjectN3 p || (isShortResearch p && p.caseByCaseSignificant))

/-- Which annex the altered project belongs to. -/
inductive Annex | I | II
  deriving DecidableEq, Repr

/-- Inputs for an alteration or extension under art. 1 n.ºs 4-6. Sizes in the typology's unit. -/
structure Alteration where
  annex : Annex
  previouslyAIA : Bool
  authorisedOrExecuted : Bool    -- «já autorizados, executados ou em execução»
  threshold : Option Nat         -- `none` when no threshold is fixed for the typology
  size : Nat                     -- the alteration in itself
  existing : Nat                 -- installed capacity / area of the existing project
  caseByCaseSignificant : Bool
  annexII3to9 : Bool             -- typologies of annex II n.ºs 3 to 9
  sensitiveArea : Bool           -- initial project or alteration in a sensitive area
  withinDiaArea : Bool           -- within the area of a favourable (conditional) DIA
  activityChange : Bool          -- change of activity / substances w.r.t. authorised codes
  otherTypology : Bool           -- includes a component that is itself another typology
  equipmentReplacement : Bool
  priorFavourableDia : Bool
  diaConditionsMet : Bool

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 4 (vigor 2023-02-11). Alterations subject to AIA under a), b) i)-iii), c) i)-ii). -/
def subjectN4 (a : Alteration) : Bool :=
  let aI := match a.annex, a.threshold with
    | .I, some t => decide (t ≤ a.size)
    | _, _ => false
  let b := !a.previouslyAIA && a.authorisedOrExecuted &&
    (match a.threshold with
     | some t => decide (t ≤ a.size) ||
         (decide (t ≤ a.existing + a.size) &&
           (decide (20 * a.existing ≤ 100 * a.size) || a.caseByCaseSignificant))
     | none => a.caseByCaseSignificant)
  let c := a.previouslyAIA && a.authorisedOrExecuted &&
    (match a.threshold with
     | some t => (decide (20 * t ≤ 100 * a.size) || a.size == 0) && a.caseByCaseSignificant
     | none => a.caseByCaseSignificant)
  aI || b || c

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 5 (vigor 2023-02-11). Alterations of annex II n.ºs 3-9 projects already assessed and authorised, meeting a)-d) cumulatively, escape AIA and case-by-case analysis. -/
def exemptN5 (a : Alteration) : Bool :=
  a.annexII3to9 && a.previouslyAIA && a.authorisedOrExecuted &&
  !a.sensitiveArea && a.withinDiaArea && !a.activityChange && !a.otherTypology

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 6 (vigor 2023-02-11). Equipment replacement in projects with a favourable (conditional) DIA, meeting a)-e), escapes AIA and case-by-case analysis. -/
def exemptN6 (a : Alteration) : Bool :=
  a.priorFavourableDia && a.equipmentReplacement && a.annexII3to9 && a.withinDiaArea &&
  a.diaConditionsMet && !a.sensitiveArea && !a.activityChange

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 4 (vigor 2023-02-11). Subjection of an alteration, after the exclusions of n.ºs 5 and 6. -/
def alterationSubject (a : Alteration) : Bool :=
  subjectN4 a && !exemptN5 a && !exemptN6 a

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 2 (vigor 2023-02-11). The licensing entity must refuse when the project is subject and no express or tacit AIA decision was obtained. -/
def mustRefuseLicence (subject decisionObtained : Bool) : Bool := subject && !decisionObtained

/-- 4 b) ii): a 20 % cliff. An alteration that takes a non-assessed project over the threshold is subject at
20 % of the existing size but needs a case-by-case finding at 19 %. -/
theorem art1_twenty_percent_cliff :
    let base : Alteration := ⟨.II, false, true, some 1000, 190, 1000, false, false, false, false, false,
      false, false, false, false⟩
    subjectN4 base = false ∧ subjectN4 { base with size := 200 } = true := by decide

/-- For an annex II project already assessed, even an alteration ten times the threshold is subject only on a
case-by-case finding (4 c) i)), while the same alteration of a never-assessed project is subject outright
(4 b) i)). -/
theorem art1_prior_aia_needs_case (t s : Nat) (h : t ≤ s) (r : Alteration)
    (hII : r.annex = Annex.II) (hA : r.authorisedOrExecuted = true) (hT : r.threshold = some t)
    (hS : r.size = s) (hC : r.caseByCaseSignificant = false) :
    subjectN4 { r with previouslyAIA := true } = false ∧
    subjectN4 { r with previouslyAIA := false } = true := by
  subst hS; simp [subjectN4, hII, hA, hT, hC, h]

/-- n.º 9 and n.º 10 override every head of subjection, including the joint ministerial decision. -/
theorem art1_exclusions_override (p : NewProject)
    (h : (p.zerEstablishment && p.zerEiaCovers) = true ∨
         (p.defenceOrCivilProtectionOnly && p.ministersRecogniseAdverse) = true) :
    newProjectSubject p = false := by
  rcases h with h | h <;> simp [newProjectSubject, h]

/-! ## Art. 3 — screening -/

/-- Who decides on subjection after a case-by-case analysis. -/
inductive Decider | licensingEntity | aiaAuthority | environmentMinister
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 1 (vigor 2023-02-11). Licensing entity decides. Source: DL 151-B/2013 [decreto] art. 3 n.º 6 (vigor 2023-02-11). The AIA authority decides for projects partly or wholly in a sensitive area. -/
def screeningDecider (sensitiveArea : Bool) : Decider :=
  if sensitiveArea then .aiaAuthority else .licensingEntity

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 5 (vigor 2023-02-11). A licensing entity that is also the proponent must obtain the AIA authority's opinion. -/
def mandatoryAiaOpinion (licensingIsProponent : Bool) (sensitiveArea : Bool) : Bool :=
  licensingIsProponent && screeningDecider sensitiveArea == .licensingEntity

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 4 (vigor 2023-02-11). Screening decision within 25 days of receipt of the request. -/
def screeningDeadline (receipt : Nat) : Nat := receipt + 25

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 7 (vigor 2023-02-11). Without a decision within the n.º 4 period, a project in a sensitive area is subject to AIA; outside sensitive areas the text gives no effect (`none`). -/
def screeningOutcome (sensitiveArea : Bool) (decision : Option Bool) (decidedOn receipt : Nat) : Option Bool :=
  match decision with
  | some d => if decidedOn ≤ screeningDeadline receipt then some d
              else if sensitiveArea then some true else none
  | none => if sensitiveArea then some true else none

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 9 (vigor 2023-02-11). Hydrocarbon survey / prospecting (annex II 2 b), e)), unless academic or non-profit: public consultation of at least 30 working days starting within 10 days of receipt. -/
structure HydrocarbonConsultation where
  receipt : Nat
  start : Nat
  finish : Nat
  start_ok : receipt ≤ start ∧ start ≤ receipt + 10
  length_ok : start + 30 ≤ finish

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 9 (vigor 2023-02-11). The consultation applies to hydrocarbon surveying / prospecting except academic or non-profit projects. -/
def hydrocarbonConsultationRequired (hydrocarbon academicOrNonProfit : Bool) : Bool :=
  hydrocarbon && !academicOrNonProfit

/-- Not a finding: Declaração de Retificação 7-A/2023, n.º 1, corrected «n.º 5» to «n.º 4» in 3
n.º 10, so the 25 days start when the consultation ends. In the uncorrected text, which defers no
period, the 25-day screening term of n.º 4 counted from the receipt always ends before the mandatory
consultation of n.º 9 does. -/
theorem art3_hydrocarbon_deadline_before_consultation_end (c : HydrocarbonConsultation) :
    screeningDeadline c.receipt < c.finish := by
  have := c.start_ok; have := c.length_ok; unfold screeningDeadline; omega

/-- Not a finding, for the same reason. In the uncorrected text, in a sensitive area, if the AIA
authority waits for the consultation to end before deciding, n.º 7 has already made the project
subject to AIA. -/
theorem art3_hydrocarbon_silence_subjects_during_consultation (c : HydrocarbonConsultation) (d : Bool) :
    screeningOutcome true (some d) c.finish c.receipt = some true := by
  have := art3_hydrocarbon_deadline_before_consultation_end c
  simp [screeningOutcome]; omega

/-- The case-by-case routes of art. 1. -/
inductive Art1Route | n3b_iii | n4b_ii | n4b_iii | n4c | n5 | n7
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 1 (vigor 2023-02-11). Routes whose subjection decision 3 n.º 1 gives to the licensing entity, as written. -/
def art3n1Routes : List Art1Route := [.n3b_iii, .n4b_ii, .n4b_iii, .n4c, .n5]

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 5 (vigor 2023-02-11). Whether art. 1 provides a case-by-case analysis on the route (n.º 5 excludes it). -/
def art1HasCaseByCase : Art1Route → Bool
  | .n5 => false
  | _ => true

/-- Finding: 3 n.º 1 lists a route (1 n.º 5) that art. 1 excludes from case-by-case analysis. -/
theorem art3_n1_lists_excluded_route : ∃ r ∈ art3n1Routes, art1HasCaseByCase r = false :=
  ⟨.n5, by decide, rfl⟩

/-- Finding: the case-by-case route that art. 1 does create in n.º 7 is not in 3 n.º 1. -/
theorem art3_n1_omits_rd_route : art1HasCaseByCase .n7 = true ∧ Art1Route.n7 ∉ art3n1Routes := by decide

/-! ## Art. 4 — exemption from AIA -/

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 3 (vigor 2023-10-11). The licensing entity's opinion is due 10 days after the request is filed. -/
def art4EntityDeadline (filed : Nat) : Nat := filed + 10

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 4 (vigor 2023-10-11). The AIA authority's opinion is due 20 days after it receives the request. Source: DL 151-B/2013 [decreto] art. 4 n.º 6 (vigor 2023-10-11). 65 days when other Member States are consulted. -/
def art4AiaDeadline (aiaReceipt : Nat) (transboundary : Bool) : Nat :=
  aiaReceipt + if transboundary then 65 else 20

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 7 (vigor 2023-10-11). The ministers decide within 20 days of receiving the AIA authority's opinion. -/
def art4MinisterDeadline (opinionReceipt : Nat) : Nat := opinionReceipt + 20

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 11 (vigor 2023-10-11). Without a decision within 95 or 50 days of filing (with / without consultation of other Member States), the applicant may sue for the due act. -/
def art4MayActInCourt (filed today : Nat) (transboundary decided : Bool) : Bool :=
  !decided && decide (filed + (if transboundary then 95 else 50) < today)

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 1 (vigor 2023-10-11). Exemption may be granted, on the proponent's initiative, in exceptional reasoned circumstances when AIA would defeat the project's aim and the regime's aims are met. -/
def art4ExemptionPossible (proponentRequest exceptional defeatsAim aimsMet : Bool) : Bool :=
  proponentRequest && exceptional && defeatsAim && aimsMet

/-- Each step on time, with the AIA authority receiving the request no later than the entity's opinion, keeps
the ministers' decision within the n.º 11 period. -/
theorem art4_chain_fits_n11 (filed aiaReceipt opinion decision : Nat) (tb : Bool)
    (h1 : aiaReceipt ≤ art4EntityDeadline filed) (h2 : opinion ≤ art4AiaDeadline aiaReceipt tb)
    (h3 : decision ≤ art4MinisterDeadline opinion) :
    decision ≤ filed + (if tb then 95 else 50) := by
  cases tb <;> simp [art4EntityDeadline, art4AiaDeadline, art4MinisterDeadline] at * <;> omega

/-- The n.º 11 periods equal the sum of the maxima. -/
theorem art4_chain_tight (filed : Nat) (tb : Bool) :
    art4MinisterDeadline (art4AiaDeadline (art4EntityDeadline filed) tb) = filed + (if tb then 95 else 50) := by
  cases tb <;> simp [art4EntityDeadline, art4AiaDeadline, art4MinisterDeadline] <;> omega

/-! ## Art. 7 -/

/-- Source: DL 151-B/2013 [decreto] art. 7 d) (vigor 2023-02-11). The licensing entity informs the AIA authority of its subjection decision within five days. -/
def art7NoticeDeadline (decision : Nat) : Nat := decision + 5

/-! ## Art. 9 — CA -/

/-- Seats of the CA. -/
inductive Seat | aiaPresident | aiaRep1 | aiaRep2 | water | nature | heritage | geology | marine | ccdr
  | licensing | independentExpert | health | climate | invited
  deriving DecidableEq, Repr

/-- Flags deciding the conditional seats of art. 9 n.º 2. -/
structure CAFlags where
  affectsWater : Bool
  waterAlreadyRepresented : Bool
  affectsNature : Bool
  affectsHeritage : Bool
  affectsGeology : Bool
  maritime : Bool
  marineIsAiaAuthority : Bool
  ccdrIsAiaAuthority : Bool
  licensingRepresented : Bool
  licensingIsProponent : Bool
  appointsExpert : Bool
  affectsHealth : Bool
  climateNeeded : Bool
  invitees : Bool

/-- Source: DL 151-B/2013 [decreto] art. 9 n.º 2 (vigor 2018-01-01). Seats of the CA: president and two AIA representatives, and the conditional seats b)-k). -/
def caSeats (f : CAFlags) : List Seat :=
  [.aiaPresident, .aiaRep1, .aiaRep2] ++
  (if f.affectsWater && !f.waterAlreadyRepresented then [.water] else []) ++
  (if f.affectsNature then [.nature] else []) ++
  (if f.affectsHeritage then [.heritage] else []) ++
  (if f.affectsGeology then [.geology] else []) ++
  (if f.maritime && !f.marineIsAiaAuthority then [.marine] else []) ++
  (if !f.ccdrIsAiaAuthority then [.ccdr] else []) ++
  (if !f.licensingRepresented && !f.licensingIsProponent then [.licensing] else []) ++
  (if f.licensingIsProponent && f.appointsExpert then [.independentExpert] else []) ++
  (if f.affectsHealth then [.health] else []) ++
  (if f.climateNeeded then [.climate] else []) ++
  (if f.invitees then [.invited] else [])

/-- Which procedure a sectoral opinion belongs to. -/
inductive OpinionStage | scoping | assessment | conformity
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 9 n.º 5 (vigor 2018-01-01). Sectoral opinions due 10 / 30 / 20 days before the end of the periods of arts. 12 n.º 7, 19 n.º 2 and 21 n.º 7. -/
def sectoralOpinionDeadline (stage : OpinionStage) (mainTermEnd : Nat) : Nat :=
  match stage with
  | .scoping => mainTermEnd - 10
  | .assessment => mainTermEnd - 30
  | .conformity => mainTermEnd - 20

/-- Source: DL 151-B/2013 [decreto] art. 9 n.º 6 (vigor 2018-01-01). One extension only, on a reasoned request, if the other periods are not compromised. Source: DL 151-B/2013 [decreto] art. 9 n.º 7 (vigor 2018-01-01). Missing opinion counts as favourable. -/
def sectoralOpinion (stage : OpinionStage) (mainTermEnd : Nat) (extensionsGranted : Nat)
    (extendedTo : Nat) (reasoned othersSafe : Bool) (issuedOn : Option Nat) (content : Bool) : Bool :=
  let due := if extensionsGranted = 1 && reasoned && othersSafe then extendedTo
             else sectoralOpinionDeadline stage mainTermEnd
  match issuedOn with
  | some t => if t ≤ due then content else true
  | none => true

/-! ## Art. 12 — scoping -/

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 1 (vigor 2024-12-18). The PDA is optional, except for renewable power plants and connected infrastructure. -/
def pdaMandatory (renewablePowerPlant : Bool) : Bool := renewablePowerPlant

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 3 (vigor 2024-12-18). CA set up within 5 days. Source: DL 151-B/2013 [decreto] art. 12 n.º 4 (vigor 2024-12-18). External opinions in 15 days. -/
def scopingSetupDeadline (receipt : Nat) : Nat := receipt + 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 4 (vigor 2024-12-18). External opinions within 15 days. -/
def scopingExternalDeadline (requested : Nat) : Nat := requested + 15

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 5 (vigor 2024-12-18). Optional consultation of 15 days. Source: DL 151-B/2013 [decreto] art. 12 n.º 6 (vigor 2024-12-18). Report to the CA within 5 days of its end. -/
def scopingReportDeadline (consultationStart : Nat) : Nat := consultationStart + 15 + 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 7 (vigor 2024-12-18). CA opinion within 30 days of receipt of the PDA, 40 with consultation. -/
def scopingCaDeadline (receipt : Nat) (consultation : Bool) : Nat :=
  receipt + if consultation then 40 else 30

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 8 (vigor 2024-12-18). Decision communicated within 5 days of the end of the n.º 7 periods. -/
def scopingDecisionDeadline (receipt : Nat) (consultation : Bool) : Nat :=
  scopingCaDeadline receipt consultation + 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 9 (vigor 2024-12-18). Without a decision within 45 / 35 days of receipt, the scope is the proponent's proposal. -/
def scopingTacitAt (receipt : Nat) (consultation : Bool) : Nat :=
  receipt + if consultation then 45 else 35

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 10 (vigor 2024-12-18). The scope binds for two years unless facts or law change manifestly and substantially. -/
def scopingBinding (decided now : Date) (manifestChange : Bool) : Bool :=
  !manifestChange && decide (now.key < ({ decided with y := decided.y + 2 } : Date).key)

theorem art12_tacit_matches_steps (r : Nat) (c : Bool) :
    scopingDecisionDeadline r c = scopingTacitAt r c := by
  cases c <;> simp [scopingDecisionDeadline, scopingCaDeadline, scopingTacitAt] <;> omega

/-! ## Art. 14 — instruction -/

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 2 (vigor 2023-02-11). SILiAmb forwards the EIA to the licensing entity within one day. -/
def siliambForwardDeadline (submitted : Nat) : Nat := submitted + 1

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 3 (vigor 2023-02-11). Missing mandatory elements not obtainable ex officio, not cured in the period fixed: preliminary rejection. -/
def art14Rejected (missingMandatory obtainableExOfficio curedInTime : Bool) : Bool :=
  missingMandatory && !obtainableExOfficio && !curedInTime

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 4 (vigor 2023-02-11). Elements sent to the entities within 3 days. Source: DL 151-B/2013 [decreto] art. 14 n.º 5 (vigor 2023-02-11). CA constituted at the end of a further 3 days. -/
def caConstitutedAt (allElements sent : Nat) (_ : sent ≤ allElements + 3) : Nat := sent + 3

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 7 (vigor 2023-02-11). Conformity in 30 days from the CA's constitution. Source: DL 151-B/2013 [decreto] art. 14 n.º 8 (vigor 2023-02-11). 20 days for projects under the industrial activity regime. -/
def conformityDeadline (constituted : Nat) (industrial : Bool) : Nat :=
  constituted + if industrial then 20 else 30

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 10 (vigor 2023-02-11). Period for the reformulated RNT / elements: never under 10 days; otherwise the procedure does not proceed. -/
def elementsPeriodValid (period : Nat) : Bool := 10 ≤ period

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 10 (vigor 2023-02-11). The procedure proceeds only if the elements arrive within the period fixed. Source: DL 151-B/2013 [decreto] art. 14 n.º 11 (vigor 2023-02-11). Non-conformity ends the procedure. -/
def art14Proceeds (elementsRequested elementsOnTime conforming : Bool) : Bool :=
  (!elementsRequested || elementsOnTime) && conforming

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 12 (vigor 2023-02-11). External entities give their opinion within 20 days. -/
def art14ExternalDeadline (requested : Nat) : Nat := requested + 20

/-! ## Arts. 15, 16 — consultation, final opinion, DIA after interruption -/

/-- Source: DL 151-B/2013 [decreto] art. 15 n.º 1 (vigor 2018-01-01). Publicity within 5 days of the conformity decision; 30-day consultation. Source: DL 151-B/2013 [decreto] art. 15 n.º 2 (vigor 2018-01-01). Report to the CA within 7 days of its end. -/
def consultationReportDeadline (conformityDecision : Nat) : Nat := conformityDecision + 5 + 30 + 7

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 1 (vigor 2018-01-01). CA final opinion due 15 days before the end of the art. 19 n.º 2 period. -/
def caFinalOpinionDeadline (diaTermEnd : Nat) : Nat := diaTermEnd - 15

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 3 (vigor 2018-01-01). Interruption for reformulation fixed at most six months. -/
def interruptionValid (start fixedEnd : Date) : Bool :=
  let six : Date := if start.m ≤ 6 then { start with m := start.m + 6 } else { start with y := start.y + 1, m := start.m - 6 }
  decide (fixedEnd.key ≤ six.key)

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 6 (vigor 2018-01-01). DIA within 50 days of the end of the interruption or of delivery of the elements, if earlier. Source: DL 151-B/2013 [decreto] art. 16 n.º 4 (vigor 2018-01-01). Delivery ends the suspension. -/
def diaAfterInterruptionDeadline (interruptionEnd : Nat) (delivered : Option Nat) : Nat :=
  (match delivered with
   | some d => min d interruptionEnd
   | none => interruptionEnd) + 50

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 5 (vigor 2018-01-01). A repeated public consultation lasts 10 days. -/
def repeatedConsultationDays : Nat := 10

/-! ## Art. 18 — DIA content -/

inductive Dia | favourable | conditional | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 18 n.º 2 (vigor 2023-02-11). An unfavourable DIA extinguishes the procedure. -/
def diaExtinguishes (d : Dia) : Bool := d == .unfavourable

/-- Source: DL 151-B/2013 [decreto] art. 18 n.º 10 (vigor 2023-02-11). When the only objection is incompatibility with territorial plans, the DIA is favourable conditional on plan dynamics; otherwise the authority's assessment. -/
def diaKind (onlyObjectionIsPlan : Bool) (assessment : Dia) : Dia :=
  if onlyObjectionIsPlan then .conditional else assessment

/-- When a DIA condition must be met. -/
inductive ConditionTiming | beforeLicensing | beforeConstruction | later
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 18 n.º 6 (vigor 2023-02-11). Pre-licensing conditions only when they may affect the final design; n.º 7: pre-construction conditions only for construction-phase impacts. -/
def conditionAllowed (d : Dia) (t : ConditionTiming) (affectsDesign forConstructionImpacts : Bool) : Bool :=
  d == .conditional &&
  match t with
  | .beforeLicensing => affectsDesign
  | .beforeConstruction => forConstructionImpacts
  | .later => true

theorem art18_plan_only_not_unfavourable (a : Dia) : diaExtinguishes (diaKind true a) = false := rfl

/-! ## Art. 19 — DIA period -/

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 2 (vigor 2023-02-11). DIA in 150 days from submission; 90 for industrial and PIN projects; 70 with an accredited entity's conformity check (applied first, see header). -/
def diaTermDays (industrialOrPin accredited : Bool) : Nat :=
  if accredited then 70 else if industrialOrPin then 90 else 150

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 5 (vigor 2023-02-11). After a request for elements, the count is suspended only from the 7th day after receipt without compliance, until compliance. -/
def suspendedDays (received : Nat) (compliedOn : Nat) : Nat := compliedOn - (received + 7)

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 2 (vigor 2023-02-11). End of the DIA term, with the suspension of n.º 5. Source: DL 151-B/2013 [decreto] art. 19 n.º 6 (vigor 2023-02-11). No term (`none`) under reciprocal consultation. -/
def diaDeadline (submitted : Nat) (industrialOrPin accredited reciprocal : Bool) (suspension : Nat) : Option Nat :=
  if reciprocal then none else some (submitted + diaTermDays industrialOrPin accredited + suspension)

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 2 (vigor 2023-02-11). No DIA by the end of the term: tacit approval. -/
def diaTacit (deadline : Option Nat) (issued : Bool) (today : Nat) : Bool :=
  match deadline with
  | some e => !issued && decide (e < today)
  | none => false

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 1 (vigor 2023-02-11). The AIA authority issues the DIA, the environment minister when the AIA authority is the proponent. -/
def diaIssuer (aiaIsProponent : Bool) : Decider := if aiaIsProponent then .environmentMinister else .aiaAuthority

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 8 (vigor 2023-02-11). In that case the proposal reaches the minister 10 days before the end of the term. -/
def diaProposalDeadline (termEnd : Nat) : Nat := termEnd - 10

/-- The two readings of an industrial project with accredited conformity check differ by 20 days. -/
theorem art19_b_c_overlap : diaTermDays true true = 70 ∧ diaTermDays true false - diaTermDays true true = 20 := by
  decide

/-- On the 90-day route, the maximal steps of arts. 14-15 (3 + 3 + 20 days, then 5 + 30 + 7) plus the 7 days of an
elements request that 19 n.º 5 does not suspend reach exactly the CA final-opinion date of 16 n.º 1. -/
theorem industrial_route_no_slack (s : Nat) :
    consultationReportDeadline (conformityDeadline (s + 3 + 3) true) + 7 =
      caFinalOpinionDeadline (s + diaTermDays true false) := by
  simp [consultationReportDeadline, conformityDeadline, caFinalOpinionDeadline, diaTermDays]

/-! ## Arts. 20, 21 — conformity of the execution project (RECAPE) -/

inductive Phase | studyOrPreliminary | execution
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 1 (vigor 2023-02-11). Conformity check required when AIA took place on a preliminary study or draft project. -/
def recapeRequired (p : Phase) : Bool := p == .studyOrPreliminary

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 4 (vigor 2023-02-11). Missing n.º 2 elements: preliminary rejection. -/
def recapeRejected (projectPresent recapePresent : Bool) : Bool := !(projectPresent && recapePresent)

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 2 (vigor 2023-02-11). Channel: licensing platform, SILiAmb when there is none or no licensing (forwarded in one day); n.º 3: directly to the AIA authority when no licensing procedure is defined. -/
inductive RecapeChannel | licensingPlatform | siliamb | aiaAuthorityDirect
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 2 (vigor 2023-02-11). Submission channel for the RECAPE; n.º 3 direct submission when no licensing procedure is defined. -/
def recapeChannel (licensingProcedureDefined licensingHasPlatform : Bool) : RecapeChannel :=
  if !licensingProcedureDefined then .aiaAuthorityDirect
  else if licensingHasPlatform then .licensingPlatform else .siliamb

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 6 (vigor 2023-02-11). 15-day consultation. Source: DL 151-B/2013 [decreto] art. 20 n.º 7 (vigor 2023-02-11). Report within 7 days of its end. -/
def recapeReportDeadline (consultationStart : Nat) : Nat := consultationStart + 15 + 7

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 8 (vigor 2023-02-11). The CA's final opinion reaches the AIA authority 10 days before the end of the art. 21 n.º 7 period. -/
def recapeCaOpinionDeadline (decisionTermEnd : Nat) : Nat := decisionTermEnd - 10

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 7 (vigor 2023-02-11). Conformity decision within 50 days of receipt of the documentation, else tacit approval. -/
def conformityDecisionDeadline (receipt : Nat) : Nat := receipt + 50

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 7 (vigor 2023-02-11). Tacit approval after the 50 days without a decision. -/
def conformityTacit (receipt today : Nat) (decided : Bool) : Bool :=
  !decided && decide (conformityDecisionDeadline receipt < today)

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 2 (vigor 2023-02-11). The environment minister decides when the AIA authority is the proponent; n.º 8: proposal 5 days before the end of the term. -/
def conformityProposalDeadline (receipt : Nat) : Nat := conformityDecisionDeadline receipt - 5

/-! ## Art. 23 — lapse -/

inductive Decision | scopingDecision | diaExecution | diaPreliminary | conformityDecision
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 23 n.ºs 1-4 (vigor 2014-03-29). Years after which each decision lapses: 2 for the scoping decision (from notification), 4 for the others (from issue). -/
def lapseYears : Decision → Nat
  | .scopingDecision => 2
  | _ => 4

/-- Source: DL 151-B/2013 [decreto] art. 23 n.ºs 1-4 (vigor 2014-03-29). A decision lapses when the period ends without the required step (AIA started; execution started; conformity check requested) and without an extension under n.º 5. Source: DL 151-B/2013 [decreto] art. 23 n.º 6 (vigor 2014-03-29). Lapse requires a new AIA procedure. -/
def lapsed (d : Decision) (from_ now : Date) (stepTaken extended : Bool) : Bool :=
  !stepTaken && !extended && decide (({ from_ with y := from_.y + lapseYears d } : Date).key ≤ now.key)

/-! ## Art. 24 — extension -/

/-- Source: DL 151-B/2013 [decreto] art. 24 n.º 3 (vigor 2023-02-11). Extension of the DIA decided in at most 60 days; n.º 4: of the conformity decision in 50 days. -/
def extensionDecisionDays (ofDia : Bool) : Nat := if ofDia then 60 else 50

/-- Source: DL 151-B/2013 [decreto] art. 24 (vigor 2023-02-11). Outcome of an extension request: filed before lapse (n.º 1), elements delivered if requested (n.º 6), granted only once and if the conditions remain valid (n.º 7), tacitly granted without a decision in time (n.º 8). -/
def extensionGranted (filedBeforeLapse elementsRequested elementsDelivered : Bool)
    (priorExtensions : Nat) (conditionsValid : Bool) (decision : Option Bool) (decidedOn requested : Nat)
    (ofDia : Bool) : Bool :=
  filedBeforeLapse && (!elementsRequested || elementsDelivered) &&
  match decision with
  | some d => if decidedOn ≤ requested + extensionDecisionDays ofDia then
                d && priorExtensions == 0 && conditionsValid
              else true
  | none => true

/-- Note: a second request left undecided is tacitly granted under n.º 8 although n.º 7 allows one extension. -/
theorem art24_second_request_tacit (r : Nat) (ofDia : Bool) :
    extensionGranted true false false 1 false none 0 r ofDia = true := rfl

/-! ## Art. 25 — alteration of the DIA -/

/-- Source: DL 151-B/2013 [decreto] art. 25 n.º 3 (vigor 2018-01-01). Alteration of the DIA decided in 45 days; n.º 4: of the conformity decision in 40 days; n.º 5: suspended while requested elements are unanswered. -/
def alterationDeadline (requested : Nat) (ofDia : Bool) (suspension : Nat) : Nat :=
  requested + (if ofDia then 45 else 40) + suspension

/-- Source: DL 151-B/2013 [decreto] art. 25 n.º 6 (vigor 2018-01-01). Elements not delivered in time and no extension asked: request void. Source: DL 151-B/2013 [decreto] art. 25 n.º 7 (vigor 2018-01-01). No decision in time: tacitly granted. -/
def alterationTacit (requested today : Nat) (ofDia : Bool) (suspension : Nat)
    (elementsFailed decided : Bool) : Bool :=
  !elementsFailed && !decided && decide (alterationDeadline requested ofDia suspension < today)

/-- Source: DL 151-B/2013 [decreto] art. 25 n.º 2 (vigor 2018-01-01). Alteration on the AIA authority's initiative only after hearing the proponent on feasibility, or on the proponent's request; n.º 1: reasoned grounds required. -/
def alterationMayStart (aiaInitiative proponentHeard proponentRequest grounded : Bool) : Bool :=
  grounded && ((aiaInitiative && proponentHeard) || proponentRequest)

end Law.Acts.DL_151_B_2013.P013
