import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 77/2015 — Regulamento do Fundo Florestal Permanente (anexo), batch 007

## Articles formalized (all [anexo])
6 (eligible actions by axis; 20 % cap for the FEADER national counterpart; 10 % cap for the art. 5 n.º 2 despacho),
8-A (management / technical / administrative expenses ≤ 5 %), 9 (CAAC opinion within 10 days; the rest is
internal or revoked), 9-A (fiscal único: ROC / SROC on the Ordem list, 5-year mandate renewable once, holdover),
18 (beneficiary obligations; 10-year document retention after final payment), 19 (application periods ≥ 5 dias
úteis), 20 (content of the call; ≥ 2 days' notice), 22 (decision within 60 days of the closing date, three outcomes,
notification within 5 days), 23 (signed acceptance within 10 days of notification, else caducidade unless justified),
24 (one-year execution from receipt of the acceptance, longer / multi-year only if the call says so, later years
subject to budget), 25 (≤ 4 payment requests besides the advance, accepted payment means, last instalment ≥ 5 %,
final payment gated by the final report, forfait exemption, tax / social security regularity), 26 (one advance
≤ 50 %, guarantee of 100 % or public-entity declaration or exceptional waiver, restitution), 29 (exceptional
extension ≤ 1 year), 32 (restitution within 30 days of notification, then late interest), 38 (default 10-day
period for interessados; CPA counting).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); caps are checked exactly (`amount · 100000 ≤ budget · r`).
* Day periods (art. 9 c), 19, 22, 23, 32, 38) are counted with `Law.Prazos.cpaEnd` / `Cal.biz`, as art. 38 n.º 2
  sends counting to the CPA; days are `Date.toDays` numbers and the calendar `C` is a parameter. Art. 20 n.º 3
  ("antecedência mínima de dois dias") is a backward notice period; it is encoded in calendar days and the CPA
  reading would only lengthen it.
* Year periods (art. 9-A, 18 f), 24, 29) use calendar anniversaries (`Law.Prazos.addMonths` with 12·k months).
* Art. 25 n.º 5 "proporcional à realização": the payment requests must not exceed the approved support in total
  (natural reading); proportionality itself is an input.
* Art. 38 n.º 1: an express provision prevails over an ICNF-fixed period, which prevails over the 10-day default
  (the text gives both as displacing the default; their mutual order is our reading).
* Judgments ("casos excecionais, devidamente fundamentados", "motivo devidamente justificado", "manifesto interesse
  público", "garantia idónea", regularity before Segurança Social / AT) are Bool inputs.
* Late interest (art. 32 n.º 3, by reference to DL 16/2013 art. 2, not read here) is a parameter function.

## Theorems
* `earmarked_le_35`: the three caps (art. 6 n.ºs 2–3, art. 8-A n.º 2) together take at most 35 % of the budget
  when the budgets coincide, so they are jointly satisfiable.
* `final_report_withholds_5pct`: outside the forfait regime, at least 5 % of the approved support can only be
  paid in the last request, which art. 25 n.º 6 ties to the approval of the final report.
* `forfait_no_floor`: the forfait regime (n.º 7) is genuinely exempt from the 5 % floor.
* `extension_makes_multiyear`: art. 29 lets an execution run up to two years even when the call did not provide
  for multi-year execution (art. 24 n.º 2). Read as the special rule for exceptional cases, not a finding.
* `fiscal_tenure_le_10y` / `fiscal_holdover_unbounded`: the designated tenure is at most two 5-year mandates, but
  n.º 5 holdover keeps the fiscal único in office until replaced, with no time limit.
* `advance_guarantee_cases`: the guarantee is 100 % of the advance unless a public-law entity (declaration) or
  an exceptional despacho (no guarantee).

## Notes (not findings)
* Art. 32 n.º 1 says "sem prejuízo do disposto na alínea g) do artigo 9.º", but art. 9 g) is revoked in the DB
  text: a dead cross-reference that removes nothing from art. 32.
* Art. 9-A n.º 3 d) names the "membro do Governo responsável pela área do ambiente", while n.º 2 and n.º 3 c)
  name the member for "florestas"; modelled as written (a requester flag); likely a drafting slip.
* Art. 25 n.º 8 sends payments to the "conta bancária específica" of art. 18 d), which only requires a "conta
  bancária única, ainda que não exclusiva": wording mismatch, same account.
