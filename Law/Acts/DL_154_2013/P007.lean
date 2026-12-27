import Law.Common
import Law.Prazos.Counting

/-!
# DL 154/2013 (sistema de acompanhamento de projetos de investimento; CPAI; projetos PIN), batch 007

## Articles formalized
3 (CPAI competences: the "more than 12 months" flag of n.º 3 h) and i)), 4 (composition, voting of invitees,
representation, meetings every 15 days, regulation in 30 days), 5 (eligibility for follow-up: cumulative
requirements, at least 3 of 7 domains, the 12-month alternative, exclusions), 6 (PIN: 25 M€ and 50 jobs, the
exceptional route with 2 of 5 requirements, 10 % R&D, 50 % exports), 8 (decision on follow-up: one request for
elements within 8 working days, suspension, archiving, 15 days), 9 (effects: 10 days to inform, 15 days to report
a change, 90-day lapse, cessation on violation), 10 (meeting within 10 days), 13 f) (Gestor de Processo signals
projects waiting > 12 months not imputable to the promoter), 16 (PIN decision in 30 days; routing of the matters of
n.º 3 under n.ºs 5 and 6), 22 (endoprocedural periods reducible at most to half; pareceres in 30 days), 23 (single
public consultation period, 22-day minimum), 24 (AIA: same-day communication and forwarding; 20 → 15 days), 25
(Rede Natura: 60 days; 10 days after the Commission's opinion), 27 (suspension for elements capped at 10 days;
planning suspension regimes not applicable), 28 (joint urbanistic requests: 30 / 20 days; cases where RJUE art. 22
does not apply), 29 (works: 20 days, 30 and 22 days, 15 days, single deliberation in 30 days), 30 (ponto focal
within 30 days), 33 (transitional rule: old PIN / PIN+ lapse after 90 days without diligence).

## Modelling choices and readings
* Day counts are abstract day indices in the unit the statute uses. Only art. 8 n.º 2 says "dias úteis"; the other
  periods are written "dias" and no counting rule is applied here. The date of entry into force of the decree-law is
  not in the DB text (no article on it), so it is a parameter `eif`.
* «Há mais de 12 meses» (arts. 3 n.º 3 h) and i), 5 n.º 3, 13 f)) is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the 12 months end.
* Facts left to judgment (viability, sustainability, impact in a domain, idoneidade, "manifesto interesse
  ambiental", "circunstâncias excecionais", violation of law) are `Bool` inputs. The annex parameters of art. 5 n.º 2
  and 6 n.º 2 are not applied: their outcome is the `Bool` input.
* 5 n.º 5 (no request when the project depends on a public tender or on litigation with the State) is read as
  applying to PIN requests too, since PIN projects "são acompanhados pela CPAI" (6 n.º 1) and the art. 15 request is
  "para efeitos de acompanhamento" (`pinAdmissible`).
* 6 n.º 3 ("Podem ... excecionalmente") is a power: `pinExceptionalEligible` says when recognition is open, not
  that it is due.
* 8 n.º 2 "suspendendo-se durante esse período a contagem": read as the time from the request until the elements are
  delivered, never more than the period fixed to the promoter (`art8Suspension`).
* 16 n.º 1 "seguindo os trâmites previsto no artigo 8.º": the suspension of 8 n.º 2 is read as also suspending the
  30-day PIN period (`art16Deadline`). The 30 days of 16 replace the 15 days of 8 n.º 5 for PIN requests.
* 22 n.º 1 "reduzidos, no máximo até metade": a reduced period `r` of a legal period `p` is allowed when
  `p ≤ 2 r` and `r ≤ p`.
* 23 n.º 4/5: the single period is the longest publicity period plus the longest consultation period, never below
  22 days. The reservation of DL 380/99 art. 77 n.º 4 in 23 n.º 5 is not modelled (not read).
* 29 n.º 4 "a contar da data do facto que ocorra primeiro": read literally as the earliest of a), b), c). Then the
  30 days run from the presentation of the request whenever it precedes the opinions, which makes b) and c)
  idle in that case (`art29Start_presentation_first`). RJUE art. 23 n.º 3 c), read from the DB, uses "em primeiro
  lugar" only between the last opinion and the end of the term for issuing it; the DL 154 text extends it to a).
  Not claimed as a finding: the outcome depends on the order of events and a) also covers "elementos adicionais".

