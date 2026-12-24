import Law.Common
import Law.Prazos.Suspensos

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
* Art. 46: «Os prazos previstos no presente decreto-lei contam-se nos termos previstos no CPA.» The
  periods in days are counted by `cpaEnd C false` on the calendar `C`, as in batch 014: working
  days, the day of the event not counted, and an end on a day on which the service is closed moves
  to the next one on which it is open (DL 4/2015 [anexo] art. 87).
* The periods counted back from an end (9 n.º 5, 16 n.º 1, 19 n.º 8, 20 n.º 8 and 21 n.º 8) and the
  suspension of 19 n.º 5 stay in indices of counted days: working days numbered in sequence, and not
  days of `C`. The days of suspension are then added to the period.
* Periods in months and years use `Date` and `addMonths` (the corresponding day, or the last day of
  the month). The two years of 12 n.º 10 and the terms of 23 are validities: the last day counts,
  and the end does not pass from a Sunday or holiday.
* A silence has effect only after the last day, and a late act does not undo it (`tacitAfter`). So 3
  n.º 7, 9 n.º 7 and 24 n.º 8 take the present day, and give `none` or `false` before the end.
* 19 n.º 2, 21 n.º 7, 24 n.º 8 and 25 n.º 7: what must come in time is the decision, as the articles
  say («é emitida», «proferida decisão»). The other reading looks at the notification: 22 n.º 1 lets
  the licence be given after the term «sem que a decisão expressa seja notificada», and CPA art. 130
  n.º 2 asks that it be sent by the first working day after the term (`tacitByNotification`).
* 20 n.os 2 b) and 3: a project of a kind with no licensing procedure defined goes straight to the
  AIA authority, and this exception comes first. One that is only not subject to the procedure that
  exists goes through SILiAmb. The text does not say how to tell the two cases apart, so they are
  inputs.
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
* 19 n.º 2 b) and c) overlap (an industrial project whose EIA conformity is checked by an
  accredited entity); no priority is given. `diaTermDays` applies c) (70 days) first, as the more
  specific route; `art19_b_c_overlap` shows the two readings differ by 20 days.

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
  has «n.º 4». So the 25 days start when the consultation ends (`screeningDeadline`), and no silence
  counts before that.
* 19 n.º 4 reads «(Revogado.)» in the database. Declaração de Retificação 7-A/2023, n.º 3, corrected
  that, and the republication of DL 11/2023 (anexo XII) has the text of the n.º 4: on tacit
  approval, the licensing decision gives the reasons of fact and law. It has no period and is not
  formalized.
* 1 n.º 3 a) «sem prejuízo do disposto no n.º 5»: n.º 5 is about alterations of annex II projects, so it never
  limits a new annex I project; harmless.
* 3 n.º 9 «documentação referida no n.º 1» (the elements are in n.º 3) and 3 n.º 11 «decisões a que se referem os
  n.os 1 e 3» (decisions are in n.ºs 1 and 6): slips with no effect on a period.
* 4 n.º 11: the 50 / 95 days equal the sum of the steps 10 + 20 + 20 and 10 + 65 + 20 when the AIA authority receives
  the request with the entity's opinion (`art4_chain_fits_n11`, `art4_chain_tight`), on a calendar
  without tolerância de ponto.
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
* 3 n.os 3, 8 and 11 (elements of the request, notice, content of the decision); 4 n.os 8 to 10
  (communication and publicity of the exemption); 14 n.º 13, except for its effect on the DIA term;
  18 n.os 4, 5, 8 and 9 (content and grounds of the conditions); 19 n.º 7 (shorter periods in the
  schedule of a PIN project, which are not in the text); 21 n.º 9; 25 n.º 8.
-/

namespace Law.Acts.DL_151_B_2013.P013

open Law.Prazos (Adequate Cal addC_add addC_ge addC_lt addC_mono_s addMonths calendario
  cpaEnd cpa_transfer_idle roll_ge roll_mono)

/-! ## Art. 46 — counting of periods -/

/-- A later start never brings the end forward. -/
theorem cpaEnd_mono_start (C : Cal) {start later : Nat} (h : start ≤ later) (days : Nat) :
    cpaEnd C false start days ≤ cpaEnd C false later days :=
  roll_mono C.opn (addC_mono_s C.biz h days)

