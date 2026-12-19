import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1982: firefighters' legal protection, Camões I.P., AICEP statutes, INE statisticians' career,
# diagnosis/therapy technicians, PRR procurement, housing preference rights, immigration transition, SNS doctors

## Articles formalized
* DL 263/2009 art. 27 (entry into force 90 days after publication on 2009-09-28: 2009-12-27).
* DL 286/2009 art. 4 (six required elements; eight days to complete after notification, else deemed withdrawal;
  ANPC bears the expenses).
* DL 21/2012 art. 11 (at least one 2nd-grade director from the diplomatic career, ≥ conselheiro de embaixada, ≥ 6
  years in the category), art. 13 (cooperation fundo de maneio never below 15 % of cooperation expenses).
* DL 229/2012 [anexo] art. 5 (AICEP project scope: 25 M€ / 75 M€ / 40 M€ thresholds; b) prior agreement; c) FDI
  reception), art. 15 (board: president + 4 executive, up to 3 unpaid non-executive, majority with business
  experience), art. 19 (conselho fiscal 1 + 2 + 1 substitute, ROC outside it and CMVM-registered, 3-year terms,
  holdover), art. 20 n.º 2 h) (prior opinion for obligations above 5 % of net assets unless in the plan).
* DL 187/2015 art. 4 (ingress on approval in a course of ≥ 6 months during the probation period, theoretical and
  practical phases), art. 6 (3 years' permanence from approval; indemnity = training costs), art. 11 (automatic
  transition, opposition within 30 days), art. 12 (repositioning: next level, 2nd position floor, 52 € rule, base pay
  includes diuturnidades).
* DL 25/2019 art. 4 (phasing 50 % / 75 % / 100 % of the pay increase in 2019; repositioning at the level equal to the
  base pay of 2017-12-31).
* DL 15/2021 art. 10 (in force from the day after publication, 2021-02-24, until 2026-06-30; PRR only from 2023-01-01).
* DL 89/2021 art. 6 (public preference rights, ranking municipalities > regions > State, after tenants and
  cooperatives; 10-day period), art. 7 (IHRU only if municipalities and regions did not exercise; single 10-day period;
  best-ranked prevails), art. 8 (IHRU duty to report; portaria within 30 days of publication), art. 10 (advert
  obligations; coimas 250–3 740 € / 2 500–44 890 €; proceeds 60/30/10).
* DL 37-A/2024 art. 3 (entry into force 2024-06-04; non-application to procedures started until then and to persons
  registered and contributing before it, whose requests must be filed by 2025-12-31).
* DL 41/2024 art. 5 (competence to open, ACSS for MGF/SP except HFA, opening within 30 days of the internship list),
  art. 6 (60/40 weighted score rounded to the hundredth, tie-breaks), art. 7 (≥ 10 "sem arredondamentos", option
  period 3–5 working days, contract within 10 working days, exclusions, pay position).

## Modelling choices and readings
* Day deadlines ("oito dias", "10 dias", "30 dias") count calendar days from the trigger excluded, unless the text says
  "dias úteis" (DL 41/2024 art. 7), which uses `Law.Prazos.addC` with a caller-supplied working-day predicate.
* Money in cents, percentages as plain integers compared by cross-multiplication (no rounding is stated).
* DL 41/2024 art. 6: grades are inputs in thousandths of a valor; the weighted score is exact in ten-thousandths;
  "arredondada à centésima" is rounded half up (the text does not say which rounding).
* DL 187/2015 art. 12: annex I is not part of this batch; its amounts are a parameter (ascending list). The
  "nível remuneratório imediatamente seguinte" is modelled as the first annex position whose amount exceeds the
  current base pay (the TRU levels are not in the batch).
* DL 37-A/2024 art. 3 n.º 2 a): "iniciados até à sua entrada em vigor" is read inclusively (≤ 2024-06-04).
* DL 229/2012 art. 15 n.º 1: "devendo a maioria ter relevante experiência empresarial" is ambiguous as to the base
  (the 5 executive members or the whole board of up to 8); both readings are encoded and `majority_readings_differ`
  shows a board that satisfies one and not the other.
* Facts left to judgment (merit of a project, "relevante experiência", budget availability of the IHRU, the cases of
  Lei 83/2019 art. 37 n.º 3, whether a fact "indicie" an infraction) are `Bool` inputs.

