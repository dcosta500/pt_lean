import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1956 — GEDALM (Res. ALRAM 41/2020/M), DLR 5/2000/M, DLR 5/2016/M, DLR 32/2017/M,
  DL 187/70, DL 441-A/82, DL 110/85

All text read from `data/dre.sqlite3` with `tools/batches.py show` / `tools/show_article.py`.

## Articles formalized
* Res. ALRAM 41/2020/M (performance-evaluation regulation of the Madeira assembly staff, GEDALM):
  - art. 9: yearly calendar of the ordinary evaluation (`OrdinaryCalendar`), extraordinary
    evaluation trigger (n.º 2), request deadline 31 Dec of the previous year (n.º 4), information in
    the first half of December (n.º 6), who evaluates (n.º 5).
  - art. 11: ordinary-evaluation requirement (≥ 6 months of relationship and of effective service).
  - art. 16: Comissão Paritária composition, terms, designation deadline, substitution.
  - art. 22: final score (60 % objectives / 40 % competences) and the qualitative mentions,
    including Desempenho excelente (n.º 4).
  - art. 24: extraordinary evaluation (cases, deadline, 4,400 threshold, excelente only at 5).
  - art. 26: managers (3–5 objectives, 3 + 4 = 7 competences, 75 % / 25 %, mentions of art. 22).
  - art. 27: complaint (15 working days), decision (15 working days), prior opinions.
* DLR 5/2000/M arts. 2, 3, 4: regional IRS deduction of 15 % of reinvested profits (2000–2002),
  capped by the C/D collecta, carry-forward, eligible investment and access conditions.
* DLR 5/2016/M art. 4 (Forum participants), art. 5 (yearly meeting, 90-day announcement),
  art. 9 (Council meetings, extraordinary convocation).
* DLR 32/2017/M art. 8: numbering of the complementary regional road network (n.º 2, n.º 4).
* DL 187/70 arts. 1, 4, 5, 5-A: abandonment of securities, income and deposits in favour of the
  State; yearly list; restitution/action extinction; notification.
* DL 441-A/82 arts. 14, 17, 19, 20, 26: teaching cooperatives.
* DL 110/85 art. 4: conditions of the housing loans.

## Modelling choices
* Scores are kept exact: the final score × 1000 is the fraction `num / den` (`Score`), so no
  rounding is introduced. Art. 22 ranges "3,500 a 3,999" etc. are read as half-open bands
  `[3500, 4000)`, `[2000, 3500)`, `[1000, 2000)` (the 3-decimal upper bounds are read as "below the
  next band"); "Desempenho muito bom" is `[4000, 5000]`. Per-item scales 5/3/1 and arithmetic means
  are those of arts. 20 and 21 (read from the DB); the minimum of 4 objectives and 7 competences is
  art. 19 n.os 2 and 6.
* "superação, no mínimo, de 70 % dos objetivos" is `100·superados ≥ 70·n`; same for competences.
  The CCA validation of a muito bom proposal is a `Bool` input.
* Working-day deadlines (arts. 9 f), 16 n.º 5, 27) are counted on an abstract working-day index
  (`Nat`); the calendar of working days is outside the text.
* DL 187/70 and DL 441-A/82 amounts are kept in escudo centavos (1000$00 = 100000); no conversion.
* DL 187/70 art. 4 "após o 5.º ano da sua constituição" is read as: the list is due from the
  calendar year constitution year + 5 onwards (the year of constitution being the 1st year).
* DL 187/70 art. 5 n.º 4: the rights can be exercised until 1 March of the third year after the "1
  de Março seguinte à apresentação", that day included (Código Civil, art. 279 c)). An end on a
  Sunday or holiday passes, for the request to the minister (n.º 2) and for the action (n.º 3),
  which also passes from the judicial holidays (Código Civil, arts. 279 e) and 296). The other
  reading: the application may be filed during the judicial holidays, so they are not equated to
  Sundays.
* DLR 5/2016/M art. 4 "maiores de 18 anos" read as having completed 18 years.

## Theorems
* `mention_gap_high_score_no_requirements`, `gap1_witness`: a worker whose final score is ≥ 4 but
  who does not surpass 70 % of the objectives gets no mention at all (finding).
* `gap2_witness`: a worker who meets the 70 %/70 % requirements, with a validated proposal,
  but scores in [3,5; 4) gets no mention either (finding).
* `gap1_witness_manager`: the same gap for managers (art. 26 n.º 6 applies art. 22 n.º 3).
* `excelente_implies_muitoBom`; `extra_gap_4000_4399` (note only, see below).
* `art11_excludes_extraordinary_n2`: art. 9 n.º 2 extraordinary evaluation never overlaps ordinary
  eligibility; `calendar_ordered`; `inform_before_request`.