/-- Two periods in sequence end with their sum, on a calendar without tolerância de ponto. -/
theorem cpaEnd_chain (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (start j k : Nat) :
    cpaEnd C false (cpaEnd C false start (j + 1)) (k + 1) =
      cpaEnd C false start (j + 1 + (k + 1)) := by
  rw [cpa_transfer_idle C hC hA start j, cpa_transfer_idle C hC hA _ k, ← addC_add]
  exact (cpa_transfer_idle C hC hA start (j + 1 + k)).symm

/-- A silence has effect when the term has ended and no act was done by its last day. An act done
later does not undo it. -/
def tacitAfter (termEnd : Nat) (act : Option Nat) (today : Nat) : Bool :=
  decide (termEnd < today) && act.all (fun day => decide (termEnd < day))

/-- Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11). The other reading of the tacit
approvals: the notification must be sent (`sent`) by the first working day after the term. -/
def tacitByNotification (C : Cal) (termEnd : Nat) (sent : Option Nat) (today : Nat) : Bool :=
  tacitAfter (cpaEnd C false termEnd 1) sent today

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
  authorised : Bool              -- «já autorizados»
  executedOrUnderway : Bool      -- «executados ou em execução»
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
  defenceOrCivilProtectionOnly : Bool
  ministersRecogniseAdverse : Bool

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 4 (vigor 2023-02-11). Alterations subject to AIA under a), b) i)-iii), c) i)-ii). -/
def subjectN4 (a : Alteration) : Bool :=
  let aI := match a.annex, a.threshold with
    | .I, some t => decide (t ≤ a.size)
    | _, _ => false
  let b := !a.previouslyAIA && (a.authorised || a.executedOrUnderway) &&
    (match a.threshold with
     | some t => decide (t ≤ a.size) ||
         (decide (t ≤ a.existing + a.size) &&
           (decide (20 * a.existing ≤ 100 * a.size) || a.caseByCaseSignificant))
     | none => a.caseByCaseSignificant)
  let c := a.previouslyAIA && (a.authorised || a.executedOrUnderway) &&
    (match a.threshold with
     | some t => (decide (20 * t ≤ 100 * a.size) || a.size == 0) && a.caseByCaseSignificant
     | none => a.caseByCaseSignificant)
  aI || b || c

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 5 (vigor 2023-02-11). Alterations of annex II n.ºs
3-9 projects, executed or under way, that were assessed and authorised («executados ou em execução,
que, tendo sido submetidos a AIA, já foram autorizados») and meet a)-d) cumulatively, escape AIA and
case-by-case analysis. -/
def exemptN5 (a : Alteration) : Bool :=
  a.annexII3to9 && a.previouslyAIA && a.authorised && a.executedOrUnderway &&
  !a.sensitiveArea && a.withinDiaArea && !a.activityChange && !a.otherTypology

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 6 (vigor 2023-02-11). Equipment replacement in projects with a favourable (conditional) DIA, meeting a)-e), escapes AIA and case-by-case analysis. -/
def exemptN6 (a : Alteration) : Bool :=
  a.priorFavourableDia && a.equipmentReplacement && a.annexII3to9 && a.withinDiaArea &&
  a.diaConditionsMet && !a.sensitiveArea && !a.activityChange

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 4 (vigor 2023-02-11). Subjection of an alteration,
after the exclusions of n.ºs 5, 6 and 10 (defence and civil protection). -/
def alterationSubject (a : Alteration) : Bool :=
  subjectN4 a && !exemptN5 a && !exemptN6 a &&
  !(a.defenceOrCivilProtectionOnly && a.ministersRecogniseAdverse)

/-- Source: DL 151-B/2013 [decreto] art. 1 n.º 2 (vigor 2023-02-11). The licensing entity must
refuse when the project is subject, no express or tacit AIA decision was obtained and there is no
full exemption from the procedure under art. 4 (`exempted`). -/
def mustRefuseLicence (subject exempted decisionObtained : Bool) : Bool :=
  subject && !exempted && !decisionObtained

/-- 4 b) ii): a 20 % cliff. An alteration of a non-assessed project that is at the threshold is
subject at 20 % of the existing size but needs a case-by-case finding at 19 %. -/
theorem art1_twenty_percent_cliff :
    let base : Alteration := ⟨.II, false, true, true, some 1000, 190, 1000, false, false, false,
      false, false, false, false, false, false, false, false⟩
    subjectN4 base = false ∧ subjectN4 { base with size := 200 } = true := by decide

/-- An assessed project extended by 20 % of the threshold, with a case-by-case finding: n.º 5
excludes it when it is authorised and under way, and not with only one of the two. -/
example :
    let base : Alteration := ⟨.II, true, true, true, some 1000, 200, 1000, true, true, false, true,
      false, false, false, false, false, false, false⟩
    [base, { base with executedOrUnderway := false }, { base with authorised := false }].map
      alterationSubject = [false, true, true] := by decide