## Notes (not findings)
* DL 41/2024 art. 6 n.º 4 rounds the MGF/SP score to the hundredth, while art. 7 n.º 1 requires ≥ 10 "sem
  arredondamentos": a raw 9,995 rounds to 10,00 but is not recruited. The text resolves this explicitly
  (`threshold_readings_differ`); it is a deliberate rule, not a finding.
* DL 229/2012 art. 5 a): the investment value threshold is "igual ou superior" (≥ 25 M€) but the turnover and budget
  thresholds are "superior" (> 75 M€, > 40 M€): `turnover_cliff`. A drafting choice.
* DL 187/2015 art. 12 n.º 2: nobody is ever placed in the 1.ª posição of annex I in the transition
  (`never_first_position`): below it one goes to the 2.ª, at or above it the next level is higher.
* DL 25/2019 art. 4 n.º 1 (art. 104 Lei 12-A/2008) and n.º 3 (level equal to the 2017-12-31 base pay) are reconciled by
  "Sem prejuízo do disposto nos números seguintes": n.º 3 prevails.
* DL 89/2021 art. 7 n.º 1 (IHRU only if municipalities and regions did not exercise) agrees with the ranking of art. 6
  n.º 2 (`state_wins_only_if_others_silent`).
* DL 15/2021 expired on 2026-06-30, before the DB snapshot (`expired_at_snapshot`).

## Findings
None.

## Left out
Lists of contents of the request (DL 286/2009 art. 4 n.º 2 a)–f) are kept as a count of present elements), the
competences of the conselho fiscal and ROC other than n.º 2 h) (DL 229/2012 art. 20), the content of AICEP's object
d)–g), the IMPIC/AT/TCRS competences and enforcement procedure of DL 89/2021 art. 10 n.º 4, 5, 7–10, and the
publication duties of DL 41/2024 art. 6 n.º 2.
-/

namespace Law.Acts.Varios.P1982

open Law

/-- Calendar day numbers. -/
def dn (d : Date) : Nat := d.toDays

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Same calendar label `k` months later (day not clamped). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  let t := d.m - 1 + k
  ⟨d.y + t / 12, t % 12 + 1, d.d⟩

/-- A coima frame (minimum, maximum) in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-! ## DL 263/2009 -/

/-- Publication date of DL 263/2009 (DR n.º 188/2009, 2009-09-28). -/
def pub263 : Date := ⟨2009, 9, 28⟩

/-- Source: DL 263/2009 [corpo] art. 27 (vigor 1900-01-01). "entra em vigor 90 dias após a data da sua
publicação": publication date plus 90 calendar days. -/
def entry263 : Date := pub263.addDays 90

theorem entry263_date : entry263 = ⟨2009, 12, 27⟩ := by decide +kernel

/-! ## DL 286/2009 -/

/-- Outcome of a legal-protection request of a firefighter. -/
inductive Outcome286 | admitted | pendingCompletion | withdrawn
  deriving DecidableEq, Repr

/-- Source: DL 286/2009 [corpo] art. 4 n.º 2 e 3 (vigor 2012-08-30). The request must carry the six elements a) to f)
of n.º 2; if any is missing the applicant is notified and has eight days after notification to add it, after which
the request is deemed withdrawn ("considera-se haver desistência do pedido"). `present` counts the elements of n.º 2
present at the time of `today`; days are day numbers. -/
def outcome286 (present : Nat) (notifiedDay : Option Nat) (today : Nat) : Outcome286 :=
  if 6 ≤ present then .admitted
  else match notifiedDay with
    | none => .pendingCompletion
    | some n => if today ≤ n + 8 then .pendingCompletion else .withdrawn

/-- Source: DL 286/2009 [corpo] art. 4 n.º 4 (vigor 2012-08-30). The expenses of the protection granted are borne by
the ANPC (the firefighter pays nothing). -/
def payer286 : String := "ANPC"

/-- A complete request is never deemed withdrawn, whatever the dates. -/
theorem complete_never_withdrawn (n : Option Nat) (t : Nat) : outcome286 6 n t ≠ .withdrawn := by
  simp [outcome286]

/-! ## DL 21/2012 -/