## Findings
* `urbanizacao_prazo_conflito`: depends on the reading. For requests for loteamento, urbanization
  works or land remodelling, art. 28 n.º 2 says «o prazo de decisão é de 30 dias»; art. 29 n.º 3
  says «O prazo estabelecido na alínea c) do n.º 1 do artigo 23.º do Decreto-Lei n.º 555/99, de 16
  de dezembro, é de 15 dias».
  - the reference is to the alínea c) now in force, as ordered by DL 108/2026: «30 dias, no caso de
    obras de urbanização e trabalhos de remodelação de terrenos». The same request of a PIN project
    gets 30 days from art. 28 and 15 from art. 29;
  - the reference is to the alínea c) that art. 29 had in view, the one of building works: «No prazo
    de 45 dias, no caso de obras previstas nas alíneas c) e d) do n.º 2 do artigo 4.º» (DL 177/2001
    [anexo] art. 23 n.º 1 c)). In DL 136/2014 [anexo] the same alínea is wider, «nas alíneas c) a f)
    do n.º 2 do artigo 4.º», and still has no urbanization works, which are in b). Art. 29 n.º 1 is
    about alíneas c) and d) of art. 4 n.º 2. Art. 28 then governs urbanization works and art. 29
    building works. No defect.

## Notes (not findings)
* 13 f) cites "alíneas h) e i) do n.º 2 do artigo 3.º"; the lists are in art. 3 n.º 3 h) and i). 16 n.º 5 cites
  "alíneas c) a j) do número anterior", but n.º 4 has no alíneas; the list is n.º 3. Harmless slips.
* 3 n.º 3 h)/i) list every project waiting more than 12 months; 13 f) has the Gestor signal only those whose delay is
  not imputable to the promoter "para os efeitos" of h) and i) (`art13_signal_strict_subset`). The lists may thus be
  wider than what the Gestor signals; no rule turns on the difference.
* 24 n.º 5: DL 151-B/2013 art. 4 n.º 7, read in its DB version (vigor 2023-10-11), gives 20 days; DL 154 reduces it
  to 15 (`art24_reduces_by_five`).
* 29 n.º 2 cuts RJUE art. 20 n.ºs 4 and 5 (in their DB version, vigor 2026-10-01: six months and at most three
  months) to 30 and 22 days.

## Left out
The tasks of art. 3 n.º 3 a)-g), j) and n.º 4, art. 4 n.ºs 3, 5 and 7, the agenda of art. 10 n.º 2, the duties of
art. 13 a)-e), the content of the decision in 16 n.ºs 2-3 (beyond the routing of its matters), art. 23 n.ºs 3, 6-7,
art. 27 n.º 1 and art. 33 n.º 1 (general application "com as necessárias adaptações").
-/

namespace Law.Acts.DL_154_2013.P007

open Law

/-! ## Common: a deadline counted from a trigger, and lapse for inaction -/

/-- Done in time: event day `t` is within `n` days of trigger `s`. -/
def within (s n t : Nat) : Bool := t ≤ s + n

/-- Lapse for inaction: at day `today`, more than `n` days after `s`, with no act done within the `n` days. -/
def lapsedFor (s n : Nat) (act : Option Nat) (today : Nat) : Bool :=
  today > s + n && (match act with
    | some d => d > s + n
    | none => true)

/-! ## Art. 3 and 13 f) — projects waiting more than 12 months -/

/-- Source: DL 154/2013 [decreto] art. 3 n.º 3 h) (vigor 1900-01-01). Projects identified in the quarterly report and kept in the autonomous list of i): waiting for a decision of the Administration for more than 12 months. -/
def art3Flagged (waitingSince today : Date) : Bool :=
  decide (Law.Prazos.addMonths waitingSince 12 < today)

/-- Waiting since 10 January 2025: flagged from 11 January 2026 on. -/
example : [10, 11].map (fun d => art3Flagged ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩) = [false, true] := by
  decide