/-- For an annex II project already assessed, even an alteration ten times the threshold is subject only on a
case-by-case finding (4 c) i)), while the same alteration of a never-assessed project is subject outright
(4 b) i)). -/
theorem art1_prior_aia_needs_case (t s : Nat) (h : t ≤ s) (r : Alteration)
    (hII : r.annex = Annex.II) (hA : r.authorised = true) (hT : r.threshold = some t)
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

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 4 (vigor 2023-02-11). Screening decision within 25
days of receipt of the request. In the cases of n.º 9 they start when the public consultation ends
(n.º 10, corrected by Declaração de Retificação 7-A/2023, n.º 1). -/
def screeningDeadline (C : Cal) (receipt : Nat) (consultationEnd : Option Nat) : Nat :=
  cpaEnd C false (consultationEnd.getD receipt) 25

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 7 (vigor 2023-02-11). Without a decision within the
n.º 4 period, a project in a sensitive area is subject to AIA. Outside sensitive areas silence has
no effect, and a late decision (day, subject or not) still counts. `none`: nothing decided yet. -/
def screeningOutcome (C : Cal) (sensitiveArea : Bool) (decision : Option (Nat × Bool))
    (receipt : Nat) (consultationEnd : Option Nat) (today : Nat) : Option Bool :=
  let due := screeningDeadline C receipt consultationEnd
  if sensitiveArea && tacitAfter due (decision.map Prod.fst) today then some true
  else decision.map Prod.snd

/-- Hydrocarbon prospecting in a sensitive area: request of 2 March 2026, consultation until 28
April and decision of non-subjection on 20 May. The 25 days end on 3 June. Counted from the request,
they would have ended in April. -/
example :
    let day (month number : Nat) : Nat := Date.toDays ⟨2026, month, number⟩
    let outcome (decision : Option (Nat × Bool)) (today : Nat) : Option Bool :=
      screeningOutcome calendario true decision (day 3 2) (some (day 4 28)) today
    outcome (some (day 5 20, false)) (day 5 20) = some false ∧
      outcome none (day 6 3) = none ∧ outcome none (day 6 5) = some true := by
  decide +kernel

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 9 (vigor 2023-02-11). Hydrocarbon survey /
prospecting (annex II 2 b), e)), unless academic or non-profit: public consultation of at least 30
working days starting within 10 days of receipt. -/
structure HydrocarbonConsultation (C : Cal) where
  receipt : Nat
  start : Nat
  finish : Nat
  start_ok : receipt ≤ start ∧ start ≤ cpaEnd C false receipt 10
  length_ok : cpaEnd C false start 30 ≤ finish

/-- Source: DL 151-B/2013 [decreto] art. 3 n.º 9 (vigor 2023-02-11). The consultation applies to hydrocarbon surveying / prospecting except academic or non-profit projects. -/
def hydrocarbonConsultationRequired (hydrocarbon academicOrNonProfit : Bool) : Bool :=
  hydrocarbon && !academicOrNonProfit

/-- The screening period always ends after the consultation does. -/
theorem art3_deadline_after_consultation (C : Cal) (c : HydrocarbonConsultation C) :
    c.finish < screeningDeadline C c.receipt (some c.finish) := by
  have h1 : c.finish + 25 ≤ Law.Prazos.addC C.biz c.finish 25 := addC_ge C.biz c.finish 25
  have h2 := roll_ge C.opn (Law.Prazos.addC C.biz c.finish 25)
  have h3 : screeningDeadline C c.receipt (some c.finish) =
      Law.Prazos.roll C.opn (Law.Prazos.addC C.biz c.finish 25) := by
    simp [screeningDeadline, cpaEnd]
  omega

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
def art4EntityDeadline (C : Cal) (filed : Nat) : Nat := cpaEnd C false filed 10

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 4 (vigor 2023-10-11). The AIA authority's opinion is due 20 days after it receives the request. Source: DL 151-B/2013 [decreto] art. 4 n.º 6 (vigor 2023-10-11). 65 days when other Member States are consulted. -/
def art4AiaDeadline (C : Cal) (aiaReceipt : Nat) (transboundary : Bool) : Nat :=
  cpaEnd C false aiaReceipt (if transboundary then 65 else 20)

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 7 (vigor 2023-10-11). The ministers decide within 20 days of receiving the AIA authority's opinion. -/
def art4MinisterDeadline (C : Cal) (opinionReceipt : Nat) : Nat := cpaEnd C false opinionReceipt 20

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 11 (vigor 2023-10-11). End of the 95 or 50 days from
the filing (with / without consultation of other Member States). -/
def art4DecisionTerm (C : Cal) (filed : Nat) (transboundary : Bool) : Nat :=
  cpaEnd C false filed (if transboundary then 95 else 50)

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 11 (vigor 2023-10-11). Without a decision by that
end, the applicant may sue for the due act. The absence of a decision is judged today: this is not a
tacit approval, and a late decision ends it. -/
def art4MayActInCourt (C : Cal) (filed today : Nat) (transboundary decided : Bool) : Bool :=
  !decided && decide (art4DecisionTerm C filed transboundary < today)

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 1 (vigor 2023-10-11). Exemption may be granted, on the proponent's initiative, in exceptional reasoned circumstances when AIA would defeat the project's aim and the regime's aims are met. -/
def art4ExemptionPossible (proponentRequest exceptional defeatsAim aimsMet : Bool) : Bool :=
  proponentRequest && exceptional && defeatsAim && aimsMet