/-- A holder of a 2nd-grade senior management post (cargo de direção superior de 2.º grau). -/
structure Director2 where
  diplomaticCareer : Bool
  /-- category not lower than conselheiro de embaixada -/
  atLeastConselheiro : Bool
  yearsInCategory : Nat
  deriving DecidableEq, Repr

/-- Source: DL 21/2012 [corpo] art. 11 (vigor 1900-01-01). A holder qualifies as the diplomatic designee: diplomatic
career, category not below conselheiro de embaixada, at least six years in the category. -/
def diplomaticDesignee (h : Director2) : Bool :=
  h.diplomaticCareer && h.atLeastConselheiro && 6 ≤ h.yearsInCategory

/-- Source: DL 21/2012 [corpo] art. 11 (vigor 1900-01-01). "Pelo menos um dos titulares ... é designado de entre
funcionários da carreira diplomática": the set of 2nd-grade holders complies iff one of them qualifies. -/
def directorsComply (hs : List Director2) : Bool := hs.any diplomaticDesignee

/-- Source: DL 21/2012 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The permanent fundo de maneio for cooperation
expenses must be "nunca inferior a 15 %" of those expenses. -/
def fundoManeioLawful (fund coopExpenses : Cents) : Bool := 15 * coopExpenses ≤ 100 * fund

/-! ## DL 229/2012 (AICEP statutes) -/

/-- Kind of investor in AICEP art. 5 a). -/
inductive Investor | company | nonBusiness | other
  deriving DecidableEq, Repr

/-- Source: DL 229/2012 [anexo] art. 5 a) (vigor 2015-10-13). AICEP promotes and follows investment projects of
value ≥ 25 M€, or below that by a company with consolidated annual turnover > 75 M€ or a non-business entity with
annual budget > 40 M€ (amounts in cents; turnover/budget is the investor's figure). -/
def aicepLargeProject (value : Cents) (kind : Investor) (turnoverOrBudget : Cents) : Bool :=
  2500000000 ≤ value ||
  (kind == .company && 7500000000 < turnoverOrBudget) ||
  (kind == .nonBusiness && 4000000000 < turnoverOrBudget)

/-- AICEP's role in an investment project under art. 5 a)–c). -/
inductive AicepRole | promoteAndFollow | receptionOnly | none
  deriving DecidableEq, Repr

/-- Source: DL 229/2012 [anexo] art. 5 a) b) c) (vigor 2015-10-13). a) large projects: promotion and follow-up; b)
other projects with merit, only with the prior agreement of IAPMEI, Turismo de Portugal or another competent entity;
c) other foreign direct investment: reception only. Merit and agreement are inputs. -/
def aicepRole (value : Cents) (kind : Investor) (tb : Cents) (merit priorAgreement fdi : Bool) : AicepRole :=
  if aicepLargeProject value kind tb then .promoteAndFollow
  else if merit && priorAgreement then .promoteAndFollow
  else if fdi then .receptionOnly
  else .none

/-- Exactly 75 M€ of turnover does not qualify, one cent more does (strict "superior"), unlike the value threshold. -/
theorem turnover_cliff :
    aicepLargeProject 0 .company 7500000000 = false ∧ aicepLargeProject 0 .company 7500000001 = true ∧
    aicepLargeProject 2500000000 .other 0 = true := by decide

/-- AICEP board composition. -/
structure AicepBoard where
  president : Nat           -- 0 or 1
  execVogais : Nat
  nonExecVogais : Nat
  /-- members with relevant business experience among the executive commission (president + executive vogais) -/
  expExec : Nat
  /-- members with relevant business experience on the whole board -/
  expAll : Nat
  nonExecPaid : Bool
  deriving DecidableEq, Repr

/-- Source: DL 229/2012 [anexo] art. 15 n.º 1 a 3 (vigor 1900-01-01). President and four executive vogais, up to
three non-executive vogais, who are unpaid. The majority clause is a separate predicate (two readings). -/
def boardStructureValid (b : AicepBoard) : Bool :=
  b.president == 1 && b.execVogais == 4 && b.nonExecVogais ≤ 3 && (b.nonExecVogais == 0 || !b.nonExecPaid)

/-- Source: DL 229/2012 [anexo] art. 15 n.º 1 (vigor 1900-01-01). "devendo a maioria ter relevante experiência
empresarial", reading A: a majority of the executive commission (5 members). -/
def majorityExecReading (b : AicepBoard) : Bool := 2 * b.expExec > b.president + b.execVogais