/-- Source: DL 154/2013 [decreto] art. 13 f) (vigor 1900-01-01). The Gestor de Processo signals projects waiting more than 12 months, when the delay is not imputable to the promoter. -/
def art13Signalled (waitingSince today : Date) (imputableToPromoter : Bool) : Bool :=
  art3Flagged waitingSince today && !imputableToPromoter

theorem art13_signal_strict_subset :
    (∀ s t i, art13Signalled s t i = true → art3Flagged s t = true) ∧
    (∃ s t i, art3Flagged s t = true ∧ art13Signalled s t i = false) := by
  refine ⟨?_, ⟨2025, 1, 10⟩, ⟨2026, 1, 11⟩, true, by decide, by decide⟩
  intro s t i h
  simp [art13Signalled] at h
  exact h.1

/-! ## Art. 4 — composition and functioning of the CPAI -/

/-- Source: DL 154/2013 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The nine permanent members (AICEP coordinates). -/
inductive Member
  | aicep | iapmei | dgae | ccdr | iefp | turismo | apa | icnf | at
  deriving DecidableEq, Repr

/-- Source: DL 154/2013 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). AICEP coordinates the CPAI. -/
def coordinator : Member := .aicep

/-- A participant in a CPAI meeting. -/
inductive Participant
  | permanent (m : Member)
  | invited (projects : List Nat)   -- municipality or entity invited for the listed projects (n.º 2)
  | governmentRep                   -- member of the Government of the art. 2 structure (n.º 3)
  | expert                          -- technician or expert accompanying a representative (n.º 5)

/-- Source: DL 154/2013 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Who votes on project `p`: permanent members, and invitees only "quanto aos projetos específicos em causa". Government representatives and experts get no vote from the text. -/
def votesOn (x : Participant) (p : Nat) : Bool :=
  match x with
  | .permanent _ => true
  | .invited ps => ps.contains p
  | .governmentRep => false
  | .expert => false

/-- Rank of the person representing an entity. -/
inductive Rank
  | top                 -- "responsáveis máximos"
  | senior2             -- "cargos de direção superior de 2.º grau" or equivalent
  | other
  deriving DecidableEq, Repr

/-- Source: DL 154/2013 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Representation by the head of the entity, delegable only to 2nd-degree senior management (or equivalent); never remunerated. -/
def mayRepresent (r : Rank) : Bool := r == .top || r == .senior2

/-- Source: DL 154/2013 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Remuneration for representation: none in any case. -/
def representationPay : Cents := 0

/-- Source: DL 154/2013 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Ordinary meetings every 15 days (the `k`-th after the first); extraordinary ones on the Coordinator's call when justified. -/
def ordinaryMeeting (first k : Nat) : Nat := first + 15 * k

/-- Source: DL 154/2013 [decreto] art. 4 n.º 8 (vigor 1900-01-01). Internal regulation approved within 30 days of entry into force. -/
def regulationInTime (eif approval : Nat) : Bool := within eif 30 approval

/-! ## Art. 5 and 6 — eligibility -/

/-- A project as submitted by the promoter. Judgment calls are `Bool` inputs. -/
structure Project where
  createsOrKeepsJobs : Bool        -- 5 n.º 1 a)
  viable : Bool                    -- 5 n.º 1 b)
  sustainable : Bool               -- 5 n.º 1 c)
  d1 : Bool  -- i) productive base, national incorporation
  d2 : Bool  -- ii) innovative tradable goods and services
  d3 : Bool  -- iii) innovative technological processes
  d4 : Bool  -- iv) smart specialisation / low-density territories
  d5 : Bool  -- v) external economic balance
  d6 : Bool  -- vi) energy efficiency / renewables
  d7 : Bool  -- vii) spill-over effects, SMEs
  awaitingSince : Option Date      -- 5 n.º 3; `none`: no decision is awaited
  today : Date
  delayImputableToPromoter : Bool  -- 5 n.º 3
  dependsOnTenderOrStateLitigation : Bool  -- 5 n.º 5
  investment : Cents               -- 6 n.º 1 a)
  directJobs : Nat                 -- 6 n.º 1 b)
  reputablePromoter : Bool         -- 6 n.º 1 c)
  rdShare : Rate                   -- 6 n.º 3 a): internal R&D / turnover, milli-percent
  patentInnovation : Bool          -- 6 n.º 3 b)
  environmentalInterest : Bool     -- 6 n.º 3 c)
  exportShare : Rate               -- 6 n.º 3 d): turnover to international market, milli-percent
  tradableProduction : Bool        -- 6 n.º 3 e)