* `comissao_counts_consistent`.
* `carryForward_ends_2005`: no part of the DLR 5/2000/M deduction survives beyond 2005.
* `abandon_income_before_title`, `extinction_timely`, `extinction_late_filing_extra_year`,
  `late_notification_restarts`.
* `road_gap_exactly_3km`: a stretch of exactly 3 km has no designation rule (finding).
* `capital_ratio`, `pub_deadline`, `forum_latest_announcement`.

## Findings
1. Res. ALRAM 41/2020/M art. 22 n.º 3: the mentions do not cover every attainable score.
   b) «Desempenho bom» only applies when the 70 %/70 % requirements are *not* met *and* the score
   is 3,500–3,999; a) requires the requirements *and* a score ≥ 4. So (i) a score ≥ 4 without
   the requirements (`gap1_witness`: 4 objectives, 2 surpassed + 2 attained, 7 competences at a high
   level → 4,4) and (ii) the requirements met with a score in [3,5; 4) (`gap2_witness`: 3 of 4
   objectives surpassed + 1 not attained, 5 of 7 competences high + 2 not demonstrated → ≈ 3,943)
   receive no mention. Both use only the scales of arts. 19–21. Managers (art. 26 n.º 6) inherit
   the gap (`gap1_witness_manager`).
2. DLR 32/2017/M art. 8 n.º 4: stretches «com extensão inferior a 3 km» keep the old name plus a
   digit, those «superior a 3 km» get the 201+ numbering; a stretch of exactly 3 km has no rule
   (`road_gap_exactly_3km`). Depends on lengths being measured exactly (e.g. in metres).

## Notes (not findings)
* Art. 24 n.º 5 applies art. 22 "com as devidas adaptações": under the literal art. 22 bands an
  extraordinary score in [4,000; 4,400) has no mention (`extra_gap_4000_4399`); the adaptation
  clause plausibly lets «bom» absorb it, so this is only a note.
* Art. 24 n.º 1 b) (managers in other functions) widens the art. 9 n.º 2 trigger; no conflict.
* Art. 26 n.º 4 refers to "competências previamente determinadas previstas no n.º 3", while those
  common competences are in n.º 2 (n.º 3 deals with the non-common ones): drafting slip.
* DLR 5/2000/M art. 2 is spent (profits of 2000–2002, carry-forward to 2005 at the latest);
  formalized anyway as it is a computable rule. "um dos três exercícios seguintes" is read as any
  of the three following years.
* DL 187/70 art. 5 n.º 4: a list filed late (after 1 March) postpones the extinction by one year
  (`extinction_late_filing_extra_year`). Art. 5-A n.º 3 only shifts the judicial action, not the
  administrative restitution request of art. 5 n.º 2. For values exempt from notification
  (n.º 2), n.º 3 is read as not applying.
* DL 441-A/82 art. 26 n.º 2 is a spent 1982 transitional deadline; n.º 1 only refers to the Code.

## Left out
Art. 9 n.º 1 b)/c) contents of meetings, art. 24 n.º 4 curricular elements (judgment),
DL 187/70 art. 5 n.º 1 destination of the assets (ministerial decision), DLR 5/2016/M
organisational paragraphs (presidency, logistics).
-/

namespace Law.Acts.Varios.P1956

open Law
open Law.Prazos (ateFimEmJuizo passaFim)

/-! ## Res. ALRAM 41/2020/M art. 9 — calendar -/