/-- The n.º 11 periods equal the sum of the maxima. -/
theorem art4_chain_tight (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (filed : Nat) (tb : Bool) :
    art4MinisterDeadline C (art4AiaDeadline C (art4EntityDeadline C filed) tb) =
      art4DecisionTerm C filed tb := by
  cases tb
  · exact (congrArg (cpaEnd C false · 20) (cpaEnd_chain C hC hA filed 9 19)).trans
      (cpaEnd_chain C hC hA filed 29 19)
  · exact (congrArg (cpaEnd C false · 20) (cpaEnd_chain C hC hA filed 9 64)).trans
      (cpaEnd_chain C hC hA filed 74 19)

/-- Each step on time, with the AIA authority receiving the request no later than the entity's
opinion, keeps the ministers' decision within the n.º 11 period. -/
theorem art4_chain_fits_n11 (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (filed aiaReceipt opinion decision : Nat) (tb : Bool)
    (h1 : aiaReceipt ≤ art4EntityDeadline C filed) (h2 : opinion ≤ art4AiaDeadline C aiaReceipt tb)
    (h3 : decision ≤ art4MinisterDeadline C opinion) :
    decision ≤ art4DecisionTerm C filed tb := by
  rw [← art4_chain_tight C hC hA filed tb]
  exact Nat.le_trans h3 (cpaEnd_mono_start C (Nat.le_trans h2 (cpaEnd_mono_start C h1 _)) 20)

/-! ## Art. 7 -/

/-- Source: DL 151-B/2013 [decreto] art. 7 d) (vigor 2023-02-11). The licensing entity informs the AIA authority of its subjection decision within five days. -/
def art7NoticeDeadline (C : Cal) (decision : Nat) : Nat := cpaEnd C false decision 5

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

/-- Source: DL 151-B/2013 [decreto] art. 9 n.os 6 and 7 (vigor 2018-01-01). One extension only, on a
reasoned request, if the other periods are not compromised. An opinion not given in time counts as
favourable, from the day after the last; `none` before that. All days are indices of counted days.
-/
def sectoralOpinion (stage : OpinionStage) (mainTermEnd extensionsGranted extendedTo : Nat)
    (reasoned othersSafe : Bool) (opinion : Option (Nat × Bool)) (today : Nat) : Option Bool :=
  let due := if extensionsGranted = 1 && reasoned && othersSafe then extendedTo
             else sectoralOpinionDeadline stage mainTermEnd
  if tacitAfter due (opinion.map Prod.fst) today then some true else opinion.map Prod.snd

/-- Scoping term ending on day 30, so the opinion is due on day 20. Unfavourable on day 20: it
counts. On day 25: too late. Nothing yet on day 20: no effect. -/
example : [(some (20, false), 21), (some (25, false), 26), (none, 20), (none, 21)].map (fun given =>
    sectoralOpinion .scoping 30 0 0 false false given.1 given.2) =
    [some false, some true, none, some true] := by decide

/-! ## Art. 12 — scoping -/

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 1 (vigor 2024-12-18). The PDA is optional, except for renewable power plants and connected infrastructure. -/
def pdaMandatory (renewablePowerPlant : Bool) : Bool := renewablePowerPlant

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 3 (vigor 2024-12-18). CA set up, and external
opinions asked for, within 5 days. -/
def scopingSetupDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false receipt 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 4 (vigor 2024-12-18). External opinions within 15 days. -/
def scopingExternalDeadline (C : Cal) (requested : Nat) : Nat := cpaEnd C false requested 15

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 5 (vigor 2024-12-18). Optional consultation of 15 days. Source: DL 151-B/2013 [decreto] art. 12 n.º 6 (vigor 2024-12-18). Report to the CA within 5 days of its end. -/
def scopingReportDeadline (C : Cal) (consultationStart : Nat) : Nat :=
  cpaEnd C false (cpaEnd C false consultationStart 15) 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 7 (vigor 2024-12-18). CA opinion within 30 days of receipt of the PDA, 40 with consultation. -/
def scopingCaDeadline (C : Cal) (receipt : Nat) (consultation : Bool) : Nat :=
  cpaEnd C false receipt (if consultation then 40 else 30)

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 8 (vigor 2024-12-18). Decision communicated within 5 days of the end of the n.º 7 periods. -/
def scopingDecisionDeadline (C : Cal) (receipt : Nat) (consultation : Bool) : Nat :=
  cpaEnd C false (scopingCaDeadline C receipt consultation) 5

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 9 (vigor 2024-12-18). Last of the 45 / 35 days from
the receipt, with / without public consultation. -/
def scopingTacitTerm (C : Cal) (receipt : Nat) (consultation : Bool) : Nat :=
  cpaEnd C false receipt (if consultation then 45 else 35)

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 9 (vigor 2024-12-18). Without a decision (`decided`:
its day) by that day, the scope is the proponent's proposal, from the next day on. -/
def scopingTacit (C : Cal) (receipt : Nat) (consultation : Bool) (decided : Option Nat)
    (today : Nat) : Bool :=
  tacitAfter (scopingTacitTerm C receipt consultation) decided today

/-- Source: DL 151-B/2013 [decreto] art. 12 n.º 10 (vigor 2024-12-18). The scope binds for two
years, the last day included, unless facts or law change manifestly and substantially. -/
def scopingBinding (decided now : Date) (manifestChange : Bool) : Bool :=
  !manifestChange && decide (now ≤ addMonths decided 24)

theorem art12_tacit_matches_steps (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (receipt : Nat) (consultation : Bool) :
    scopingDecisionDeadline C receipt consultation = scopingTacitTerm C receipt consultation := by
  cases consultation
  · exact cpaEnd_chain C hC hA receipt 29 4
  · exact cpaEnd_chain C hC hA receipt 39 4

/-! ## Art. 14 — instruction -/

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 2 (vigor 2023-02-11). SILiAmb forwards the EIA to the licensing entity within one day. -/
def siliambForwardDeadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 1

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 3 (vigor 2023-02-11). Missing mandatory elements not obtainable ex officio, not cured in the period fixed: preliminary rejection. -/
def art14Rejected (missingMandatory obtainableExOfficio curedInTime : Bool) : Bool :=
  missingMandatory && !obtainableExOfficio && !curedInTime

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 4 (vigor 2023-02-11). Elements sent to the entities within 3 days. Source: DL 151-B/2013 [decreto] art. 14 n.º 5 (vigor 2023-02-11). CA constituted at the end of a further 3 days. -/
def caConstitutedAt (C : Cal) (allElements sent : Nat)
    (_ : sent ≤ cpaEnd C false allElements 3) : Nat :=
  cpaEnd C false sent 3

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 7 (vigor 2023-02-11). Conformity in 30 days from the CA's constitution. Source: DL 151-B/2013 [decreto] art. 14 n.º 8 (vigor 2023-02-11). 20 days for projects under the industrial activity regime. -/
def conformityDeadline (C : Cal) (constituted : Nat) (industrial : Bool) : Nat :=
  cpaEnd C false constituted (if industrial then 20 else 30)

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 10 (vigor 2023-02-11). Period for the reformulated RNT / elements: never under 10 days; otherwise the procedure does not proceed. -/
def elementsPeriodValid (period : Nat) : Bool := 10 ≤ period

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 10 (vigor 2023-02-11). The procedure proceeds only if the elements arrive within the period fixed. Source: DL 151-B/2013 [decreto] art. 14 n.º 11 (vigor 2023-02-11). Non-conformity ends the procedure. -/
def art14Proceeds (elementsRequested elementsOnTime conforming : Bool) : Bool :=
  (!elementsRequested || elementsOnTime) && conforming

/-- Source: DL 151-B/2013 [decreto] art. 14 n.º 12 (vigor 2023-02-11). External entities give their opinion within 20 days. -/
def art14ExternalDeadline (C : Cal) (requested : Nat) : Nat := cpaEnd C false requested 20

/-! ## Arts. 15, 16 — consultation, final opinion, DIA after interruption -/

/-- Source: DL 151-B/2013 [decreto] art. 15 n.º 1 (vigor 2018-01-01). Publicity within 5 days of the conformity decision; 30-day consultation. Source: DL 151-B/2013 [decreto] art. 15 n.º 2 (vigor 2018-01-01). Report to the CA within 7 days of its end. -/
def consultationReportDeadline (C : Cal) (conformityDecision : Nat) : Nat :=
  cpaEnd C false (cpaEnd C false (cpaEnd C false conformityDecision 5) 30) 7

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 1 (vigor 2018-01-01). CA final opinion due 15 days before the end of the art. 19 n.º 2 period. -/
def caFinalOpinionDeadline (diaTermEnd : Nat) : Nat := diaTermEnd - 15

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 3 (vigor 2018-01-01). Interruption for reformulation fixed at most six months. -/
def interruptionValid (start fixedEnd : Date) : Bool :=
  decide (fixedEnd ≤ addMonths start 6)

/-- Source: DL 151-B/2013 [decreto] art. 16 n.º 6 (vigor 2018-01-01). DIA within 50 days of the end of the interruption or of delivery of the elements, if earlier. Source: DL 151-B/2013 [decreto] art. 16 n.º 4 (vigor 2018-01-01). Delivery ends the suspension. -/
def diaAfterInterruptionDeadline (C : Cal) (interruptionEnd : Nat) (delivered : Option Nat) : Nat :=
  let restart := match delivered with
    | some d => min d interruptionEnd
    | none => interruptionEnd
  cpaEnd C false restart 50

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
def diaDeadline (C : Cal) (submitted : Nat) (industrialOrPin accredited reciprocal : Bool)
    (suspension : Nat) : Option Nat :=
  if reciprocal then none
  else some (cpaEnd C false submitted (diaTermDays industrialOrPin accredited + suspension))

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 2 (vigor 2023-02-11). No DIA issued (`issued`: its
day) by the end of the term: tacit approval («sob pena de deferimento tácito»). -/
def diaTacit (deadline issued : Option Nat) (today : Nat) : Bool :=
  match deadline with
  | some termEnd => tacitAfter termEnd issued today
  | none => false

/-- Term ending on day 150. A DIA of day 170 does not undo the approval; one of day 150 prevents it.
-/
example : [some 170, some 150, none].map (fun issued => diaTacit (some 150) issued 180) =
    [true, false, true] := by decide

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 1 (vigor 2023-02-11). The AIA authority issues the DIA, the environment minister when the AIA authority is the proponent. -/
def diaIssuer (aiaIsProponent : Bool) : Decider := if aiaIsProponent then .environmentMinister else .aiaAuthority

/-- Source: DL 151-B/2013 [decreto] art. 19 n.º 8 (vigor 2023-02-11). In that case the proposal reaches the minister 10 days before the end of the term. -/
def diaProposalDeadline (termEnd : Nat) : Nat := termEnd - 10

/-- The two readings of an industrial project with accredited conformity check differ by 20 days. -/
theorem art19_b_c_overlap : diaTermDays true true = 70 ∧ diaTermDays true false - diaTermDays true true = 20 := by
  decide

/-- On the 90-day route, the maximal steps of arts. 14-15 (3 + 3 + 20 days, then 5 + 30 + 7) plus
the 7 days of an elements request that 19 n.º 5 does not suspend leave exactly the 15 days before
the end of the DIA term at which 16 n.º 1 places the CA final opinion. -/
theorem industrial_route_no_slack (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Adequate C.biz)
    (submitted : Nat) :
    let constituted := cpaEnd C false (cpaEnd C false submitted 3) 3
    let report := consultationReportDeadline C (conformityDeadline C constituted true)
    some (cpaEnd C false (cpaEnd C false report 7) 15) =
      diaDeadline C submitted true false false 0 := by
  have h1 := cpaEnd_chain C hC hA submitted 2 2
  have h2 := cpaEnd_chain C hC hA submitted 5 19
  have h3 := cpaEnd_chain C hC hA submitted 25 4
  have h4 := cpaEnd_chain C hC hA submitted 30 29
  have h5 := cpaEnd_chain C hC hA submitted 60 6
  have h6 := cpaEnd_chain C hC hA submitted 67 6
  have h7 := cpaEnd_chain C hC hA submitted 74 14
  simp only [Nat.reduceAdd] at h1 h2 h3 h4 h5 h6 h7
  simp [consultationReportDeadline, conformityDeadline, diaDeadline, diaTermDays,
    h1, h2, h3, h4, h5, h6, h7]

/-! ## Arts. 20, 21 — conformity of the execution project (RECAPE) -/

inductive Phase | studyOrPreliminary | execution
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 1 (vigor 2023-02-11). Conformity check required when AIA took place on a preliminary study or draft project. -/
def recapeRequired (p : Phase) : Bool := p == .studyOrPreliminary

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 4 (vigor 2023-02-11). Missing n.º 2 elements: preliminary rejection. -/
def recapeRejected (projectPresent recapePresent : Bool) : Bool := !(projectPresent && recapePresent)

/-- Where the RECAPE is submitted. -/
inductive RecapeChannel | licensingPlatform | siliamb | aiaAuthorityDirect
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 20 n.os 2 and 3 (vigor 2023-02-11). Directly to the AIA
authority when no licensing procedure is defined for such projects (n.º 3). Otherwise through the
licensing platform (n.º 2 a)), or SILiAmb when there is none or the project is not subject to
licensing (n.º 2 b)). -/
def recapeChannel (procedureDefined subjectToLicensing licensingHasPlatform : Bool) :
    RecapeChannel :=
  if !procedureDefined then .aiaAuthorityDirect
  else if subjectToLicensing && licensingHasPlatform then .licensingPlatform
  else .siliamb

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 6 (vigor 2023-02-11). 15-day consultation. Source: DL 151-B/2013 [decreto] art. 20 n.º 7 (vigor 2023-02-11). Report within 7 days of its end. -/
def recapeReportDeadline (C : Cal) (consultationStart : Nat) : Nat :=
  cpaEnd C false (cpaEnd C false consultationStart 15) 7