/-- Source: DL 229/2012 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Reading B: a majority of the whole board. -/
def majorityBoardReading (b : AicepBoard) : Bool :=
  2 * b.expAll > b.president + b.execVogais + b.nonExecVogais

/-- With three non-executive vogais without business experience, three experienced executives satisfy reading A but
not reading B. -/
theorem majority_readings_differ :
    let b : AicepBoard := ⟨1, 4, 3, 3, 3, false⟩
    boardStructureValid b = true ∧ majorityExecReading b = true ∧ majorityBoardReading b = false := by decide

/-- The supervisory body of AICEP. -/
structure Fiscal where
  presidents : Nat
  vogaisEfetivos : Nat
  suplentes : Nat
  rocIsMember : Bool
  rocCmvmRegistered : Bool
  deriving DecidableEq, Repr

/-- Source: DL 229/2012 [anexo] art. 19 n.º 1 (vigor 2020-09-26). Conselho fiscal of a president, two effective
vogais and one substitute, plus a ROC/SROC who is not a member of it and is chosen from CMVM-registered auditors. -/
def fiscalValid (f : Fiscal) : Bool :=
  f.presidents == 1 && f.vogaisEfetivos == 2 && f.suplentes == 1 && !f.rocIsMember && f.rocCmvmRegistered

/-- Source: DL 229/2012 [anexo] art. 19 n.º 2 a 4 (vigor 2020-09-26). Members of the conselho fiscal and the ROC
serve three-year terms (renewable); when the term ends they stay in office until their substitutes are designated.
In office on `d` iff appointed and either within the term or no substitute designated yet. -/
def fiscalInOffice (appointed d : Date) (substituteDesignated : Option Date) : Bool :=
  decide (appointed ≤ d) &&
  (decide (d < plusYears appointed 3) ||
   match substituteDesignated with
   | none => true
   | some s => decide (d < s))

/-- Source: DL 229/2012 [anexo] art. 20 n.º 2 h) (vigor 2020-09-26). A prior opinion of the conselho fiscal is needed
for financing operations or acts creating obligations above 5 % of net assets, unless approved in the plan of
activities and budget. -/
def priorOpinionRequired (obligations netAssets : Cents) (inPlan : Bool) : Bool :=
  decide (100 * obligations > 5 * netAssets) && !inPlan

/-! ## DL 187/2015 (INE statisticians) -/

/-- Source: DL 187/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The specific course lasts at least six months
and has a theoretical and a practical phase. -/
def courseValid (months : Nat) (theory practice : Bool) : Bool := 6 ≤ months && theory && practice

/-- Source: DL 187/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Ingress in the career depends on approval in the
specific course, held during the probation period. -/
def ingress187 (months : Nat) (theory practice approved duringProbation : Bool) : Bool :=
  courseValid months theory practice && approved && duringProbation

/-- Source: DL 187/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The portaria regulating the course is due within
60 days from the entry into force of the decree-law (entry date as input). -/
def portaria187Due (entry : Date) : Date := entry.addDays 60

/-- Source: DL 187/2015 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). Workers recruited by competition must stay
three years at INE from the end, with approval, of the course; leaving earlier obliges them to pay INE the training
costs imputable to them. Returns the indemnity in cents. -/
def indemnity187 (courseApproved leaving : Date) (trainingCosts : Cents) : Cents :=
  if leaving < plusYears courseApproved 3 then trainingCosts else 0

/-- Career after the transition of art. 11. -/
inductive Career187 | especialistaEstatistica | tecnicoSuperiorGeral | unchanged
  deriving DecidableEq, Repr

/-- Source: DL 187/2015 [decreto] art. 11 n.º 1 a 3 (vigor 1900-01-01). INE staff in the técnico superior
qualification group or in the general técnico superior career transit automatically, unless they oppose within the
30 days following the entry into force, in which case they stay in or move to the general técnico superior career.
`opposedDay` is the day number of the opposition, `entryDay` that of the entry into force. -/
def transition187 (inMapa inGroup : Bool) (entryDay : Nat) (opposedDay : Option Nat) : Career187 :=
  if !(inMapa && inGroup) then .unchanged
  else match opposedDay with
    | some o => if o ≤ entryDay + 30 then .tecnicoSuperiorGeral else .especialistaEstatistica
    | none => .especialistaEstatistica