/-- A closed window of dates. -/
structure Window where
  start : Date
  stop  : Date
  deriving Repr, DecidableEq

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 1 (vigor 2025-01-01). Yearly calendar of the ordinary evaluation held in year `y` (about year `y-1`): a) Jan 1–15 self-evaluation, b) Jan 16–31 CCA harmonisation, c) February interviews, d) proposals by Mar 15, e) CCA by Apr 15, f) homologation by Apr 30. -/
def ordinaryCalendar (y : Nat) : List Window :=
  [ ⟨⟨y, 1, 1⟩, ⟨y, 1, 15⟩⟩,
    ⟨⟨y, 1, 16⟩, ⟨y, 1, 31⟩⟩,
    ⟨⟨y, 2, 1⟩, ⟨y, 2, Date.daysInMonth y 2⟩⟩,
    ⟨⟨y, 1, 1⟩, ⟨y, 3, 15⟩⟩,
    ⟨⟨y, 1, 1⟩, ⟨y, 4, 15⟩⟩,
    ⟨⟨y, 1, 1⟩, ⟨y, 4, 30⟩⟩ ]

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 1 f) (vigor 2025-01-01). The evaluated take notice of the homologation within 10 working days (working-day index). -/
def noticeTimely (homologationWD noticeWD : Nat) : Bool :=
  homologationWD ≤ noticeWD && noticeWD ≤ homologationWD + 10

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 11 (vigor 2025-01-01). Ordinary evaluation: at least six months of public-employment relationship in the previous year and the corresponding effective service. -/
def ordinaryEligible (monthsRelation monthsService : Nat) : Bool :=
  6 ≤ monthsRelation && 6 ≤ monthsService

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 2 (vigor 2025-01-01). Extraordinary evaluation: art. 11 not met, and no last relevant evaluation or the worker wants it replaced. -/
def extraordinaryN2 (monthsRelation monthsService : Nat) (hasLastRelevant wantsReplace : Bool) : Bool :=
  !ordinaryEligible monthsRelation monthsService && (!hasLastRelevant || wantsReplace)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 4 (vigor 2025-01-01). The curricular weighting is requested by 31 December of the year before the evaluation year `y`. -/
def requestDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 6 (vigor 2025-01-01). Services inform the workers of n.º 2 in the first half of December of the year before. -/
def informWindow (y : Nat) : Window := ⟨⟨y - 1, 12, 1⟩, ⟨y - 1, 12, 15⟩⟩

/-- Who evaluates. -/
inductive Evaluator | immediateSuperior | designatedBySG
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 9 n.º 5 (vigor 2025-01-01). The immediate superior evaluates; if absent or impeded, an evaluator designated by the secretário-geral. -/
def evaluator (superiorAvailable : Bool) : Evaluator :=
  if superiorAvailable then .immediateSuperior else .designatedBySG

theorem art11_excludes_extraordinary_n2 (r s : Nat) (h w : Bool) :
    ordinaryEligible r s = true → extraordinaryN2 r s h w = false := by
  intro hE; simp [extraordinaryN2, hE]

/-- The deadline windows end in calendar order a) ≤ b) ≤ c) ≤ d) ≤ e) ≤ f). -/
theorem calendar_ordered (y : Nat) :
    ((ordinaryCalendar y).map (fun w => w.stop.key)).Pairwise (· ≤ ·) := by
  simp only [ordinaryCalendar, List.map, Date.key, Date.daysInMonth]
  split <;> simp <;> omega

theorem inform_before_request (y : Nat) : (informWindow y).stop < requestDeadline y := by
  show (y - 1) * 10000 + 12 * 100 + 15 < (y - 1) * 10000 + 12 * 100 + 31
  omega

/-! ## art. 16 — Comissão Paritária -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 2 (vigor 1900-01-01). Four sitting members: two for the administration, two for the workers. -/
def sittingAdmin : Nat := 2
def sittingWorkers : Nat := 2
def sittingTotal : Nat := 4

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 3 (vigor 1900-01-01). Administration: four designated for four years, two effective and two substitutes. -/
def adminDesignated : Nat := 4
def adminSubstitutes : Nat := 2
def termYears : Nat := 4

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 4 (vigor 1900-01-01). Workers: six elected for four years in December, two effective and four substitutes. -/
def workersElected : Nat := 6
def workersSubstitutes : Nat := 4
def electionMonth : Nat := 12

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 5 (vigor 1900-01-01). The administration members are designated within ten working days after the workers' election. -/
def designationTimely (electionWD designationWD : Nat) : Bool := designationWD ≤ electionWD + 10

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 6 (vigor 1900-01-01). An effective member is replaced by a substitute when interrupting the mandate or when he took part (as evaluated or evaluator) in the case. -/
def mustBeReplaced (interrupts participatedInCase : Bool) : Bool := interrupts || participatedInCase

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 16 n.º 1 (vigor 1900-01-01). The Commission gives an opinion on a complaint only if the worker asked for it in a reasoned request accompanying the complaint. -/
def comissaoOpines (requestedWithComplaint : Bool) : Bool := requestedWithComplaint

theorem comissao_counts_consistent :
    sittingAdmin + sittingWorkers = sittingTotal ∧
    adminDesignated = sittingAdmin + adminSubstitutes ∧
    workersElected = sittingWorkers + workersSubstitutes := by decide

/-! ## art. 22 — final score and mentions -/

/-- Objective counts by level (art. 20: 5 / 3 / 1). -/
structure Objs where
  sup : Nat
  ati : Nat
  nao : Nat
  deriving Repr, DecidableEq