/-- Source: DL 151-B/2013 [decreto] art. 20 n.º 8 (vigor 2023-02-11). The CA's final opinion reaches the AIA authority 10 days before the end of the art. 21 n.º 7 period. -/
def recapeCaOpinionDeadline (decisionTermEnd : Nat) : Nat := decisionTermEnd - 10

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 7 (vigor 2023-02-11). Conformity decision within 50 days of receipt of the documentation, else tacit approval. -/
def conformityDecisionDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false receipt 50

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 7 (vigor 2023-02-11). Tacit approval after the 50
days without a decision (`decided`: its day). -/
def conformityTacit (C : Cal) (receipt : Nat) (decided : Option Nat) (today : Nat) : Bool :=
  tacitAfter (conformityDecisionDeadline C receipt) decided today

/-- Source: DL 151-B/2013 [decreto] art. 21 n.os 1 and 2 (vigor 2023-02-11). The AIA authority
decides, or the environment minister when the AIA authority is the proponent. -/
def conformityIssuer (aiaIsProponent : Bool) : Decider :=
  if aiaIsProponent then .environmentMinister else .aiaAuthority

/-- Source: DL 151-B/2013 [decreto] art. 21 n.º 8 (vigor 2023-02-11). In that case the proposal
reaches the minister 5 days before the end of the term (indices of counted days). -/
def conformityProposalDeadline (termEnd : Nat) : Nat := termEnd - 5

