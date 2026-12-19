import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes

/-!
# DL 280/93 — port labour: special labour regime, port labour companies, transitional rules, coimas

## Articles formalized (`DL 280/1993 [corpo]`)
* 7: very-short-term contracts (cap of 120 days of work per civil year), fixed-term contracts under six months, the
  three-year ceiling with unlimited renewals, intermittent work notice (10 days, lower by IRCT), the 250-hour annual
  cap on port overtime and the conditions under which an IRCT may set it aside (n.ºs 7–8).
* 9: who may apply for the licence of a port labour company, the provisional licence of 180 days for a company still
  being incorporated, and lawful cession of workers (n.º 4).
* 10: the eight-day period for IMT to communicate licences to the port authorities (n.º 3).
* 12: the nine-month window for the transformation of the labour pools and the retention of public-utility status
  (one third of the common contingent).
* 14: the workers' option: three-month period and the date the option takes effect.
* 17: the coima frame for an unlicensed port labour company, by turnover band and culpa (n.ºs 2–6).
* 18: the accessory closure order.
* 19: the 20 / 20 / 60 % split of coimas.

## Modelling choices and readings
* Periods in months or years are counted with `Law.Prazos.addMonths` (CC 279 c)). Three years are 36 months.
  The entry into force of DL 280/93 is not in this batch: it is a parameter (`entry`) of arts. 12 and 14.
* Art. 10 n.º 3 binds IMT, an administrative body: its eight days are counted under the CPA (`Law.Prazos.cpaEnd`,
  business days). Under CC 279 d) "oito dias" would be one week; that reading is not used.
* Art. 7 n.º 1 applies CT art. 142, so each contract must still fit CT 142 n.º 1 (at most 35 days, in the situation
  described there, a `Bool` input); the port rule only replaces the 70-day yearly total of CT 142 n.º 2 by 120 days.
  The text says "celebrados com o mesmo empregador" and does not repeat "mesmo trabalhador"; the per-worker reading
  of CT 142 n.º 2 is kept (the cap is applied to the list of one worker's contracts with one employer).
* Art. 7 n.º 5: an IRCT may only set a *shorter* notice ("prazo inferior"); a longer IRCT value is ignored.
* Art. 7 n.ºs 7–8: the IRCT may replace the 250 hours by another cap or by another regime (modelled as no hourly cap);
  this takes effect only with the material condition of n.º 7, homologation by both ministers and the favourable
  opinion of IMT. Whether the alternative "melhor se harmonize" with efficiency is a `Bool` input.
* Art. 12 n.º 3 a) and b) carry no connective; they are read as cumulative.
* Art. 14 n.º 2: the option takes effect on the first day of the second month after the communication to the body
  *and* the copies to ITP and the employer, so the later of these dates is used.
* Art. 17 reuses the turnover bands, `Culpa` and the turnover-information rules (`VNInfo`) of
  `Law.Trabalho.Contraordenacoes`; the frames are in UC.

## Notes (not findings)
* `frame17_eq_ct_muitoGrave`: the art. 17 frames coincide, cell by cell, with the CT art. 554 n.º 4 frames for a
  muito grave contra-ordenação, and n.ºs 3–6 repeat CT 554 n.ºs 5–8.
* `port_overtime_above_ct`: the port cap of 250 hours exceeds the highest CT 228 cap reachable by IRCT (200 hours).
* `port_vsd_extends_ct`: every series of contracts within the CT 142 n.º 2 total of 70 days is within the port total.
* Arts. 12 and 14 are transitional rules tied to 1993 and are spent; they are formalized as written.
* Art. 12 n.º 2 still refers to "ITP" while arts. 7, 10 refer to IMT (an unamended name, no effect on the rules).

## Findings
None.

## Left out
* Art. 9 n.º 2 technical / economic / financial requirements (set by decreto regulamentar): a `Bool` input.
* Art. 9 n.º 3 (subsidiary application of DL 358/89), art. 10 n.ºs 1–2 (public register), art. 12 n.º 2 (registration
  procedure), art. 18 n.º 2 (entry in the register), art. 19 n.º 2 (quarterly transfer): no decidable condition.
-/

namespace Law.Acts.DL_280_1993.P007