/-- Source: DL 187/2015 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Base pay for repositioning: INE salary table
value plus diuturnidades. -/
def basePay187 (tableValue diuturnidades : Cents) : Cents := tableValue + diuturnidades

/-- Index (from `i`) of the first annex amount strictly above `s`. -/
def firstAbove (s : Cents) : List Cents → Nat → Option Nat
  | [], _ => none
  | p :: ps, i => if s < p then some i else firstAbove s ps (i + 1)

theorem firstAbove_ge (s : Cents) : ∀ (l : List Cents) (i j : Nat), firstAbove s l i = some j → i ≤ j
  | [], _, _, h => by simp [firstAbove] at h
  | p :: ps, i, j, h => by
    unfold firstAbove at h
    split at h
    · cases h; omega
    · have := firstAbove_ge s ps (i + 1) j h; omega

/-- Source: DL 187/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Target position (0-based index into annex I,
`annex` ascending): the position of the next level above the base pay, or the 2.ª posição if the base pay is below
the 1.ª posição. -/
def target187 (annex : List Cents) (s : Cents) : Option Nat :=
  match annex with
  | [] => none
  | p :: _ => if s < p then some 1 else firstAbove s annex 0

/-- Source: DL 187/2015 [decreto] art. 12 n.º 2 e 3 (vigor 1900-01-01). If the repositioning yields an increase
below 52 €, the worker goes one position further, if it exists. -/
def reposition187 (annex : List Cents) (s : Cents) : Option Nat :=
  match target187 annex s with
  | none => none
  | some t =>
    match annex[t]? with
    | none => none
    | some a => if a - s < 5200 ∧ t + 1 < annex.length then some (t + 1) else some t

/-- No worker is ever placed in the 1.ª posição of annex I by the transition. -/
theorem never_first_position (annex : List Cents) (s : Cents) : reposition187 annex s ≠ some 0 := by
  have ht : ∀ t, target187 annex s = some t → 1 ≤ t := by
    intro t h
    unfold target187 at h
    split at h
    · simp at h
    · rename_i p ps
      split at h
      · cases h; omega
      · unfold firstAbove at h
        rw [if_neg (by assumption)] at h
        exact firstAbove_ge s ps 1 t h
  unfold reposition187
  split
  · simp
  · rename_i t h
    have := ht t h
    split
    · simp
    · split <;> simp <;> omega

/-! ## DL 25/2019 -/

/-- Source: DL 25/2019 [decreto] art. 4 n.º 2 (vigor 2022-01-01). Share (percent) of the pay increase due on date `d`
when the base pay is below the first position of the new category: 50 % from 2019-01-01 to 2019-06-30, 75 % from
2019-07-01 to 2019-08-31, 100 % from 2019-09-01; nothing is stated before 2019. -/
def phasedPct (d : Date) : Option Nat :=
  if d.key < 20190101 then none
  else if d.key ≤ 20190630 then some 50
  else if d.key ≤ 20190831 then some 75
  else some 100

/-- The phasing never decreases over time. -/
theorem phasedPct_mono (d e : Date) (h : d ≤ e) (p q : Nat) (hp : phasedPct d = some p) (hq : phasedPct e = some q) :
    p ≤ q := by
  have hk : d.key ≤ e.key := h
  unfold phasedPct at hp hq
  repeat' split at hp
  all_goals repeat' split at hq
  all_goals (cases hp <;> cases hq <;> omega)

/-- Source: DL 25/2019 [decreto] art. 4 n.º 3 (vigor 2022-01-01). Repositioning at the level whose amount equals the
base pay of 2017-12-31 (`levels` = amounts of the career's levels; `none` if no level matches). -/
def reposition25 (levels : List Cents) (base2017 : Cents) : Option Nat := levels.findIdx? (· == base2017)

/-! ## DL 15/2021 -/

/-- Source: DL 15/2021 [corpo] art. 10 n.º 1 e 2 (vigor 2023-01-21). In force from the day after publication
(2021-02-23, so 2021-02-24) until 2026-06-30; from 2023-01-01 it applies only to PRR interventions. -/
def applies15 (d : Date) (prr : Bool) : Bool :=
  decide (20210224 ≤ d.key) && decide (d.key ≤ 20260630) && (decide (d.key < 20230101) || prr)

theorem expired_at_snapshot (prr : Bool) : applies15 snapshot prr = false := by
  cases prr <;> decide

/-! ## DL 89/2021 -/

/-- Holders of preference rights relevant to DL 89/2021 art. 6. -/
inductive Holder | tenant | cooperative | municipality | region | state
  deriving DecidableEq, Repr

/-- Source: DL 89/2021 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Rank (lower prevails): tenants and housing
cooperatives prevail ("sem prejuízo da prevalência"), then a) municipalities, b) autonomous regions, c) State. -/
def rank : Holder → Nat
  | .tenant => 0 | .cooperative => 0 | .municipality => 1 | .region => 2 | .state => 3