/-- Competence counts by level (art. 21: 5 / 3 / 1). -/
structure Comps where
  elev : Nat
  dem  : Nat
  nd   : Nat
  deriving Repr, DecidableEq

def Objs.n (o : Objs) : Nat := o.sup + o.ati + o.nao
def Objs.pts (o : Objs) : Nat := 5 * o.sup + 3 * o.ati + o.nao
def Comps.n (c : Comps) : Nat := c.elev + c.dem + c.nd
def Comps.pts (c : Comps) : Nat := 5 * c.elev + 3 * c.dem + c.nd

/-- Final score × 1000 as an exact fraction `num / den`. -/
structure Score where
  num : Nat
  den : Nat

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 22 n.º 1 (vigor 2025-01-01). Weighted mean of the two parameter means (weights in percent), × 1000, exact. -/
def score (wO wC : Nat) (o : Objs) (c : Comps) : Score :=
  ⟨10 * (wO * o.pts * c.n + wC * c.pts * o.n), o.n * c.n⟩

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 22 n.º 2 (vigor 2025-01-01). Workers: objectives 60 %, competences 40 %. -/
def workerScore (o : Objs) (c : Comps) : Score := score 60 40 o c

/-- `lo ≤ score < hi` (× 1000). -/
def Score.inBand (s : Score) (lo hi : Nat) : Bool := lo * s.den ≤ s.num && s.num < hi * s.den

inductive Mention | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 22 n.º 3 a) (vigor 2025-01-01). Requirements of «muito bom»: at least 70 % of objectives surpassed and at least 70 % of competences at a high level. -/
def mbRequirements (o : Objs) (c : Comps) : Bool :=
  70 * o.n ≤ 100 * o.sup && 70 * c.n ≤ 100 * c.elev

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 22 n.º 3 (vigor 2025-01-01). Mentions: a) muito bom = requirements + CCA validation + score in [4, 5]; b) bom = requirements not met + [3,500; 4); c) regular [2; 3,5); d) inadequado [1; 2); `none` = no mention applies. -/
def mention (s : Score) (o : Objs) (c : Comps) (ccaValidates : Bool) : Option Mention :=
  if mbRequirements o c && ccaValidates && 4000 * s.den ≤ s.num && s.num ≤ 5000 * s.den then
    some .muitoBom
  else if !mbRequirements o c && s.inBand 3500 4000 then some .bom
  else if s.inBand 2000 3500 then some .regular
  else if s.inBand 1000 2000 then some .inadequado
  else none

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 22 n.º 4 (vigor 2025-01-01). Excelente: a muito bom mention, all objectives surpassed, ≥ 90 % competences at a high level and none not demonstrated, evaluator proposal, reasoning and favourable CCA opinion. -/
def excelente (s : Score) (o : Objs) (c : Comps) (ccaValidates proposal reasoned ccaFavourable : Bool) : Bool :=
  mention s o c ccaValidates == some .muitoBom &&
  o.ati == 0 && o.nao == 0 && 90 * c.n ≤ 100 * c.elev && c.nd == 0 &&
  proposal && reasoned && ccaFavourable