/-- Source: DL 154/2013 [decreto] art. 5 n.º 1 d) (vigor 1900-01-01). Number of domains, among the seven listed, with positive impact. -/
def domainCount (p : Project) : Nat :=
  [p.d1, p.d2, p.d3, p.d4, p.d5, p.d6, p.d7].countP id

/-- Source: DL 154/2013 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Cumulative requirements a)-d): jobs, viability, sustainability, positive impact in at least three domains. -/
def art5Cumulative (p : Project) : Bool :=
  p.createsOrKeepsJobs && p.viable && p.sustainable && decide (domainCount p ≥ 3)

/-- Source: DL 154/2013 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Alternative route: waiting for a decision of the Administration for more than 12 months, not imputable to the promoter. -/
def art5Awaiting (p : Project) : Bool :=
  p.awaitingSince.any (fun d => decide (Law.Prazos.addMonths d 12 < p.today)) &&
    !p.delayImputableToPromoter

/-- Source: DL 154/2013 [decreto] art. 5 n.º 5 (vigor 1900-01-01). A follow-up request is admissible unless the project depends on a public tender or on litigation with the State; then n.º 1 or n.º 3 must hold. -/
def followUpAdmissible (p : Project) : Bool :=
  !p.dependsOnTenderOrStateLitigation && (art5Cumulative p || art5Awaiting p)

/-- Source: DL 154/2013 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Investment threshold: 25 million euros (cents). -/
def pinInvestmentMin : Cents := 2500000000

/-- Source: DL 154/2013 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Direct jobs threshold: 50. -/
def pinJobsMin : Nat := 50

/-- Source: DL 154/2013 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Regular PIN: art. 5 n.º 1, investment ≥ 25 M€, ≥ 50 direct jobs, reputable promoter. -/
def pinRegular (p : Project) : Bool :=
  art5Cumulative p && decide (p.investment ≥ pinInvestmentMin) && decide (p.directJobs ≥ pinJobsMin) &&
    p.reputablePromoter

/-- Source: DL 154/2013 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Number of the five extra requirements met: R&D ≥ 10 % of turnover, patent-based innovation, environmental interest, exports ≥ 50 % of turnover, tradable production. -/
def pinExtraCount (p : Project) : Nat :=
  [decide (p.rdShare ≥ 10000), p.patentInnovation, p.environmentalInterest, decide (p.exportShare ≥ 50000),
    p.tradableProduction].countP id

/-- Source: DL 154/2013 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Exceptional PIN (a power of the CPAI): below 25 M€ and/or below 50 jobs, the other conditions of n.º 1 met, and two of the five extra requirements. -/
def pinExceptionalEligible (p : Project) : Bool :=
  art5Cumulative p && p.reputablePromoter &&
    (decide (p.investment < pinInvestmentMin) || decide (p.directJobs < pinJobsMin)) &&
    decide (pinExtraCount p ≥ 2)

/-- Source: DL 154/2013 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A PIN request can succeed: regular or exceptional route, and not barred by art. 5 n.º 5 (reading in the header). -/
def pinAdmissible (p : Project) : Bool :=
  !p.dependsOnTenderOrStateLitigation && (pinRegular p || pinExceptionalEligible p)