open Law Law.Date Law.Prazos Law.Trabalho.Contraordenacoes

/-! ## Art. 7 — special regime of port labour -/

/-- Source: Lei 7/2009 [anexo] art. 142 n.º 1 (vigor 2023-05-01). A very-short-term contract is one "de duração não
superior a 35 dias". -/
def ctVsdMaxDays : Nat := 35

/-- Source: Lei 7/2009 [anexo] art. 142 n.º 2 (vigor 2023-05-01). General yearly total: "não pode exceder 70 dias de
trabalho no ano civil". -/
def ctVsdYearDays : Nat := 70

/-- Source: DL 280/1993 [corpo] art. 7 n.º 1 (vigor 2013-02-01). In cargo handling the yearly total of very-short-term
contracts with the same employer may not "exceder 120 dias de trabalho no ano civil". -/
def portVsdYearDays : Nat := 120

/-- Source: DL 280/1993 [corpo] art. 7 n.º 1 (vigor 2013-02-01). A worker's very-short-term contracts with one employer
in one civil year (days of work each) are lawful iff the CT 142 n.º 1 situation holds, each lasts at most 35 days, and
the total is at most 120 days. -/
def portVsdOk (ct142Situation : Bool) (contracts : List Nat) : Bool :=
  ct142Situation && contracts.all (· ≤ ctVsdMaxDays) && decide (contracts.sum ≤ portVsdYearDays)

/-- The general CT rule, for comparison (CT 142 n.ºs 1–2). -/
def ctVsdOk (ct142Situation : Bool) (contracts : List Nat) : Bool :=
  ct142Situation && contracts.all (· ≤ ctVsdMaxDays) && decide (contracts.sum ≤ ctVsdYearDays)

theorem port_vsd_extends_ct (s : Bool) (cs : List Nat) : ctVsdOk s cs = true → portVsdOk s cs = true := by
  simp only [ctVsdOk, portVsdOk, Bool.and_eq_true, decide_eq_true_eq, ctVsdYearDays, portVsdYearDays]
  intro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨h1, h2⟩, by omega⟩

/-- Four maximal contracts never fit: at most three 35-day contracts a year. -/
theorem four_full_contracts_exceed (s : Bool) : portVsdOk s [35, 35, 35, 35] = false := by
  cases s <;> decide

/-- Source: DL 280/1993 [corpo] art. 7 n.º 2 (vigor 2013-02-01). A fixed-term contract for cargo handling may be shorter
than six months "desde que a sua duração não seja inferior à prevista para a tarefa ou serviço a realizar". Dates:
start, agreed end, expected end of the task. -/
def shortTermOk (start stop taskEnd : Date) : Bool :=
  if stop < addMonths start 6 then decide (taskEnd ≤ stop) else true

/-- Source: DL 280/1993 [corpo] art. 7 n.º 3 (vigor 2013-02-01). "não tem limite de renovações, não podendo, no entanto,
a sua duração exceder três anos": the contract, renewals included, must end within 36 months of its start. The number
of renewals does not enter. -/
def portTermWithinCeiling (start stop : Date) : Bool := decide (stop ≤ addMonths start 36)

/-- Source: DL 280/1993 [corpo] art. 7 n.ºs 4–5 (vigor 2013-02-01). Intermittent cargo-handling work is admitted; the
employer gives notice of each period of work "com a antecedência de 10 dias", or a shorter period agreed in an IRCT. -/
def intermittentNoticeDays (irct : Option Nat) : Nat :=
  match irct with
  | some k => min k 10
  | none => 10

/-- Notice given `given` days ahead is sufficient. -/
def intermittentNoticeOk (irct : Option Nat) (given : Nat) : Bool := decide (intermittentNoticeDays irct ≤ given)

theorem notice_never_above_10 (irct : Option Nat) : intermittentNoticeDays irct ≤ 10 := by
  cases irct <;> simp [intermittentNoticeDays, Nat.min_le_right]

/-- Source: DL 280/1993 [corpo] art. 7 n.º 6 (vigor 2013-02-01). "até ao limite máximo de 250 horas anuais". -/
def portOvertimeCap : Nat := 250