theorem excelente_implies_muitoBom (s : Score) (o : Objs) (c : Comps) (v p r f : Bool) :
    excelente s o c v p r f = true → mention s o c v = some .muitoBom := by
  intro h
  simp only [excelente, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1.1.1.1.1

/-- Finding: a score of at least 4 without the 70 %/70 % requirements gets no mention. -/
theorem mention_gap_high_score_no_requirements (s : Score) (o : Objs) (c : Comps) (v : Bool)
    (hreq : mbRequirements o c = false) (hs : 4000 * s.den ≤ s.num) :
    mention s o c v = none := by
  have h1 : s.inBand 3500 4000 = false := by
    simp only [Score.inBand, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  have h2 : s.inBand 2000 3500 = false := by
    simp only [Score.inBand, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  have h3 : s.inBand 1000 2000 = false := by
    simp only [Score.inBand, Bool.and_eq_false_iff, decide_eq_false_iff_not]; right; omega
  simp [mention, hreq, h1, h2, h3]

/-- 4 objectives (2 surpassed, 2 attained), 7 competences at a high level: score 4,4, no mention. -/
theorem gap1_witness :
    let o : Objs := ⟨2, 2, 0⟩; let c : Comps := ⟨7, 0, 0⟩
    (workerScore o c).num = 4400 * (workerScore o c).den ∧
    mention (workerScore o c) o c true = none := by decide

/-- 3 of 4 objectives surpassed + 1 not attained, 5 of 7 competences high + 2 not demonstrated:
requirements met and validated, score ≈ 3,943, no mention. -/
theorem gap2_witness :
    let o : Objs := ⟨3, 0, 1⟩; let c : Comps := ⟨5, 0, 2⟩
    mbRequirements o c = true ∧ (workerScore o c).inBand 3900 4000 = true ∧
    mention (workerScore o c) o c true = none := by decide

/-! ## art. 24 — extraordinary evaluation -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 24 n.º 1 (vigor 2025-01-01). Extraordinary evaluation on request filed by 31 Dec of the previous year: a) art. 11 not met, or b) exercising another office preventing evaluation; in both cases no relevant last evaluation or wish to replace it. -/
def extraordinaryN24 (y : Nat) (filed : Date) (art11Met otherOffice hasLastRelevant wantsReplace : Bool) : Bool :=
  decide (filed ≤ requestDeadline y) && (!art11Met || otherOffice) && (!hasLastRelevant || wantsReplace)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 24 n.º 5 (vigor 2025-01-01). Curricular score `s` (× 1000): a) muito bom needs ≥ 4,400 (and CCA validation); otherwise the art. 22 bands, read literally (bom [3,5; 4), regular, inadequado). -/
def extraMention (s : Nat) (ccaValidates : Bool) : Option Mention :=
  if 4400 ≤ s && s ≤ 5000 && ccaValidates then some .muitoBom
  else if 3500 ≤ s && s < 4000 then some .bom
  else if 2000 ≤ s && s < 3500 then some .regular
  else if 1000 ≤ s && s < 2000 then some .inadequado
  else none

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 24 n.º 5 b) (vigor 2025-01-01). Excelente in curricular weighting only for a muito bom with score 5, a reasoned proposal and a favourable CCA opinion. -/
def extraExcelente (s : Nat) (ccaValidates proposal ccaFavourable : Bool) : Bool :=
  extraMention s ccaValidates == some .muitoBom && s == 5000 && proposal && ccaFavourable

/-- Note: under the literal art. 22 bands, [4,000; 4,400) has no extraordinary mention. -/
theorem extra_gap_4000_4399 (s : Nat) (v : Bool) (h1 : 4000 ≤ s) (h2 : s < 4400) :
    extraMention s v = none := by
  unfold extraMention
  have a : (4400 ≤ s) = False := by simp; omega
  have b : (s < 4000) = False := by simp; omega
  have c : (s < 3500) = False := by simp; omega
  have d : (s < 2000) = False := by simp; omega
  simp [a, b, c, d]

/-! ## art. 26 — managers -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 26 n.º 2 (vigor 2025-01-01). Managers: three to five objectives; three common plus four non-common competences, seven in total. -/
def managerContractValid (nObjectives commonComps nonCommonComps : Nat) : Bool :=
  3 ≤ nObjectives && nObjectives ≤ 5 && 3 ≤ commonComps && nonCommonComps == 4 &&
  commonComps + nonCommonComps == 7

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 26 n.º 5 (vigor 2025-01-01). Managers: objectives 75 %, competences 25 %; mentions of art. 22 n.os 3 and 4 apply (n.º 6). -/
def managerScore (o : Objs) (c : Comps) : Score := score 75 25 o c

theorem gap1_witness_manager :
    let o : Objs := ⟨2, 2, 0⟩; let c : Comps := ⟨4, 3, 0⟩
    managerContractValid o.n 3 4 = true ∧
    4000 * (managerScore o c).den ≤ (managerScore o c).num ∧
    mention (managerScore o c) o c true = none := by decide

/-! ## art. 27 — complaint -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 27 n.º 1 (vigor 1900-01-01). Written complaint to the secretário-geral within 15 working days of knowledge of the homologation. -/
def complaintTimely (knowledgeWD filedWD : Nat) : Bool :=
  knowledgeWD ≤ filedWD && filedWD ≤ knowledgeWD + 15

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 27 n.º 5 (vigor 1900-01-01). Decision within at most 15 working days of receipt. -/
def decisionDeadlineWD (receiptWD : Nat) : Nat := receiptWD + 15

/-- Prior opinion before deciding a complaint. -/
inductive PriorOpinion | none | comissaoParitaria | cca
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 41/2020/M [anexo] art. 27 n.º 2 (vigor 1900-01-01). Workers: Comissão Paritária opinion only if requested (art. 16 n.º 1); n.º 3: managers: CCA opinion always. -/
def priorOpinion (isManager requestedCP : Bool) : PriorOpinion :=
  if isManager then .cca else if requestedCP then .comissaoParitaria else .none

/-! ## DLR 5/2000/M — reinvested profits deduction -/

/-- Source: DLR 5/2000/M [corpo] art. 2 n.º 1 (vigor 1900-01-01). Deduction of 15 % of profits reinvested in exercises 2000–2002, up to the collecta of categories C and D; result in 10⁻⁵ cent. -/
def deduction (year : Nat) (reinvested collectaCD : Cents) : Int :=
  if 2000 ≤ year ∧ year ≤ 2002 then min (scaled reinvested 15000) (collectaCD * 100000) else 0

/-- Source: DLR 5/2000/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Amounts not deducted in an exercise may be carried to one of the three following exercises. -/
def carryForwardOk (origin target : Nat) : Bool := origin < target && target ≤ origin + 3

theorem carryForward_ends_2005 (o t : Nat) (h : 2000 ≤ o ∧ o ≤ 2002) :
    carryForwardOk o t = true → t ≤ 2005 := by
  simp [carryForwardOk]; omega

/-- Kinds of tangible fixed assets, with the facts that decide the exclusions of art. 3 n.º 1. -/
inductive AssetKind
  | land (extractiveProject : Bool)
  | building (linkedToProductionOrAdmin : Bool)
  | lightPassengerCar
  | comfortOrDecoration
  | transportEquipment (transportSector : Bool)
  | other (directlyAssociated : Bool)
  deriving DecidableEq, Repr

/-- Source: DLR 5/2000/M [corpo] art. 3 n.º 1 (vigor 2001-05-11). Exclusions a)–f). -/
def excluded : AssetKind → Bool
  | .land e => !e
  | .building l => !l
  | .lightPassengerCar => true
  | .comfortOrDecoration => true
  | .transportEquipment ts => ts
  | .other a => !a