/-- The two PIN routes never overlap. -/
theorem pin_routes_disjoint (p : Project) : ¬ (pinRegular p = true ∧ pinExceptionalEligible p = true) := by
  simp only [pinRegular, pinExceptionalEligible, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  intro ⟨⟨⟨⟨_, h1⟩, h2⟩, _⟩, ⟨⟨_, h3⟩, _⟩⟩
  unfold Cents at *
  rcases h3 with h3 | h3 <;> omega

/-- Every PIN meets art. 5 n.º 1: a project admitted only through the 12-month route of 5 n.º 3 is never PIN. -/
theorem pin_requires_art5_1 (p : Project) (h : pinAdmissible p = true) : art5Cumulative p = true := by
  simp only [pinAdmissible, pinRegular, pinExceptionalEligible, Bool.and_eq_true, Bool.or_eq_true] at h
  rcases h with ⟨_, ⟨⟨⟨h, _⟩, _⟩, _⟩ | ⟨⟨⟨h, _⟩, _⟩, _⟩⟩ <;> exact h

/-- The exceptional route has no floor: a project with no investment and no direct jobs can be recognised as PIN.
(Note: 5 n.º 1 a) still requires it to "contribuam para a criação ou a manutenção" of jobs, a `Bool` judgment.) -/
theorem pin_exceptional_no_floor :
    ∃ p : Project, p.investment = 0 ∧ p.directJobs = 0 ∧ pinAdmissible p = true :=
  ⟨{ createsOrKeepsJobs := true, viable := true, sustainable := true,
     d1 := true, d2 := true, d3 := true, d4 := false, d5 := false, d6 := false, d7 := false,
     awaitingSince := none, today := ⟨2026, 1, 1⟩, delayImputableToPromoter := false,
     dependsOnTenderOrStateLitigation := false, investment := 0, directJobs := 0,
     reputablePromoter := true, rdShare := 0, patentInnovation := true, environmentalInterest := true,
     exportShare := 0, tradableProduction := false }, rfl, rfl, by decide⟩

/-! ## Art. 8 and 16 — decision on follow-up and on PIN recognition -/

/-- Source: DL 154/2013 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The coordinator may ask for additional elements once, within 8 working days of receipt. -/
def art8RequestAllowed (workingDaysAfterReceipt : Nat) (earlierRequests : Nat) : Bool :=
  workingDaysAfterReceipt ≤ 8 && earlierRequests == 0

/-- Source: DL 154/2013 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The file is archived if the elements are not delivered within the period fixed to the promoter (`delivery`: days after the request). -/
def art8Archived (fixedPeriod : Nat) (delivery : Option Nat) : Bool :=
  match delivery with
  | none => true
  | some d => d > fixedPeriod

/-- Source: DL 154/2013 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Days by which the decision period is suspended: from the request to delivery, at most the period fixed to the promoter. -/
def art8Suspension (fixedPeriod : Nat) (delivery : Option Nat) : Nat :=
  match delivery with
  | none => fixedPeriod
  | some d => min d fixedPeriod

/-- Source: DL 154/2013 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Decision on follow-up within 15 days of receipt (day offset from receipt), plus any suspension. -/
def art8Deadline (suspension : Nat) : Nat := 15 + suspension

/-- Source: DL 154/2013 [decreto] art. 16 n.º 1 (vigor 1900-01-01). PIN recognition within 30 days of receipt, following art. 8 (including its suspension, reading in the header). -/
def art16Deadline (suspension : Nat) : Nat := 30 + suspension

theorem art8_deadline_bounded (fixedPeriod : Nat) (delivery : Option Nat) :
    art8Deadline (art8Suspension fixedPeriod delivery) ≤ 15 + fixedPeriod := by
  cases delivery <;> simp [art8Deadline, art8Suspension] <;> omega

/-- The PIN period is always 15 days longer than the plain follow-up period. -/
theorem art16_vs_art8 (s : Nat) : art16Deadline s = art8Deadline s + 15 := by
  simp [art16Deadline, art8Deadline]; omega

/-- Matters of art. 16 n.º 3 a)-j). -/
inductive PinMatter
  | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- Who decides a matter submitted to the art. 2 structure under 16 n.º 4. -/
inductive Decider
  | councilOfMinisters
  | competentMinisters
  deriving DecidableEq, Repr

/-- Source: DL 154/2013 [decreto] art. 16 n.º 5 (vigor 1900-01-01). With n.º 6: matters a) and b) go to the Council of Ministers; c) to j) are decided by the competent members of the Government. -/
def pinMatterDecider (m : PinMatter) : Decider :=
  match m with
  | .a | .b => .councilOfMinisters
  | _ => .competentMinisters