* Art. 23 n.º 3 (10 days) coincides with the art. 38 n.º 1 default.
* Art. 18 i) ends with a stray closing quote «»», DB artefact of the amending text.

## Findings
None.

## Left out
Content of the eligible actions beyond their classification (art. 6 n.º 1), the content lists of the call and of
the decision (art. 20 n.º 1, art. 22 n.º 1) beyond the fields used elsewhere, art. 9 a) (internal regulation),
art. 9-A n.ºs 3–4 duties (only the requester rule of n.º 3 d) is encoded), art. 32 n.º 1 (competence), and the
cross-referenced art. 5, 10 and DL 16/2013 (not read).
-/

namespace Law.Acts.Portaria_77_2015.P007

open Law Law.Prazos

/-! ## Art. 6 — eligible actions and earmarking caps -/

inductive Axis
  | sensibilizacao | defesaFloresta | investimentoGestao | funcoesEcologicas | investigacao
  deriving DecidableEq, Repr

inductive Action
  | campanhas                                         -- a)
  | sapadores | gabinetesTecnicos | outrasIncendios
  | fitossanidade | outrasBioticos                    -- b) i)–v)
  | zif | inventarioZif | emparcelamento | sistemasGestao
  | contrapartidaFeader | segurosFlorestais | entidadesGestao   -- c) i)–vii)
  | arboretos | arvoredoClassificado | recursosCinegeticos     -- d) i)–iii)
  | centrosCompetencia | centrosDocumentacao | conhecimento     -- e) i)–iii)
  deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 1 (vigor 2018-01-06). Each eligible action and the axis it
belongs to; an action is eligible only within its own axis. -/
def Action.axis : Action → Axis
  | .campanhas => .sensibilizacao
  | .sapadores | .gabinetesTecnicos | .outrasIncendios | .fitossanidade | .outrasBioticos => .defesaFloresta
  | .zif | .inventarioZif | .emparcelamento | .sistemasGestao | .contrapartidaFeader
  | .segurosFlorestais | .entidadesGestao => .investimentoGestao
  | .arboretos | .arvoredoClassificado | .recursosCinegeticos => .funcoesEcologicas
  | .centrosCompetencia | .centrosDocumentacao | .conhecimento => .investigacao

/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 1 (vigor 2018-01-06). Eligibility of a support for action `a`
filed under axis `x`. -/
def eligible (x : Axis) (a : Action) : Bool := a.axis == x

/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 2 (vigor 2018-01-06). 20 % ceiling (milli-percent). -/
def feaderCap : Rate := 20000

/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 2 (vigor 2018-01-06). Annual amount for the FEADER national
counterpart (c) v)) set by despacho may not exceed 20 % of the Fund's budget for the same period. -/
def feaderOk (amount budget : Cents) : Prop := amount * 100000 ≤ budget * feaderCap

/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 3 (vigor 2018-01-06). The allocation of the art. 5 n.º 2
despacho may not exceed globally 10 % of the budget approved for the year. -/
def despachoCap : Rate := 10000
/-- Source: Portaria 77/2015 [anexo] art. 6 n.º 3 (vigor 2018-01-06). -/
def despachoOk (amount budget : Cents) : Prop := amount * 100000 ≤ budget * despachoCap

/-! ## Art. 8-A — management expenses -/

/-- Source: Portaria 77/2015 [anexo] art. 8-A n.º 2 (vigor 2018-01-06). Management, technical and
administrative support expenses ≤ 5 % of the budget approved for the year. -/
def mgmtCap : Rate := 5000
/-- Source: Portaria 77/2015 [anexo] art. 8-A n.ºs 1–2 (vigor 2018-01-06). -/
def mgmtOk (amount budget : Cents) : Prop := amount * 100000 ≤ budget * mgmtCap

theorem earmarked_le_35 (f d m b : Cents) (hf : feaderOk f b) (hd : despachoOk d b) (hm : mgmtOk m b) :
    (f + d + m) * 100000 ≤ b * 35000 := by
  unfold feaderOk despachoOk mgmtOk feaderCap despachoCap mgmtCap Cents Rate at *; omega

/-! ## Art. 9 — CAAC opinion -/

/-- Source: Portaria 77/2015 [anexo] art. 9 c) (vigor 2018-01-06). The CAAC's technical opinion on
applications filed by the ICNF is due within 10 days of `filed` (counted per art. 38 n.º 2). -/
def caacOpinionDue (C : Cal) (filed : Nat) : Nat := cpaEnd C false filed 10