/-- Source: DLR 5/2000/M [corpo] art. 3 n.º 2 (vigor 2001-05-11). Eligible: tangible fixed asset in Madeira, used in the business, new, not excluded, and an initial investment (new establishment, extension or fundamental change). -/
def eligibleInvestment (inMadeira usedInBusiness new initialInvestment : Bool) (k : AssetKind) : Bool :=
  inMadeira && usedInBusiness && new && !excluded k && initialInvestment

/-- Source: DLR 5/2000/M [corpo] art. 3 n.º 3 (vigor 2001-05-11). Projects must be viable, with the beneficiary financing at least 25 %. -/
def projectEligible (viable : Bool) (ownFunding total : Cents) : Bool :=
  viable && decide (25 * total ≤ 100 * ownFunding)

/-- Source: DLR 5/2000/M [corpo] art. 4 (vigor 2001-05-11). Access: profit not assessed by indirect methods, assets kept ≥ 5 years, no tax/social-security debts (or secured). -/
def accessOk (indirectAssessment : Bool) (yearsKept : Nat) (debts debtsSecured : Bool) : Bool :=
  !indirectAssessment && 5 ≤ yearsKept && (!debts || debtsSecured)

/-! ## DLR 5/2016/M — Forum and Council of Madeiran communities -/

/-- Source: DLR 5/2016/M [corpo] art. 4 (vigor 2023-05-12). Voting participants: Madeiran emigrants or descendants, 18 or over, resident abroad or returned, previously registered; observers/guests take part without vote (n.º 3). -/
def forumVoter (emigrantOrDescendant : Bool) (age : Nat) (residentAbroadOrReturned registered : Bool) : Bool :=
  emigrantOrDescendant && 18 ≤ age && residentAbroadOrReturned && registered

/-- Source: DLR 5/2016/M [corpo] art. 5 n.º 1 (vigor 2023-05-12). Yearly meeting, as a rule June–September, announced publicly at least 90 days in advance. -/
def forumAnnouncementOk (announced meeting : Date) : Bool := announced.toDays + 90 ≤ meeting.toDays

/-- Source: DLR 5/2016/M [corpo] art. 5 n.º 1 (vigor 2023-05-12). The usual meeting window (exceptions allowed: "em regra"). -/
def forumUsualMonth (m : Nat) : Bool := 6 ≤ m && m ≤ 9

theorem forum_latest_announcement :
    forumAnnouncementOk ⟨2026, 3, 3⟩ ⟨2026, 6, 1⟩ = true ∧
    forumAnnouncementOk ⟨2026, 3, 4⟩ ⟨2026, 6, 1⟩ = false := by decide

/-- Source: DLR 5/2016/M [corpo] art. 9 n.º 2 (vigor 2023-05-12). Extraordinary Council meeting: convened by the government member, or by more than one third of the councillors from at least 5 different countries. -/
def councilExtraordinary (byGovernment : Bool) (requesters councillors countries : Nat) : Bool :=
  byGovernment || (councillors < 3 * requesters && 5 ≤ countries)