/-! ## Art. 9 and 10 — effects of follow-up -/

/-- Source: DL 154/2013 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Entities must provide information to the CPAI and Gestor within 10 days of the request. -/
def art9InfoInTime (request answer : Nat) : Bool := within request 10 answer

/-- Source: DL 154/2013 [decreto] art. 9 n.º 3 (vigor 1900-01-01). A change altering the grounds of the decision must be reported within 15 days of the fact, and triggers a new appraisal. -/
def art9ChangeReportInTime (fact report : Nat) : Bool := within fact 15 report

/-- Status of a follow-up. -/
inductive FollowUpStatus
  | active | lapsed | ceased
  deriving DecidableEq, Repr

/-- Source: DL 154/2013 [decreto] art. 9 n.º 4 (vigor 1900-01-01). With n.º 5: violation of law by the promoter ends the follow-up at once; otherwise the favourable decision lapses if the promoter does not start the scheduled steps within 90 days of its communication. -/
def art9Status (violation : Bool) (communication : Nat) (start : Option Nat) (today : Nat) : FollowUpStatus :=
  if violation then .ceased
  else if lapsedFor communication 90 start today then .lapsed
  else .active

theorem art9_violation_dominates (c t : Nat) (s : Option Nat) : art9Status true c s t = .ceased := rfl

/-- Source: DL 154/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). After a favourable decision, the Gestor convenes the meeting with the promoter to take place within 10 days. -/
def art10MeetingInTime (decision meeting : Nat) : Bool := within decision 10 meeting

/-! ## Art. 22 and 23 — periods in PIN procedures -/

/-- Source: DL 154/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The CPAI may cut an endoprocedural period `legal` to `reduced`, at most to half; not for periods regulated in chapter IV. -/
def art22ReductionAllowed (regulatedInChapterIV : Bool) (legal reduced : Nat) : Bool :=
  !regulatedInChapterIV && reduced ≤ legal && legal ≤ 2 * reduced

/-- Source: DL 154/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Maximum period for pareceres: 30 days, unless specific legislation gives a shorter one. -/
def art22ParecerPeriod (specific : Option Nat) : Nat :=
  match specific with
  | some s => min s 30
  | none => 30

theorem art22_parecer_le_30 (s : Option Nat) : art22ParecerPeriod s ≤ 30 := by
  cases s <;> simp [art22ParecerPeriod] <;> omega

/-- An allowed reduction never goes below half of the legal period. -/
theorem art22_reduction_floor (c : Bool) (legal r : Nat) (h : art22ReductionAllowed c legal r = true) :
    legal ≤ 2 * r := by
  simp [art22ReductionAllowed] at h; omega

/-- Source: DL 154/2013 [decreto] art. 23 n.º 4 (vigor 1900-01-01). With n.º 5: the single period is the longest publicity period plus the longest consultation period, never less than 22 days. Not for PDM procedures (n.º 2). -/
def art23SinglePeriod (publicity consultation : List Nat) : Nat :=
  max 22 (publicity.foldr max 0 + consultation.foldr max 0)

theorem foldr_max_ge (l : List Nat) (x : Nat) (h : x ∈ l) : x ≤ l.foldr max 0 := by
  induction l with
  | nil => simp at h
  | cons y ys ih =>
    simp only [List.mem_cons] at h
    simp only [List.foldr_cons]
    rcases h with rfl | h
    · omega
    · have := ih h; omega

/-- The single period is at least as long as any publicity or consultation period it replaces. -/
theorem art23_covers_each (pub con : List Nat) :
    (∀ x ∈ pub, x ≤ art23SinglePeriod pub con) ∧ (∀ x ∈ con, x ≤ art23SinglePeriod pub con) := by
  constructor <;> intro x hx
  · have := foldr_max_ge pub x hx; simp [art23SinglePeriod]; omega
  · have := foldr_max_ge con x hx; simp [art23SinglePeriod]; omega

/-! ## Art. 24 and 25 — environment -/