/-- Source: Lei 7/2009 [anexo] art. 228 n.º 2 (vigor 1900-01-01). The CT caps of n.º 1 a)–b) "pode ser aumentado até
duzentas horas por ano, por instrumento de regulamentação colectiva de trabalho". -/
def ctOvertimeIrctMax : Nat := 200

/-- An IRCT clause setting aside the port overtime cap. `cap = none`: another regime without an hourly cap. -/
structure OvertimeDerogation where
  cap : Option Nat
  /-- n.º 7: the alternative better fits rules favouring the port's efficiency and competitiveness -/
  harmonisesEfficiency : Bool
  /-- n.º 8: homologated by the member of Government for transport -/
  homologTransport : Bool
  /-- n.º 8: homologated by the member of Government for labour -/
  homologLabour : Bool
  /-- n.º 8: favourable opinion of IMT on the conditions -/
  imtFavourable : Bool

/-- Source: DL 280/1993 [corpo] art. 7 n.ºs 7–8 (vigor 2013-02-01). The IRCT derogation operates only "quando" the
efficiency condition holds and "depende de homologação pelos membros do Governo responsáveis pelas áreas dos
transportes e laboral, sob parecer favorável do" IMT. -/
def OvertimeDerogation.effective (d : OvertimeDerogation) : Bool :=
  d.harmonisesEfficiency && d.homologTransport && d.homologLabour && d.imtFavourable

/-- Source: DL 280/1993 [corpo] art. 7 n.ºs 6–8 (vigor 2013-02-01). Annual port overtime of `hours` is lawful. -/
def overtimeOk (derog : Option OvertimeDerogation) (hours : Nat) : Bool :=
  match derog with
  | some d =>
    if d.effective then (match d.cap with | some c => decide (hours ≤ c) | none => true)
    else decide (hours ≤ portOvertimeCap)
  | none => decide (hours ≤ portOvertimeCap)

/-- Without homologation (or IMT's favourable opinion) the IRCT clause changes nothing. -/
theorem unhomologated_keeps_250 (d : OvertimeDerogation) (h : d.effective = false) (hours : Nat) :
    overtimeOk (some d) hours = overtimeOk none hours := by
  simp [overtimeOk, h]

theorem port_overtime_above_ct : ctOvertimeIrctMax < portOvertimeCap := by decide

/-! ## Art. 9 — port labour companies -/

/-- Source: DL 280/1993 [corpo] art. 9 n.º 1 (vigor 2013-02-01). "associação, de cooperativa ou de sociedade
comercial". -/
inductive LegalForm | association | cooperative | commercialCompany | other
  deriving DecidableEq, Repr

structure Applicant where
  privateLaw : Bool
  form : LegalForm
  /-- object "exclusivamente na cedência temporária de trabalhadores portuários" -/
  exclusiveObject : Bool
  /-- n.º 5: has started but not completed its incorporation -/
  inIncorporation : Bool
  /-- n.º 2: technical, economic and financial requirements of the decreto regulamentar -/
  meetsRequirements : Bool

inductive Licence | refused | provisional | definitive
  deriving DecidableEq, Repr

/-- Source: DL 280/1993 [corpo] art. 9 n.ºs 1, 2, 5 (vigor 2013-02-01). Eligibility and kind of licence; a company still
being incorporated gets the licence only "a título provisório". -/
def licenceFor (a : Applicant) : Licence :=
  if a.privateLaw && a.form != .other && a.exclusiveObject && a.meetsRequirements then
    if a.inIncorporation then .provisional else .definitive
  else .refused

/-- Source: DL 280/1993 [corpo] art. 9 n.º 5 (vigor 2013-02-01). The provisional licence lasts "pelo período de 180
dias" from the grant (grant day excluded, CC 279 b)). Returns the last day of validity. -/
def provisionalLicenceEnd (grant : Date) : Date := grant.addDays 180

/-- Source: DL 280/1993 [corpo] art. 9 n.º 4 (vigor 2013-02-01). A port labour company may cede workers it hired directly
or, on terms set by IRCT, workers obtained from temporary-work agencies; the latter is then not an unlawful cession. -/
def cessionLawful (hiredDirectly viaTempAgencyUnderIrct : Bool) : Bool :=
  hiredDirectly || viaTempAgencyUnderIrct

/-! ## Art. 10 — register -/

/-- Source: DL 280/1993 [corpo] art. 10 n.º 3 (vigor 2013-02-01). IMT communicates licences and authorisations to the
port authorities "no prazo de oito dias" (CPA counting, day numbers; `s` is the day of the licence). -/
def communicationDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 8

/-! ## Art. 12 — transformation of the labour pools (transitional) -/

/-- Source: DL 280/1993 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The pools may transform themselves "nos nove meses
subsequentes à entrada em vigor do presente diploma". -/
def transformationInTime (entry d : Date) : Bool := decide (entry < d ∧ d ≤ addMonths entry 9)

/-- Source: DL 280/1993 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Public-utility status is kept if the entity keeps the
associative form, absorbs workers of the common contingent "em número não inferior a um terço desse contingente" (a)
and offers the special guarantees of b) (read cumulatively). -/
def keepsPublicUtility (associative : Bool) (absorbed contingent : Nat) (guarantees : Bool) : Bool :=
  associative && decide (contingent ≤ 3 * absorbed) && guarantees