/-! ## DLR 32/2017/M art. 8 — complementary roads -/

/-- How a stretch moved from the principal to the complementary network is designated. -/
inductive RoadDesignation | oldNamePlusDigit | complementaryNumber
  deriving DecidableEq, Repr

/-- Source: DLR 32/2017/M [corpo] art. 8 n.º 4 (vigor 1900-01-01). Stretches under 3 km keep the principal name plus a digit (101-1); over 3 km take the 201+ numbering of n.º 2; length in metres. -/
def roadDesignation (lengthM : Nat) : Option RoadDesignation :=
  if lengthM < 3000 then some .oldNamePlusDigit
  else if 3000 < lengthM then some .complementaryNumber
  else none

/-- Source: DLR 32/2017/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Complementary network numbering starts at 201. -/
def complementaryFirstNumber : Nat := 201

/-- Finding: exactly 3 km is covered by neither branch. -/
theorem road_gap_exactly_3km (l : Nat) : roadDesignation l = none ↔ l = 3000 := by
  unfold roadDesignation
  by_cases h1 : l < 3000
  · simp [h1]; omega
  · by_cases h2 : 3000 < l
    · simp [h1, h2]; omega
    · simp [h1, h2]; omega

/-! ## DL 187/70 — abandonment in favour of the State -/

inductive Holding | securities | income | deposits
  deriving DecidableEq, Repr

/-- Source: DL 187/1970 [corpo] art. 1 (vigor 1900-01-01). Inactivity periods: a) securities 20 years, b) their income 5 years, c) deposits 15 years. -/
def abandonmentYears : Holding → Nat
  | .securities => 20
  | .income => 5
  | .deposits => 15

/-- Source: DL 187/1970 [corpo] art. 1 (vigor 1900-01-01). Abandoned when the holder has not acted for the whole period. -/
def abandoned (h : Holding) (yearsInactive : Nat) : Bool := abandonmentYears h ≤ yearsInactive

theorem abandon_income_before_title (y : Nat) :
    abandoned .securities y = true → abandoned .income y = true := by
  simp [abandoned, abandonmentYears]; omega

/-- Source: DL 187/1970 [corpo] art. 4 n.º 1 (vigor 1987-12-02). From the year after the 5th year of constitution, the list (or a nil certificate) is filed by the last day of February. -/
def listDue (constitutionYear year : Nat) : Bool := constitutionYear + 5 ≤ year

/-- Source: DL 187/1970 [corpo] art. 4 n.º 1 (vigor 1987-12-02). Filing deadline: last day of February of the year. -/
def listDeadline (year : Nat) : Date := ⟨year, 2, Date.daysInMonth year 2⟩

/-- Source: DL 187/1970 [corpo] art. 5 n.º 4 (vigor 1980-01-05). The 1 March following the presentation of the list. -/
def marchFirstAfter (p : Date) : Date := if p.m < 3 then ⟨p.y, 3, 1⟩ else ⟨p.y + 1, 3, 1⟩

/-- Restitution request (n.º 2) and action (n.º 3) extinguish three years after that 1 March. This
is the nominal end, before it passes.
Source: DL 187/1970 [corpo] art. 5 n.º 4 (vigor 1980-01-05). -/
def extinction (p : Date) : Date := ⟨(marchFirstAfter p).y + 3, 3, 1⟩

/-- Restitution may be requested until the extinction; ordered if the minister finds it founded
(input); alienated assets give an indemnity instead.
Source: DL 187/1970 [corpo] art. 5 n.ºs 2 and 4 (vigor 1980-01-05). -/
def restitutionOutcome (presented request : Date) (founded alienated : Bool) : Option Bool :=
  if request ≤ passaFim (extinction presented) && founded then some alienated else none

/-- The action for the assets is brought in time, when the notification did not restart the period.
Source: DL 187/1970 [corpo] art. 5 n.ºs 3 and 4 (vigor 1980-01-05). -/
def restitutionActionInTime (presented filed : Date) : Bool :=
  ateFimEmJuizo (extinction presented) filed

/-- 1 March 2026 is a Sunday: the last day is Monday. -/
example : [⟨2026, 3, 2⟩, ⟨2026, 3, 3⟩].map (restitutionOutcome ⟨2023, 2, 10⟩ · true false) =
      [some false, none] ∧
    [⟨2026, 3, 2⟩, ⟨2026, 3, 3⟩].map (restitutionActionInTime ⟨2023, 2, 10⟩) = [true, false] := by
  decide +kernel