/-! ## Art. 9-A — fiscal único -/

inductive AuditorKind | roc | sroc | other deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 9-A n.º 1 (vigor 2018-01-06). Must be a ROC or SROC registered on
the list of the Ordem dos Revisores Oficiais de Contas. -/
def fiscalQualified (k : AuditorKind) (onOrdemList : Bool) : Bool := k != .other && onOrdemList

/-- Source: Portaria 77/2015 [anexo] art. 9-A n.º 2 (vigor 2018-01-06). Five-year mandate, renewable once:
the `n`-th mandate (1-based) is allowed iff `n ≤ 2`; designation by joint despacho finance + forests. -/
def mandateYears : Nat := 5
def mandateAllowed (n : Nat) (jointDespacho : Bool) : Bool := 1 ≤ n && n ≤ 2 && jointDespacho

/-- Source: Portaria 77/2015 [anexo] art. 9-A n.º 5 (vigor 2018-01-06). After the mandate ends the fiscal
único stays in office until effective replacement or ministerial declaration of cessation. -/
def fiscalInOffice (today mandateEnd : Date) (replaced cessationDeclared : Bool) : Bool :=
  decide (today ≤ mandateEnd) || !(replaced || cessationDeclared)

inductive Requester | ambiente | florestas | direcao | other deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 9-A n.º 3 d) (vigor 2018-01-06). Who may ask for an opinion on
other economic-financial matters: as written, the member for "ambiente" or the Fund's direction. -/
def mayRequestOpinion : Requester → Bool
  | .ambiente | .direcao => true
  | _ => false

theorem fiscal_tenure_le_10y (n : Nat) (j : Bool) (h : mandateAllowed n j = true) :
    n * mandateYears ≤ 10 := by
  simp [mandateAllowed] at h; unfold mandateYears; omega

theorem fiscal_holdover_unbounded (today mandateEnd : Date) :
    fiscalInOffice today mandateEnd false false = true := by
  simp [fiscalInOffice]

/-! ## Art. 18 — beneficiary obligations -/

structure Obligations where
  executesAsApproved : Bool   -- a)
  reportsChanges : Bool       -- b)
  compliesLaw : Bool          -- c)
  singleBankAccount : Bool    -- d)
  finalReportWithLast : Bool  -- e)
  keepsDossier : Bool         -- f)
  answersIcnf : Bool          -- g)
  acceptsControls : Bool      -- h)
  publishesResults : Bool     -- i)

/-- Source: Portaria 77/2015 [anexo] art. 18 (vigor 1900-01-01). General obligations of the beneficiary
(special conditions of the decision come on top, input `special`). -/
def Obligations.met (o : Obligations) (special : Bool) : Bool :=
  o.executesAsApproved && o.reportsChanges && o.compliesLaw && o.singleBankAccount &&
  o.finalReportWithLast && o.keepsDossier && o.answersIcnf && o.acceptsControls && o.publishesResults && special

/-- Source: Portaria 77/2015 [anexo] art. 18 f) (vigor 1900-01-01). Documentation must be kept for 10 years
after the final payment. -/
def mustKeepDossier (finalPayment today : Date) : Bool := decide (today ≤ addMonths finalPayment 120)

/-! ## Art. 19–20 — application periods and the call -/

/-- Number of business days in `[s, e]`. -/
def bizCount (C : Cal) (s e : Nat) : Nat := ((List.range (e + 1 - s)).filter (fun i => C.biz (s + i))).length

/-- Source: Portaria 77/2015 [anexo] art. 19 n.º 1 (vigor 2018-01-06). Application periods last at least
5 dias úteis. -/
def periodOk (C : Cal) (s e : Nat) : Bool := s ≤ e && 5 ≤ bizCount C s e

/-- Fields of the call (art. 20 n.º 1) that other articles rely on. -/
structure Call where
  maxPerBeneficiary : Nat     -- art. 20 n.º 1 g)
  allowsAdvance : Bool        -- art. 20 n.º 2
  longerExecutionYears : Option Nat  -- art. 24 n.º 1 "prazo superior"
  multiYear : Bool            -- art. 24 n.º 2

/-- Source: Portaria 77/2015 [anexo] art. 20 n.ºs 1 g), 2 (vigor 2018-01-06). An application is admissible
only within the call's per-beneficiary maximum (`priorFiled` already filed by the same beneficiary). -/
def withinCallMax (c : Call) (priorFiled : Nat) : Bool := priorFiled < c.maxPerBeneficiary