/-! ## Art. 23 — lapse -/

inductive Decision | scopingDecision | diaExecution | diaPreliminary | conformityDecision
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 23 n.ºs 1-4 (vigor 2014-03-29). Years after which each decision lapses: 2 for the scoping decision (from notification), 4 for the others (from issue). -/
def lapseYears : Decision → Nat
  | .scopingDecision => 2
  | _ => 4

/-- Source: DL 151-B/2013 [decreto] art. 23 n.os 1 to 5 (vigor 2014-03-29). Last day of the
validity: 2 or 4 years, plus the months of an extension (n.º 5 and art. 24). The law does not say
how long an extension is: `extensionMonths` is what the decision gives, 0 without one. -/
def validUntil (d : Decision) (start : Date) (extensionMonths : Nat) : Date :=
  addMonths start (12 * lapseYears d + extensionMonths)

/-- Source: DL 151-B/2013 [decreto] art. 23 n.os 1 to 4 (vigor 2014-03-29). A decision lapses when
the validity ends («decorridos quatro anos») without the required step: AIA started, execution
started, or conformity check requested (`step`: its day). A later step does not undo it: a new AIA
procedure is needed (n.º 6). -/
def lapsed (d : Decision) (start : Date) (extensionMonths : Nat) (step : Option Date)
    (now : Date) : Bool :=
  let last := validUntil d start extensionMonths
  decide (last < now) && step.all (fun day => decide (last < day))