/-- The one-third threshold is exact: with a contingent of 3k, k workers suffice and k − 1 do not. -/
theorem one_third_exact (k : Nat) (hk : 0 < k) :
    keepsPublicUtility true k (3 * k) true = true ∧ keepsPublicUtility true (k - 1) (3 * k) true = false := by
  simp [keepsPublicUtility]; omega

/-! ## Art. 14 — workers' option (transitional) -/

/-- Source: DL 280/1993 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The option must be exercised, "sob pena de
caducidade, dentro do prazo de três meses contados da data de entrada em vigor". -/
def optionInTime (entry comm : Date) : Bool := decide (comm ≤ addMonths entry 3)

/-- Source: DL 280/1993 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The option "produz todos os seus efeitos … no 1.º dia
do 2.º mês subsequente àquela comunicação e conhecimento": the later of the communication to the body and the copies to
ITP and the employer. -/
def lastOf (a b : Date) : Date := if a.key ≤ b.key then b else a

def optionEffect (toBody toItp toEmployer : Date) : Date :=
  let last := lastOf (lastOf toBody toItp) toEmployer
  addMonths ⟨last.y, last.m, 1⟩ 2

theorem lastOf_ge (a b : Date) : a.key ≤ (lastOf a b).key ∧ b.key ≤ (lastOf a b).key := by
  unfold lastOf; split <;> omega

theorem lastOf_valid (a b : Date) (ha : a.valid = true) (hb : b.valid = true) : (lastOf a b).valid = true := by
  unfold lastOf; split <;> assumption

theorem firstOfSecondMonth_after (t : Date) (ht : t.valid = true) : t.key < (addMonths ⟨t.y, t.m, 1⟩ 2).key := by
  have h31 : ∀ y m, daysInMonth y m ≤ 31 := by
    intro y m; unfold daysInMonth; split <;> (try split) <;> omega
  have h28 : ∀ y m, 1 ≤ daysInMonth y m := by
    intro y m; unfold daysInMonth; split <;> (try split) <;> omega
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at ht
  have := h31 t.y t.m
  have := h28 (t.y + (t.m - 1 + 2) / 12) ((t.m - 1 + 2) % 12 + 1)
  simp only [addMonths, key, Nat.min_def]
  split <;> omega

/-- The option always takes effect after each of the communications (valid dates), i.e. never retroactively. -/
theorem optionEffect_after (a b c : Date) (ha : a.valid = true) (hb : b.valid = true) (hc : c.valid = true) :
    a < optionEffect a b c ∧ b < optionEffect a b c ∧ c < optionEffect a b c := by
  have hv := lastOf_valid _ _ (lastOf_valid _ _ ha hb) hc
  have h := firstOfSecondMonth_after _ hv
  have h1 := lastOf_ge a b
  have h2 := lastOf_ge (lastOf a b) c
  show a.key < (optionEffect a b c).key ∧ b.key < (optionEffect a b c).key ∧ c.key < (optionEffect a b c).key
  simp only [optionEffect]
  omega

/-! ## Art. 17 — unlicensed port labour company -/