/-- Source: DL 89/2021 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Public preference on onerous sale of housing in a
zone of urban pressure (a) or in territories identified in the National Housing Programme (b). -/
def publicPreference (pressureZone pnhTerritory : Bool) : Bool := pressureZone || pnhTerritory

/-- Source: DL 89/2021 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Single period of 10 days (also art. 6 n.º 3) from
the notice `start`; an exercise is timely iff on or before day `start + 10`. -/
def timely89 (start exercised : Nat) : Bool := start ≤ exercised && exercised ≤ start + 10

/-- Best-ranked holder among those who exercised. -/
def best : List Holder → Option Holder
  | [] => none
  | h :: hs => match best hs with
    | none => some h
    | some b => if rank h ≤ rank b then some h else some b

/-- Source: DL 89/2021 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Among timely exercises the best-ranked
prevails; the IHRU (State) may prefer only if neither municipalities nor regions exercised, within its budget and in
the qualifying areas (inputs). -/
def winner89 (exercised : List Holder) (ihruQualifies : Bool) : Option Holder :=
  best (exercised.filter fun h => h != .state || (ihruQualifies && !exercised.contains .municipality
    && !exercised.contains .region))

theorem best_mem : ∀ (l : List Holder) (w : Holder), best l = some w → w ∈ l
  | [], _, h => by simp [best] at h
  | x :: xs, w, h => by
    unfold best at h
    split at h
    · cases h; simp
    · rename_i b hb
      split at h
      · cases h; simp
      · cases h; exact List.mem_cons_of_mem _ (best_mem xs w hb)

/-- The State wins only when no municipality and no region exercised: art. 7 n.º 1 agrees with art. 6 n.º 2. -/
theorem state_wins_only_if_others_silent (l : List Holder) (q : Bool) (h : winner89 l q = some .state) :
    l.contains .municipality = false ∧ l.contains .region = false := by
  have hm := best_mem _ _ h
  simp [List.mem_filter] at hm
  obtain ⟨_, h2⟩ := hm
  simp_all

/-- Source: DL 89/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The IHRU must report facts indicating infractions
whose assessment is not its own competence. -/
def ihruMustReport (indicatesInfraction ownCompetence : Bool) : Bool := indicatesInfraction && !ownCompetence

/-- Source: DL 89/2021 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The portaria on rental inspection is due within 30
days of publication (2021-11-03). -/
def portaria89Due : Date := (⟨2021, 11, 3⟩ : Date).addDays 30

theorem portaria89Due_date : portaria89Due = ⟨2021, 12, 3⟩ := by decide +kernel

/-- Source: DL 89/2021 [corpo] art. 10 n.º 1 e 2 (vigor 1900-01-01). An advert for a housing lease by a mediation
company is unlawful without the licence/authorisation number, typology and useful area; the advertiser must not
publish or must withdraw it. Returns which party is in breach (mediator, advertiser). -/
def advertBreach (isMediationAdvert hasLicence hasTypology hasArea publishedOrKept : Bool) : Bool × Bool :=
  let missing := isMediationAdvert && !(hasLicence && hasTypology && hasArea)
  (missing, missing && publishedOrKept)

/-- Source: DL 89/2021 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Coima: 250 € to 3 740 € for natural persons,
2 500 € to 44 890 € for legal persons, for either breach a) or b). -/
def frame89 (legalPerson : Bool) : Frame :=
  if legalPerson then ⟨250000, 4489000⟩ else ⟨25000, 374000⟩

/-- Beneficiaries of the proceeds of DL 89/2021 coimas. -/
inductive Benef89 | estado | impic | ihru
  deriving DecidableEq, Repr