/-- DIA of 10 March 2022: the last day is 10 March 2026. A start of the works on 12 March is too
late; an extension of one year keeps the decision valid. -/
example :
    let start : Date := ⟨2022, 3, 10⟩
    lapsed .diaExecution start 0 none ⟨2026, 3, 10⟩ = false ∧
      lapsed .diaExecution start 0 none ⟨2026, 3, 11⟩ = true ∧
      lapsed .diaExecution start 0 (some ⟨2026, 3, 12⟩) ⟨2026, 4, 1⟩ = true ∧
      lapsed .diaExecution start 0 (some ⟨2026, 3, 10⟩) ⟨2026, 4, 1⟩ = false ∧
      lapsed .diaExecution start 12 none ⟨2026, 4, 1⟩ = false := by
  decide

/-! ## Art. 24 — extension -/

/-- Source: DL 151-B/2013 [decreto] art. 24 n.º 3 (vigor 2023-02-11). Extension of the DIA decided in at most 60 days; n.º 4: of the conformity decision in 50 days. -/
def extensionDecisionDays (ofDia : Bool) : Nat := if ofDia then 60 else 50

/-- Source: DL 151-B/2013 [decreto] art. 24 n.os 1, 6, 7 and 8 (vigor 2023-02-11). Whether the
extension is granted: filed before lapse (n.º 1); elements delivered, or more time asked for, when
the period for them has ended (n.º 6); only once and if the conditions remain valid (n.º 7);
tacitly, without a decision (its day, granted or not) in time (n.º 8). -/
def extensionGranted (C : Cal)
    (filedBeforeLapse elementsPeriodEnded elementsDelivered extensionAsked : Bool)
    (priorExtensions : Nat) (conditionsValid : Bool) (decision : Option (Nat × Bool))
    (requested : Nat) (ofDia : Bool) (today : Nat) : Bool :=
  let due := cpaEnd C false requested (extensionDecisionDays ofDia)
  filedBeforeLapse && (!elementsPeriodEnded || elementsDelivered || extensionAsked) &&
    (tacitAfter due (decision.map Prod.fst) today ||
      decision.any (fun given =>
        decide (given.1 ≤ due) && given.2 && priorExtensions == 0 && conditionsValid))