/-- Source: Portaria 77/2015 [anexo] art. 20 n.º 3 (vigor 2018-01-06). The call is published on the ICNF
website at least two days before the application period starts (calendar days). -/
def noticeOk (published periodStart : Nat) : Bool := published + 2 ≤ periodStart

/-! ## Art. 22–23 — decision, notification, acceptance -/

inductive Decision | favoravel | desfavoravel | condicionada deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 22 n.ºs 1–3 (vigor 1900-01-01). Decision due 60 days after the
closing date of applications; notification due 5 days after the decision. -/
def decisionDue (C : Cal) (closing : Nat) : Nat := cpaEnd C false closing 60
def notificationDue (C : Cal) (decided : Nat) : Nat := cpaEnd C false decided 5

/-- Source: Portaria 77/2015 [anexo] art. 22 n.º 2 (vigor 1900-01-01). A conditional approval binds only once
the beneficiary accepts the conditions. -/
def approved (d : Decision) (conditionsAccepted : Bool) : Bool :=
  match d with
  | .favoravel => true
  | .condicionada => conditionsAccepted
  | .desfavoravel => false

/-- Source: Portaria 77/2015 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The signed acceptance is due within
10 days of notification of the approval; otherwise the decision lapses, unless the delay is justified and
accepted by the ICNF. -/
def acceptanceDue (C : Cal) (notified : Nat) : Nat := cpaEnd C false notified 10
def decisionLapses (C : Cal) (notified : Nat) (returned : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted && match returned with
    | none => true
    | some r => acceptanceDue C notified < r

/-! ## Art. 24, 29 — execution period and extension -/

/-- Source: Portaria 77/2015 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Execution period: one year from the
ICNF's receipt of the acceptance, or the longer period set in the call. -/
def executionYears (c : Call) : Nat :=
  match c.longerExecutionYears with
  | some k => max 1 k
  | none => 1

/-- Source: Portaria 77/2015 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Funding in years after approval
requires a multi-year call and budget available for that year. -/
def laterYearFunded (c : Call) (budgetAvailable : Bool) : Bool := c.multiYear && budgetAvailable

/-- Source: Portaria 77/2015 [anexo] art. 29 (vigor 1900-01-01). In exceptional, duly reasoned cases the
execution period may be extended by at most one year (in months, `extMonths ≤ 12`). -/
def extensionOk (exceptional : Bool) (extMonths : Nat) : Bool := exceptional && extMonths ≤ 12

/-- Source: Portaria 77/2015 [anexo] art. 24 n.º 1, art. 29 (vigor 1900-01-01). End of execution. -/
def executionEnd (c : Call) (received : Date) (extMonths : Nat) : Date :=
  addMonths received (12 * executionYears c + extMonths)

theorem extension_makes_multiyear :
    let c : Call := ⟨1, false, none, false⟩
    extensionOk true 12 = true ∧ c.multiYear = false ∧
      executionEnd c ⟨2025, 3, 1⟩ 12 = ⟨2027, 3, 1⟩ := by decide

/-! ## Art. 25 — payments -/

structure Payments where
  approvedSupport : Cents
  requests : List Cents   -- non-advance payment requests, in order
  forfait : Bool

/-- Source: Portaria 77/2015 [anexo] art. 25 n.ºs 1, 5, 7 (vigor 1900-01-01). At most four requests besides
the advance; total within the approved support; outside the forfait regime the last instalment is ≥ 5 % of
the approved support. -/
def Payments.valid (p : Payments) : Prop :=
  p.requests.length ≤ 4 ∧ p.requests.sum ≤ p.approvedSupport ∧
  (p.forfait = false → ∃ l, p.requests.getLast? = some l ∧ p.approvedSupport * 5000 ≤ l * 100000)

inductive PayMeans | transferencia | debito | cheque | numerario | outro deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 25 n.ºs 3, 4, 7 (vigor 1900-01-01). An expense counts only if
actually paid by transfer, debit or cheque and proved by bank statement (not required in the forfait regime). -/
def expenseAccepted (forfait : Bool) (m : PayMeans) (paid bankStatement : Bool) : Bool :=
  forfait || (paid && bankStatement && (m == .transferencia || m == .debito || m == .cheque))

/-- Source: Portaria 77/2015 [anexo] art. 25 n.ºs 6, 8, 9 (vigor 1900-01-01). Any payment needs regular tax
and social security status (paid to the art. 18 d) account); the final one also the approved final report. -/
def paymentAllowed (isFinal finalReportApproved regularSS regularAT : Bool) : Bool :=
  regularSS && regularAT && (!isFinal || finalReportApproved)