theorem extinction_timely (y : Nat) (p : Date) (hy : p.y = y) (hm : p.m ≤ 2) :
    extinction p = ⟨y + 3, 3, 1⟩ := by
  have h : p.m < 3 := by omega
  simp [extinction, marchFirstAfter, hy, h]

theorem extinction_late_filing_extra_year (y : Nat) (p : Date) (hy : p.y = y) (hm : 3 ≤ p.m) :
    extinction p = ⟨y + 4, 3, 1⟩ := by
  have h : ¬ p.m < 3 := by omega
  simp [extinction, marchFirstAfter, hy, h]

/-- Add `k` calendar months, clamping the day (CC art. 279 c)). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 187/1970 [corpo] art. 5-A n.º 1 (vigor 1980-01-05). Finance office notifies the holders by registered letter within three months of receiving the list. -/
def notificationDeadline (received : Date) : Date := addMonths received 3

/-- Source: DL 187/1970 [corpo] art. 5-A n.º 2 (vigor 1980-01-05). No notification for values under 1000$00 (escudo centavos). -/
def notificationRequired (valueCentavos : Nat) : Bool := 100000 ≤ valueCentavos

/-- Source: DL 187/1970 [corpo] art. 5-A n.º 3 (vigor 1980-01-05). Start of the action period: if the required notification was late (or info missing/wrong, n.º 4), it runs from the day the letter is sent; `none` if a required letter was never sent. -/
def actionStart (received : Date) (valueCentavos : Nat) (sent : Option Date) (infoDefective : Bool) : Option Date :=
  if !notificationRequired valueCentavos then some (marchFirstAfter received)
  else match sent with
    | none => none
    | some s =>
      if s ≤ notificationDeadline received && !infoDefective then some (marchFirstAfter received)
      else some s

theorem late_notification_restarts :
    actionStart ⟨2025, 2, 20⟩ 500000 (some ⟨2025, 6, 15⟩) false = some ⟨2025, 6, 15⟩ ∧
    actionStart ⟨2025, 2, 20⟩ 500000 (some ⟨2025, 5, 20⟩) false = some ⟨2025, 3, 1⟩ := by decide

/-! ## DL 441-A/82 — teaching cooperatives -/

/-- Source: DL 441-A/1982 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Yearly training plan, sent to Inscoop, by 1 October. -/
def trainingPlanTimely (year : Nat) (d : Date) : Bool := decide (d ≤ ⟨year, 10, 1⟩)

/-- Source: DL 441-A/1982 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Minimum share capital: 50000$00, higher education 1 000 000$00 (escudo centavos). -/
def minCapital (higherEducation : Bool) : Nat := if higherEducation then 100000000 else 5000000

theorem capital_ratio : minCapital true = 20 * minCapital false := by decide

/-- Source: DL 441-A/1982 [corpo] art. 19 n.º 2 a) (vigor 1900-01-01). Special-education cooperatives: at least 2,5 % of net annual surplus to the integration reserve (10⁻⁵ unit). -/
def integrationReserveOk (surplus allocated : Cents) : Bool := decide (scaled surplus 2500 ≤ allocated * 100000)

/-- Source: DL 441-A/1982 [corpo] art. 20 (vigor 1900-01-01). No remuneration of capital titles; reversions to mandatory reserves ≥ 50 % of what may return to members. -/
def surplusDistributionOk (capitalRemuneration reserves returnable : Cents) : Bool :=
  capitalRemuneration == 0 && decide (returnable ≤ 2 * reserves)

/-- Source: DL 441-A/1982 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Statutes contrary to the decree adapted within 30 days of publication (DR 1982-11-06). -/
def adaptationDeadline : Date := Date.addDays ⟨1982, 11, 6⟩ 30

theorem pub_deadline : adaptationDeadline = ⟨1982, 12, 6⟩ := by decide

/-! ## DL 110/85 art. 4 — housing loans -/

/-- Source: DL 110/1985 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Loans depend on a) compliance with earlier similar contracts and b) settled commitments to the State and essential public-service companies. -/
def loanAccess (priorContractsOk stateSettled : Bool) : Bool := priorContractsOk && stateSettled

/-- Source: DL 110/1985 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Construction: cost per m² ≤ Portaria 580/83 limit and dwelling value ≤ 80 % of its maxima (parameters); n.º 3 the same value cap for acquisitions under development contracts. -/
def housingWithinLimits (isConstruction : Bool) (costPerM2 costLimit value maxValue : Cents) : Bool :=
  (!isConstruction || decide (costPerM2 ≤ costLimit)) && decide (100 * value ≤ 80 * maxValue)

end Law.Acts.Varios.P1956