/-- Note: a second request left undecided is tacitly granted under n.º 8, once the period ends,
although n.º 7 allows one extension. -/
theorem art24_second_request_tacit (C : Cal) (requested today : Nat) (ofDia : Bool)
    (h : cpaEnd C false requested (extensionDecisionDays ofDia) < today) :
    extensionGranted C true false false false 1 false none requested ofDia today = true := by
  simp [extensionGranted, tacitAfter, h]

/-- Request of 2 March 2026. On the same day nothing is granted yet. With the elements missing, more
time asked for and a favourable decision on 1 April, the extension is granted. -/
example :
    let day (month number : Nat) : Nat := Date.toDays ⟨2026, month, number⟩
    extensionGranted calendario true false false false 0 true none (day 3 2) true (day 3 2) =
        false ∧
      extensionGranted calendario true true false true 0 true (some (day 4 1, true)) (day 3 2) true
        (day 4 2) = true := by
  decide +kernel

/-! ## Art. 25 — alteration of the DIA -/

/-- Source: DL 151-B/2013 [decreto] art. 25 n.º 3 (vigor 2018-01-01). Alteration of the DIA decided in 45 days; n.º 4: of the conformity decision in 40 days; n.º 5: suspended while requested elements are unanswered. -/
def alterationDeadline (C : Cal) (requested : Nat) (ofDia : Bool) (suspension : Nat) : Nat :=
  cpaEnd C false requested ((if ofDia then 45 else 40) + suspension)

/-- Source: DL 151-B/2013 [decreto] art. 25 n.os 6 and 7 (vigor 2018-01-01). Elements not delivered
in time and no extension asked: request void. No decision in time (`decided`: its day): tacitly
granted. -/
def alterationTacit (C : Cal) (requested : Nat) (ofDia : Bool) (suspension : Nat)
    (elementsFailed : Bool) (decided : Option Nat) (today : Nat) : Bool :=
  !elementsFailed && tacitAfter (alterationDeadline C requested ofDia suspension) decided today

/-- Source: DL 151-B/2013 [decreto] art. 25 n.º 2 (vigor 2018-01-01). Alteration on the AIA authority's initiative only after hearing the proponent on feasibility, or on the proponent's request; n.º 1: reasoned grounds required. -/
def alterationMayStart (aiaInitiative proponentHeard proponentRequest grounded : Bool) : Bool :=
  grounded && ((aiaInitiative && proponentHeard) || proponentRequest)

end Law.Acts.DL_151_B_2013.P013