private theorem sum_snoc (xs : List Int) (y : Int) : (xs ++ [y]).sum = xs.sum + y := by
  induction xs with
  | nil => simp
  | cons x t ih => simp [List.sum_cons, ih]; omega

theorem final_report_withholds_5pct (a : Cents) (init : List Cents) (l : Cents)
    (hv : Payments.valid ⟨a, init ++ [l], false⟩) :
    init.sum * 100000 ≤ a * 95000 := by
  obtain ⟨_, hs, hl⟩ := hv
  obtain ⟨l', hl', hle⟩ := hl rfl
  dsimp only at hs hl' hle
  simp only [List.getLast?_append, List.getLast?_singleton, Option.some_or, Option.some.injEq] at hl'
  subst hl'
  rw [sum_snoc] at hs
  unfold Cents at *; omega

theorem forfait_no_floor : Payments.valid ⟨100000, [100000, 0], true⟩ := by
  refine ⟨by decide, by decide, fun h => nomatch h⟩

/-! ## Art. 26 — advances -/

/-- Source: Portaria 77/2015 [anexo] art. 26 n.º 1 (vigor 1900-01-01). One advance, at most 50 % of the
approved support, only if the call provides for it (art. 20 n.º 2). -/
def advanceOk (c : Call) (approvedSupport advance : Cents) : Prop :=
  c.allowsAdvance = true ∧ 0 ≤ advance ∧ advance * 100000 ≤ approvedSupport * 50000

inductive Security | guarantee (amount : Cents) | debtDeclaration | none deriving DecidableEq, Repr

/-- Source: Portaria 77/2015 [anexo] art. 26 n.ºs 3–5 (vigor 1900-01-01). Security required for an advance:
a guarantee of 100 % of the advance; a debt declaration by the head of a public-law legal person; none under an
exceptional despacho of the forests member. -/
def requiredSecurity (advance : Cents) (publicLaw exceptionalDespacho : Bool) : Security :=
  if exceptionalDespacho then .none else if publicLaw then .debtDeclaration else .guarantee advance

/-- Source: Portaria 77/2015 [anexo] art. 26 n.ºs 3, 6 (vigor 1900-01-01). The advance is released only if
the beneficiary accepted its conditions and the required security is provided; unjustified advances are to
be returned (art. 32). -/
def advanceReleased (accepted : Bool) (required provided : Security) : Bool := accepted && required == provided
def advanceToReturn (advance justified : Cents) : Cents := max 0 (advance - justified)

theorem advance_guarantee_cases (a : Cents) (p e : Bool) :
    (requiredSecurity a p e = .guarantee a ↔ (p = false ∧ e = false)) := by
  cases p <;> cases e <;> simp [requiredSecurity]

/-! ## Art. 32 — restitution -/

/-- Source: Portaria 77/2015 [anexo] art. 32 n.ºs 2–3 (vigor 1900-01-01). Undue amounts are to be returned
within 30 days of notification; afterwards late interest (parameter `interest`, per DL 16/2013 art. 2) is
added for the days elapsed past the deadline. -/
def restitutionDue (C : Cal) (notified : Nat) : Nat := cpaEnd C false notified 30
def amountOwed (C : Cal) (interest : Cents → Nat → Cents) (undue : Cents) (notified today : Nat) : Cents :=
  let d := restitutionDue C notified
  if today ≤ d then undue else undue + interest undue (today - d)

/-! ## Art. 38 — default period -/

/-- Source: Portaria 77/2015 [anexo] art. 38 n.ºs 1–2 (vigor 1900-01-01). Period for acts by interessados:
the express provision, else the ICNF-fixed period, else 10 days; counted under the CPA. -/
def periodDays (express icnf : Option Nat) : Nat := express.getD (icnf.getD 10)
def interessadoDue (C : Cal) (start : Nat) (express icnf : Option Nat) : Nat :=
  cpaEnd C false start (periodDays express icnf)

theorem acceptance_is_default (C : Cal) (n : Nat) :
    acceptanceDue C n = interessadoDue C n none none := rfl

end Law.Acts.Portaria_77_2015.P007