/-- Source: DL 151-B/2013 [decreto] art. 4 n.º 7 (vigor 2023-10-11). Ministers decide the request for AIA exemption within 20 days of receiving the AIA authority's opinion. -/
def dl151B_exemptionDecisionDays : Nat := 20

/-- Source: DL 154/2013 [decreto] art. 24 n.º 5 (vigor 2018-01-01). For a PIN exemption request (n.º 4), the period of DL 151-B/2013 art. 4 n.º 7 is 15 days. -/
def art24ExemptionDecisionDays (pinRequest : Bool) : Nat :=
  if pinRequest then 15 else dl151B_exemptionDecisionDays

theorem art24_reduces_by_five : art24ExemptionDecisionDays true + 5 = art24ExemptionDecisionDays false := rfl

/-- Source: DL 154/2013 [decreto] art. 24 n.º 4 (vigor 2018-01-01). A PIN exemption request: exceptional, justified circumstances, filed together with the art. 15 request at the CPAI, forwarded the same day (`forwarded` = receipt day). -/
def art24ExemptionProper (exceptionalJustified filedWithArt15 : Bool) (receipt forwarded : Nat) : Bool :=
  exceptionalJustified && filedWithArt15 && forwarded == receipt

/-- Source: DL 154/2013 [decreto] art. 24 n.º 3 (vigor 2018-01-01). The DIA is communicated to the Gestor on the day it is issued. -/
def art24DiaCommunicatedInTime (issued communicated : Nat) : Bool := communicated == issued

/-- Source: DL 154/2013 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Projects likely to affect Natura 2000 sites significantly and not subject to AIA: decision on the analysis of environmental incidences within 60 days. -/
def art25DecisionPeriod (significantNaturaEffect subjectToAIA : Bool) : Option Nat :=
  if significantNaturaEffect && !subjectToAIA then some 60 else none

/-- Source: DL 154/2013 [decreto] art. 25 n.º 2 c) (vigor 1900-01-01). When the Commission gives an opinion, the despacho of DL 140/99 art. 10 n.º 10 is issued within 10 days of it. -/
def art25DespachoInTime (commissionOpinion despacho : Nat) : Bool := within commissionOpinion 10 despacho

/-! ## Art. 27 to 29 — urbanistic operations -/

/-- Source: DL 154/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Suspension of the urbanistic procedure for additional elements: at most 10 days. -/
def art27Suspension (requested : Nat) : Nat := min requested 10

/-- Source: DL 154/2013 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The suspension regimes of DL 380/99 art. 117 n.ºs 1-2 and DL 555/99 art. 12-A do not apply to PIN urbanistic requests. -/
def art27PlanningSuspensionApplies (pin : Bool) : Bool := !pin

/-- Kind of urbanistic operation. -/
inductive OpKind
  | loteamento | urbanizacao | remodelacao | edificacao
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 23 n.º 1 c) (vigor 1900-01-01). RJUE period for licensing "obras de urbanização e trabalhos de remodelação de terrenos": 30 days. -/
def rjueArt23_1c (k : OpKind) : Option Nat :=
  match k with
  | .urbanizacao | .remodelacao => some 30
  | _ => none

/-- Source: DL 154/2013 [decreto] art. 28 n.º 2 (vigor 1900-01-01). PIN licensing of loteamento, urbanization works or land remodelling (decided jointly, n.º 1): 30 days. -/
def art28LicensingDays (k : OpKind) : Option Nat :=
  match k with
  | .loteamento | .urbanizacao | .remodelacao => some 30
  | .edificacao => none

/-- Source: DL 154/2013 [decreto] art. 28 n.º 3 (vigor 1900-01-01). PIN prior communication for those operations: 20 days. -/
def art28PriorCommunicationDays (k : OpKind) : Option Nat :=
  match k with
  | .loteamento | .urbanizacao | .remodelacao => some 20
  | .edificacao => none

/-- Source: DL 154/2013 [decreto] art. 28 n.º 4 (vigor 1900-01-01). RJUE art. 22 does not apply if the PIN went through AIA, or a binding planning instrument connected with it was made or changed, or such a procedure is running and its public discussion phase ended before the loteamento request. -/
def art28Rjue22Applies (hadAIA igtDone igtRunning igtDiscussionOverAtRequest : Bool) : Bool :=
  !(hadAIA || igtDone || (igtRunning && igtDiscussionOverAtRequest))