/-- Source: DL 280/1993 [corpo] art. 17 n.ºs 1–2 (vigor 2013-02-01). Coima frames in UC (lo, hi): a) 20–40 / 45–95,
b) 32–80 / 85–190, c) 42–120 / 120–280, d) 55–140 / 145–400, e) 90–300 / 300–600 (negligência / dolo); the bands are
those of `band` (< 500 000, < 2 500 000, < 5 000 000, < 10 000 000, ≥ 10 000 000 euros). -/
def frame17 : Band → Culpa → Nat × Nat
  | .b0, .neg => (20, 40)  | .b0, .dolo => (45, 95)
  | .b1, .neg => (32, 80)  | .b1, .dolo => (85, 190)
  | .b2, .neg => (42, 120) | .b2, .dolo => (120, 280)
  | .b3, .neg => (55, 140) | .b3, .dolo => (145, 400)
  | .b4, .neg => (90, 300) | .b4, .dolo => (300, 600)

/-- Source: DL 280/1993 [corpo] art. 17 n.ºs 3–6 (vigor 2013-02-01). Which turnover: previous civil year (n.º 3), most
recent year if no activity in it (n.º 4), lowest band in the first year of activity (n.º 5), highest band if the
employer does not indicate it (n.º 6). -/
def frame17Of (info : VNInfo) (c : Culpa) : Nat × Nat := frame17 (effBand info) c

/-- The art. 17 frames are exactly the CT 554 n.º 4 muito grave frames (stored there in half-UC). -/
theorem frame17_eq_ct_muitoGrave : ∀ b c,
    2 * (frame17 b c).1 = (f554 .mg b c).lo ∧ 2 * (frame17 b c).2 = (f554 .mg b c).hi := by
  intro b c; cases b <;> cases c <;> decide

/-- Frames are monotone in the band, and dolo is never below negligence (touching only in bands c) and e)). -/
theorem frame17_mono : ∀ (b b' : Band) c, b.idx ≤ b'.idx →
    (frame17 b c).1 ≤ (frame17 b' c).1 ∧ (frame17 b c).2 ≤ (frame17 b' c).2 := by
  intro b b' c; cases b <;> cases b' <;> cases c <;> decide

theorem frame17_neg_le_dolo : ∀ b, (frame17 b .neg).2 ≤ (frame17 b .dolo).1 := by
  intro b; cases b <;> decide

/-- Not indicating the turnover is never better than any other information. -/
theorem frame17_notIndicated_worst : ∀ info c,
    (frame17Of info c).1 ≤ (frame17Of .notIndicated c).1 ∧ (frame17Of info c).2 ≤ (frame17Of .notIndicated c).2 := by
  intro info c
  exact frame17_mono (effBand info) .b4 c (by cases effBand info <;> decide)

/-! ## Art. 18 — accessory sanction -/

/-- Source: DL 280/1993 [corpo] art. 18 n.º 1 (vigor 2013-02-01). Besides the CT accessory sanctions, unlicensed activity
is punishable with closure of the establishment "até à regularização da situação, juntamente com a coima": the closure
order is in force while the situation is not regularised. -/
def closureInForce (unlicensedActivity closureOrdered regularised : Bool) : Bool :=
  unlicensedActivity && closureOrdered && !regularised

/-! ## Art. 19 — destination of coimas -/

/-- Source: DL 280/1993 [corpo] art. 19 n.º 1 (vigor 2013-02-01). In proceedings instructed by the transport inspection
service: "20 % para o serviço …", "20 % para a autoridade portuária", "60 % para o Estado" (milli-percent). -/
def shareInspection : Rate := 20000
def sharePortAuthority : Rate := 20000
def shareState : Rate := 60000

/-- The shares of a coima `x` (in 10⁻⁵ cent, exact). -/
def split19 (x : Cents) : Int × Int × Int :=
  (scaled x shareInspection, scaled x sharePortAuthority, scaled x shareState)

/-- The split distributes exactly the whole coima. -/
theorem split19_total (x : Cents) :
    (split19 x).1 + (split19 x).2.1 + (split19 x).2.2 = scaled x 100000 := by
  simp only [split19, scaled, shareInspection, sharePortAuthority, shareState]; omega

end Law.Acts.DL_280_1993.P007