/-- Source: DL 89/2021 [corpo] art. 10 n.º 6 (vigor 1900-01-01). Proceeds: 60 % State, 30 % IMPIC, 10 % IHRU. -/
def pct89 : Benef89 → Nat
  | .estado => 60 | .impic => 30 | .ihru => 10

theorem pct89_total : pct89 .estado + pct89 .impic + pct89 .ihru = 100 := by decide

/-- The legal-person frame is exactly ten times the natural-person minimum and about twelve times the maximum;
the frames overlap (2 500 € ≤ 3 740 €). -/
theorem frames89_overlap : (frame89 true).lo ≤ (frame89 false).hi ∧ (frame89 true).lo = 10 * (frame89 false).lo := by
  decide

/-! ## DL 37-A/2024 -/

/-- Source: DL 37-A/2024 [corpo] art. 3 n.º 1 (vigor 2025-10-23). Entry into force the day after publication
(2024-06-03). -/
def entry37A : Date := (⟨2024, 6, 3⟩ : Date).addDays 1

/-- Source: DL 37-A/2024 [corpo] art. 3 n.º 2 e 3 (vigor 2025-10-23). The decree-law does not apply a) to residence
procedures started until its entry into force, nor b) to persons proven to be registered with social security and
contributing before it (towards the 12 months of Lei 23/2007 art. 88 n.º 6, old wording), whose requests must be filed
by 2025-12-31 on pain of lapse. True iff the old regime still governs the request. -/
def oldRegime37A (procedureStart : Date) (registeredBefore : Bool) (filed : Date) : Bool :=
  decide (procedureStart ≤ entry37A) ||
  (registeredBefore && decide (filed ≤ ⟨2025, 12, 31⟩))

theorem entry37A_date : entry37A = ⟨2024, 6, 4⟩ := by decide +kernel

/-- After 2025-12-31 the exemption b) is lost: a request started then falls under the new regime. -/
theorem lapse_after_2025 (r : Bool) : oldRegime37A ⟨2026, 1, 2⟩ r ⟨2026, 1, 2⟩ = false := by
  cases r <;> decide +kernel

/-! ## DL 41/2024 (SNS doctors) -/

/-- Kind of entity recruiting under DL 41/2024. -/
inductive Entity41 | snsEstablishment | instituto | direcaoGeral | forcasArmadas | hospitalFA
  deriving DecidableEq, Repr

/-- Competent body to open the competition. -/
inductive Organ41 | orgaoMaximoGestao | conselhoDiretivo | diretorGeral | cemgfa | acss
  deriving DecidableEq, Repr

/-- Source: DL 41/2024 [corpo] art. 5 n.º 3 e 4 (vigor 2024-12-24). Competence to open the competition: per entity
type (n.º 3 a)–d)), except that for medicina geral e familiar and saúde pública it is the ACSS conselho diretivo,
save for the Hospital das Forças Armadas (falls under the CEMGFA). -/
def organ41 (e : Entity41) (mgfOrSp : Bool) : Organ41 :=
  if mgfOrSp && e != .hospitalFA then .acss
  else match e with
    | .snsEstablishment => .orgaoMaximoGestao
    | .instituto => .conselhoDiretivo
    | .direcaoGeral => .diretorGeral
    | .forcasArmadas | .hospitalFA => .cemgfa

/-- Source: DL 41/2024 [corpo] art. 5 n.º 5 (vigor 2024-12-24). The competition opens at most 30 days after the
homologation and posting of the final internship list (day numbers). -/
def openingTimely (listPosted opened : Nat) : Bool := listPosted ≤ opened && opened ≤ listPosted + 30

/-- Source: DL 41/2024 [corpo] art. 6 n.º 4 (vigor 2024-12-24). MGF/SP score, exact, in ten-thousandths of a valor:
60 % internship grade plus 40 % curricular assessment (inputs in thousandths). -/
def rawScore (internato curricular : Nat) : Nat := 6 * internato + 4 * curricular

/-- Source: DL 41/2024 [corpo] art. 6 n.º 4 (vigor 2024-12-24). "arredondada à centésima": hundredths of a valor,
rounded half up. -/
def roundedScore (internato curricular : Nat) : Nat := (rawScore internato curricular + 50) / 100