/-- Source: DL 154/2013 [decreto] art. 29 n.º 3 (vigor 1900-01-01). The period of RJUE art. 23 n.º 1 c) becomes 15 days. -/
def art29_3Days (k : OpKind) : Option Nat := (rjueArt23_1c k).map (fun _ => 15)

/-- Finding that depends on the reading: if art. 29 n.º 3 refers to RJUE art. 23 n.º 1 c) as ordered
by DL 108/2026, a PIN licensing request for urbanization works or land remodelling gets 30 days from
art. 28 n.º 2 and 15 from art. 29 n.º 3. No defect if it refers to the earlier alínea c), on
building works. -/
theorem urbanizacao_prazo_conflito :
    ∀ k, art29_3Days k ≠ none → art28LicensingDays k ≠ art29_3Days k := by
  intro k; cases k <;> simp [art29_3Days, rjueArt23_1c, art28LicensingDays]

/-- Source: DL 555/1999 [corpo] art. 20 n.º 3 (vigor 2026-10-01). RJUE period for deliberating on the architecture project: 30 days. -/
def rjueArchitectureDays : Nat := 30

/-- Source: DL 154/2013 [decreto] art. 29 n.º 1 (vigor 1900-01-01). PIN: deliberation on the architecture project for works of RJUE art. 4 n.º 2 c) and d) in 20 days. -/
def art29ArchitectureDays : Nat := 20

/-- Source: DL 154/2013 [decreto] art. 29 n.º 2 (vigor 1900-01-01). PIN: specialities projects due within 30 days of the architecture approval; one extension of at most 22 days. -/
def art29SpecialitiesInTime (approvalNotice delivery : Nat) (extension : Nat) : Bool :=
  within approvalNotice (30 + min extension 22) delivery

/-- Source: DL 154/2013 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Specialities filed with the architecture: single deliberation in 30 days from the earliest of a) presentation (or additional elements), b) last external opinion, c) end of the term for opinions. -/
def art29Start (a : Nat) (b c : Option Nat) : Nat :=
  min a (min (b.getD a) (c.getD a))

/-- Source: DL 154/2013 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Deadline of the single deliberation. -/
def art29Deadline (a : Nat) (b c : Option Nat) : Nat := art29Start a b c + 30

/-- Read literally, when the request precedes the opinions the period runs from the request: b) and c) are idle. -/
theorem art29Start_presentation_first (a : Nat) (b c : Option Nat)
    (hb : ∀ x, b = some x → a ≤ x) (hc : ∀ x, c = some x → a ≤ x) : art29Start a b c = a := by
  cases b <;> cases c <;> simp_all [art29Start] <;> omega

theorem art29_architecture_shorter : art29ArchitectureDays < rjueArchitectureDays := by decide

/-! ## Art. 30 and 33 — focal points and transition -/

/-- Source: DL 154/2013 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Every service must communicate its ponto focal to the CPAI technical secretariat within 30 days of entry into force. -/
def art30InTime (eif communication : Nat) : Bool := within eif 30 communication

/-- Source: DL 154/2013 [decreto] art. 33 n.º 3 (vigor 1900-01-01). With n.º 2: a PIN (DL 174/2008) or PIN+ (DL 285/2007) recognised at entry into force keeps PIN status unless the promoter does no due step within 90 days of entry into force. -/
def art33OldPinLapsed (wasPinOrPinPlus : Bool) (eif : Nat) (firstDiligence : Option Nat) (today : Nat) : Bool :=
  wasPinOrPinPlus && lapsedFor eif 90 firstDiligence today

/-- An old PIN never lapses during the first 90 days after entry into force. -/
theorem art33_no_lapse_early (w : Bool) (eif t : Nat) (f : Option Nat) (h : t ≤ eif + 90) :
    art33OldPinLapsed w eif f t = false := by
  simp [art33OldPinLapsed, lapsedFor]
  intro _ h'; omega

end Law.Acts.DL_154_2013.P007