/-- Source: DL 41/2024 [corpo] art. 6 n.º 6 (vigor 2024-12-24). When a candidate's internship grade is not
quantitative, use the lowest final internship grade among the candidates (0 if none is quantitative, not stated). -/
def effectiveInternato (own : Option Nat) (others : List (Option Nat)) : Nat :=
  match own with
  | some g => g
  | none => (others.filterMap id).foldl min ((others.filterMap id).headD 0)

/-- A candidate in a DL 41/2024 competition. -/
structure Cand41 where
  score : Nat               -- final classification
  discussion : Nat          -- grade of the curricular discussion of the internship (n.º 5 a))
  lottery : Nat             -- lower number drawn first (n.º 5 b))
  internedHere : Bool       -- completed the internship at the opening establishment (n.º 3)
  deriving DecidableEq, Repr

/-- Source: DL 41/2024 [corpo] art. 6 n.º 3 e 5 (vigor 2024-12-24). `a` ranks before `b`: higher score; on ties,
for MGF/SP the discussion grade then the public lottery; otherwise those who interned at the establishment. -/
def ranksBefore (mgfOrSp : Bool) (a b : Cand41) : Bool :=
  if a.score ≠ b.score then a.score > b.score
  else if mgfOrSp then
    (if a.discussion ≠ b.discussion then a.discussion > b.discussion else a.lottery < b.lottery)
  else a.internedHere && !b.internedHere

/-- Source: DL 41/2024 [corpo] art. 7 n.º 1 (vigor 2024-12-24). Only candidates with final classification ≥ 10
valores "sem arredondamentos" may be recruited: tested on the exact score. -/
def recruitable (internato curricular : Nat) : Bool := 100000 ≤ rawScore internato curricular

/-- A raw 9,995 (both components 9,995) rounds to 10,00 but is not recruitable. -/
theorem threshold_readings_differ :
    roundedScore 9995 9995 = 1000 ∧ recruitable 9995 9995 = false := by decide

/-- Source: DL 41/2024 [corpo] art. 7 n.º 3 (vigor 2024-12-24). The option period for MGF/SP posts is not shorter
than three nor longer than five working days. -/
def optionPeriodValid (wd : Nat) : Bool := 3 ≤ wd && wd ≤ 5

/-- Source: DL 41/2024 [corpo] art. 7 n.º 6 (vigor 2024-12-24). The contract is signed at most 10 working days after
notification of the final list, or for MGF/SP after the option (`wday` = working-day predicate on day numbers). -/
def contractDeadline (wday : Nat → Bool) (trigger : Nat) : Nat := Law.Prazos.addC wday trigger 10

/-- Source: DL 41/2024 [corpo] art. 7 n.º 1 e 5 (vigor 2024-12-24). Recruitment allowed iff the exact score is ≥ 10
and none of the exclusions a)–d) applies (bad documents, late documents, imputable no-show, requirements unmet). -/
def mayRecruit (internato curricular : Nat) (badDocs lateDocs noShowImputable reqUnmet : Bool) : Bool :=
  recruitable internato curricular && !badDocs && !lateDocs && !noShowImputable && !reqUnmet

/-- Pay position of a recruited doctor. -/
inductive Position41 | assistente1 | assistenteGraduado1
  deriving DecidableEq, Repr

/-- Source: DL 41/2024 [corpo] art. 7 n.º 7 e 8 (vigor 2024-12-24). First position of assistente, except a holder
of the grade of consultor whose link to the SNS/State ended at least three months before the opening: first position
of assistente graduado. -/
def position41 (consultor : Bool) (linkEnded : Option Date) (opening : Date) : Position41 :=
  match linkEnded with
  | some e => if consultor && plusMonths e 3 ≤ opening then .assistenteGraduado1 else .assistente1
  | none => .assistente1

/-- Source: DL 41/2024 [corpo] art. 7 n.º 9 e 10 (vigor 2024-12-24). Posts left unchosen in SNS entities may be
filled by hiring doctors without SNS link, if authorised, within the art. 4 n.º 1 limits and budgeted; the
authorisation lapses on publication of the next season's despacho (`d` before `nextDespacho`). -/
def extraHiringAllowed (unfilled authorised withinLimits budgeted : Bool) (d : Date) (nextDespacho : Option Date) :
    Bool :=
  unfilled && authorised && withinLimits && budgeted &&
  match nextDespacho with
  | none => true
  | some n => decide (d < n)

end Law.Acts.Varios.P1982
