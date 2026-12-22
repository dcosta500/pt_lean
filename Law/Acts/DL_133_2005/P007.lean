import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# DL 133/2005 (licensing of groundwater prospecting and abstraction works), batch 007

All text read from `data/dre.sqlite3`, `DL 133/2005 [corpo]`.

## Articles formalized
* art. 4 (licence for five years, renewable for identical periods on request; renewal follows the
  licensing procedure): `expiry`, `validOn`.
* art. 5 n.ºs 2–4 (10-day completeness check, one single request for elements, suspension of the
  decision period, liminar rejection after 30 days or on deficient elements) and art. 6 n.ºs 1–3
  (60-day decision from submission, deferimento tácito, express grant only if the declared technical
  means are adequate): `Request`, `outcome`, `deadline`.
* art. 12 n.º 5 (30 days to communicate the replacement of the técnico responsável, with the new
  termo de responsabilidade): `techCommOk`.
* art. 14 n.º 1 a)–e), n.º 2 (holder's obligations) and art. 15 (complaints forwarded within 10
  days): `Conduct`, `listingDue`, `reportOk`, `mayDiscardRecord`, `complaintsOk`.
* art. 17 n.ºs 1–4 (classification of the offences as environmental muito grave / grave / leve,
  frames of Lei 50/2006 reused from `Law.Coimas.Ambiente.t15`; negligence punishable): `Breach`,
  `classify`, `frame`, `breachesL` / `breachesB`.
* art. 19 n.º 2 (publicity of muito grave / grave convictions when the coima exceeds half the
  abstract maximum): `publicityAllowed`.
* art. 20 (existing operators: 180 days from entry into force to apply): `art20Deadline`.

## Modelling choices and readings
* Day periods in calendar days on `Date.toDays`-style day numbers; the act does not say how they are
  counted and CPA counting is not applied here. Year periods (art. 4, art. 14 n.º 1 e)) use
  `Law.Prazos.addMonths` (60 months).
* Art. 5 n.º 2: an information request is the one of n.º 2 only if notified within the 10 days; a
  later request neither suspends the decision period (n.º 3) nor grounds liminar rejection (n.º 4).
  The suspension runs from the notification of the request to the receipt of all elements.
* "Deficiente ou insuficiente" (art. 5 n.º 4) and the adequacy of the technical means (art. 6 n.º 3,
  to be weighed under arts. 7–8, outside this batch) are `Bool` inputs.
* Art. 14 n.º 1 e): the five years run from the execution of each work (the text gives no trigger).
  Art. 15: the 10 days run from the registration of the complaint in the livro de obra.
* Art. 19 n.º 2: "montante máximo da coima abstractamente aplicável" is taken as the art. 22 table
  maximum (`t15`), not the maximum modified by Lei 50/2006 arts. 23 / 26.

## Findings
* `report_not_delivered_readings_differ`: depends on the reading. Art. 14 n.º 1 d) obliges the
  holder of the licence to «Elaborar um relatório técnico […] o qual deve ser entregue ao cliente
  no prazo máximo de 60 dias». Art. 17 n.º 3 b) punishes «O incumprimento da obrigação de
  elaboração do relatório técnico, nos termos da alínea d) do n.º 1 do artigo 14.º». If only the
  lack of the report is punished (`breachesL`, the strict reading that sanctioning rules favour),
  a holder who elaborates the report but never delivers it, or delivers it late, commits no
  offence. If «nos termos da alínea d)» brings in the whole duty, delivery included (`breachesB`),
  it is a leve offence and there is no gap.

## Other theorems (not findings)
* `expiry_year`, `validOn_mono`: each renewal adds exactly five years; validity is monotone in the
  number of renewals.
* `deadline_bounds`: whenever a decision period runs, it ends between 60 and 90 days after
  submission (the 30-day cap on the reply bounds the suspension).
* `tacit_regardless_of_means`: after the deadline without an express decision the licence is tacitly
  granted whatever the adequacy of the means (art. 6 n.º 2 prevails over n.º 3 by construction).
* `renewal_gap`: art. 4 gives no continuation of validity during the renewal procedure: a renewal
  filed less than 60 days before expiry can still be pending on the expiry day, when works are
  already a muito grave offence (`works_after_expiry_mg`). Avoidable by filing early: a note.
* `publicity_threshold_interior`: for every grave / muito grave breach and every frame, the art. 19
  n.º 2 threshold lies strictly inside the frame (so the condition is reachable and not automatic).

## Notes (not findings)
* Art. 17 n.º 5 gives competence over «as contra-ordenações referidas no número anterior», but n.º 4
  only says that negligence and attempt are punishable; the intended referent is n.ºs 1–3. A
  drafting slip that changes nothing.
* Art. 20 is spent: entry into force on the day after publication (art. 22; DR of 2005-08-16) gives
  2005-08-17, and the 180 days ended on 2006-02-13 (`art20_deadline`, calendar days).
* Art. 14 n.º 1 e) "conservando duplicados" is not separately sanctioned either (art. 17 n.º 3 c)
  names only the register); covered by the same reading question as the finding.

## Left out
* Art. 5 n.º 1 (list of documents) and art. 12 n.os 1 to 3 (cadastro, INAG inventory): not
  computable.
* Art. 17 n.º 6: only points to Lei 50/2006 art. 73.
* Art. 19 n.os 1 and 3: discretionary (accessory sanctions, provisional seizure).
-/

namespace Law.Acts.DL_133_2005.P007

open Law Law.Coimas.Ambiente

/-! ## Art. 4 — term and renewal -/

/-- Source: DL 133/2005 [corpo] art. 4 n.º 1 (vigor 2011-06-25). Expiry of a licence issued on
`issue` after `renewals` renewals: "emitida pelo prazo de cinco anos, sendo renovável por idênticos
períodos a pedido do interessado". -/
def expiry (issue : Date) (renewals : Nat) : Date :=
  Law.Prazos.addMonths issue (60 * (renewals + 1))

/-- Source: DL 133/2005 [corpo] art. 4 n.º 1 (vigor 2011-06-25). Licence valid on `t`. -/
def validOn (issue : Date) (renewals : Nat) (t : Date) : Bool :=
  decide (issue.key ≤ t.key) && decide (t.key < (expiry issue renewals).key)

theorem expiry_year (i : Date) (k : Nat) (h1 : 1 ≤ i.m) (h2 : i.m ≤ 12) :
    (expiry i k).y = i.y + 5 * (k + 1) ∧ (expiry i k).m = i.m := by
  simp only [expiry, Law.Prazos.addMonths]
  constructor <;> omega

theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

theorem expiry_mono (i : Date) (k : Nat) (h1 : 1 ≤ i.m) (h2 : i.m ≤ 12) :
    (expiry i k).key < (expiry i (k + 1)).key := by
  have a := expiry_year i k h1 h2
  have b := expiry_year i (k + 1) h1 h2
  have da : (expiry i k).d ≤ 31 := by
    simp only [expiry, Law.Prazos.addMonths]
    exact Nat.le_trans (Nat.min_le_right _ _) (dim_le _ _)
  simp only [Date.key]
  rw [a.1, a.2, b.1, b.2]
  have : 5 * (k + 1 + 1) = 5 * (k + 1) + 5 := by omega
  rw [this]
  have : ((i.y + (5 * (k + 1) + 5)) * 10000) = (i.y + 5 * (k + 1)) * 10000 + 50000 := by
    rw [Nat.add_mul]; omega
  omega

/-- Each renewal keeps every day of validity. -/
theorem validOn_mono (i : Date) (k : Nat) (t : Date) (h1 : 1 ≤ i.m) (h2 : i.m ≤ 12)
    (h : validOn i k t = true) : validOn i (k + 1) t = true := by
  have := expiry_mono i k h1 h2
  simp only [validOn, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Arts. 5–6 — procedure, suspension, liminar rejection, tacit approval -/

/-- Source: DL 133/2005 [corpo] art. 5 n.ºs 2–4 (vigor 2011-06-25). A request for complementary
elements: day notified, day all elements were received (if ever), and whether they were not
"deficiente ou insuficiente" (judgment). -/
structure InfoReq where
  asked : Nat
  received : Option Nat
  sufficient : Bool
  deriving Repr

/-- A licence (or renewal, art. 4 n.º 2) request. `decision = some (day, meansAdequate)`. -/
structure Request where
  submitted : Nat
  info : Option InfoReq
  decision : Option (Nat × Bool)
  deriving Repr

inductive Outcome | pending | rejectedLiminar | granted | refused | tacitGrant
  deriving DecidableEq, Repr

/-- Source: DL 133/2005 [corpo] art. 5 n.º 2 (vigor 2011-06-25). The request of n.º 2: notified
"no prazo de 10 dias contados da data de recepção do pedido". -/
def InfoReq.timely (s : Nat) (r : InfoReq) : Bool := decide (s ≤ r.asked) && decide (r.asked ≤ s + 10)

/-- Source: DL 133/2005 [corpo] art. 6 n.º 1 (vigor 2011-06-25), with art. 5 n.ºs 3–4 (vigor
2011-06-25). End of the decision period ("60 dias contados da data de apresentação"), extended by the
suspension from the request to "a recepção de todos os elementos"; `none` when there is no running
period (liminar rejection, or elements still awaited). -/
def deadline (q : Request) : Option Nat :=
  match q.info with
  | some r =>
    if r.timely q.submitted then
      match r.received with
      | some d => if d ≤ r.asked + 30 && r.sufficient && r.asked ≤ d then
          some (q.submitted + 60 + (d - r.asked)) else none
      | none => none
    else some (q.submitted + 60)
  | none => some (q.submitted + 60)

/-- Source: DL 133/2005 [corpo] art. 5 n.º 4 (vigor 2011-06-25). Liminar rejection on `today`: no
complete reply within 30 days of the notification, or a deficient reply. -/
def liminar (q : Request) (today : Nat) : Bool :=
  match q.info with
  | some r =>
    r.timely q.submitted &&
      match r.received with
      | some d => !(d ≤ r.asked + 30) || !r.sufficient
      | none => decide (r.asked + 30 < today)
  | none => false

/-- Source: DL 133/2005 [corpo] art. 6 n.ºs 1–3 (vigor 2011-06-25). State of the request on `today`:
express decision within the period (grant only if the declared means are adequate, n.º 3),
otherwise "deferimento tácito" once the period has run (n.ºs 1–2). -/
def outcome (q : Request) (today : Nat) : Outcome :=
  if liminar q today then .rejectedLiminar else
  match deadline q with
  | none => .pending
  | some dl =>
    match q.decision with
    | some (day, adequate) =>
      if day ≤ dl && day ≤ today then (if adequate then .granted else .refused)
      else if dl < today then .tacitGrant else .pending
    | none => if dl < today then .tacitGrant else .pending

theorem deadline_bounds (q : Request) (dl : Nat) (h : deadline q = some dl) :
    q.submitted + 60 ≤ dl ∧ dl ≤ q.submitted + 90 := by
  unfold deadline at h
  split at h
  · split at h
    · split at h
      · split at h
        · simp only [Option.some.injEq, Bool.and_eq_true, decide_eq_true_eq] at *
          omega
        · simp at h
      · simp at h
    · simp only [Option.some.injEq] at h; omega
  · simp only [Option.some.injEq] at h; omega

theorem tacit_regardless_of_means (q : Request) (today dl : Nat) (hl : liminar q today = false)
    (hd : deadline q = some dl) (hn : q.decision = none) (ht : dl < today) :
    outcome q today = .tacitGrant := by
  simp [outcome, hl, hd, hn, ht]

/-- A renewal filed 59 days before expiry (no information request) is still undecided on the expiry
day, absent an express decision. -/
theorem renewal_gap (s : Nat) :
    outcome ⟨s, none, none⟩ (s + 59) = .pending := by
  simp [outcome, liminar, deadline]

/-! ## Art. 12 n.º 5, art. 14, art. 15 — holder's duties -/

/-- Source: DL 133/2005 [corpo] art. 12 n.º 5 (vigor 2011-06-25). Replacement of the técnico
responsável communicated "no prazo de 30 dias", "acompanhada de um termo de responsabilidade". -/
def techCommOk (replaced : Nat) (communicated : Option Nat) (termo : Bool) : Bool :=
  match communicated with
  | some c => decide (c ≤ replaced + 30) && termo
  | none => false

/-- Source: DL 133/2005 [corpo] art. 14 n.º 1 c) (vigor 2011-06-25). Listing of the works of year
`y` due "até 15 de Fevereiro de cada ano" (of year `y + 1`). -/
def listingDue (y : Nat) : Date := ⟨y + 1, 2, 15⟩

/-- Source: DL 133/2005 [corpo] art. 14 n.º 1 c), n.º 2 (vigor 2011-06-25). Listing sent in time and
mentioning the TURH number of each work "sempre que o mesmo seja exigível". -/
def listingOk (y : Nat) (sent : Option Date) (turhRequired mentionsTurh : Bool) : Bool :=
  match sent with
  | some t => decide (t.key ≤ (listingDue y).key) && (!turhRequired || mentionsTurh)
  | none => false

/-- Source: DL 133/2005 [corpo] art. 14 n.º 1 d) (vigor 2011-06-25). Report elaborated and
"entregue ao cliente no prazo máximo de 60 dias contados da conclusão dos trabalhos". -/
def reportOk (concluded : Nat) (elaborated : Bool) (delivered : Option Nat) : Bool :=
  elaborated && match delivered with
    | some d => decide (d ≤ concluded + 60)
    | none => false

/-- Source: DL 133/2005 [corpo] art. 14 n.º 1 e) (vigor 2011-06-25). The register of a work executed
on `executed` must be kept "durante o prazo mínimo de cinco anos". -/
def mayDiscardRecord (executed t : Date) : Bool :=
  decide ((Law.Prazos.addMonths executed 60).key ≤ t.key)

/-- Source: DL 133/2005 [corpo] art. 15 (vigor 2011-06-25). Complaints forwarded to the licensing
authority "no prazo máximo de 10 dias" (from registration). -/
def complaintsOk (registered : Nat) (forwarded : Option Nat) : Bool :=
  match forwarded with
  | some f => decide (f ≤ registered + 10)
  | none => false

/-- Source: DL 133/2005 [corpo] art. 14 n.º 1 a), b), e) (vigor 2011-06-25). Conduct of a
licensee (or of an unlicensed operator) relevant to arts. 12, 14, 15 and 17. -/
structure Conduct where
  validLicence : Bool        -- art. 17 n.º 1
  withinAlvara : Bool        -- art. 17 n.º 2 a), art. 9
  techComm : Bool            -- `techCommOk`
  posted : Bool              -- art. 14 n.º 1 a): identification, alvará and (if required) TURH number
  listing : Bool             -- `listingOk`
  livroDeObra : Bool         -- art. 14 n.º 1 b): book on site with all complaints and occurrences
  reportElaborated : Bool    -- art. 14 n.º 1 d), first part
  reportDeliveredInTime : Bool -- art. 14 n.º 1 d), "entregue ao cliente … 60 dias"
  registerKept : Bool        -- art. 14 n.º 1 e)
  complaints : Bool          -- `complaintsOk`
  deriving Repr

/-! ## Art. 17 — offences; art. 19 n.º 2 — publicity -/

inductive Breach
  | noLicence | outsideAlvara | techReplacement | posting | listing
  | livro | report | register | complaints
  deriving DecidableEq, Repr

/-- Source: DL 133/2005 [corpo] art. 17 n.ºs 1–3 (vigor 2011-06-25). "contra-ordenação ambiental
muito grave" (n.º 1), "grave" (n.º 2 a)–d)), "leve" (n.º 3 a)–d)). -/
def classify : Breach → Grav
  | .noLicence => .mg
  | .outsideAlvara | .techReplacement | .posting | .listing => .grave
  | .livro | .report | .register | .complaints => .leve

/-- Source: DL 133/2005 [corpo] art. 17 n.ºs 1–4 (vigor 2011-06-25). Frame of Lei 50/2006
art. 22 (reused); "a negligência e a tentativa são puníveis" (both culpa columns apply). -/
def frame (b : Breach) (w : Who) (c : Cul) : Frame := t15 (classify b) w c

/-- Source: DL 133/2005 [corpo] art. 17 n.ºs 1–3 (vigor 2011-06-25). Breaches, literal reading of
n.º 3 b) ("obrigação de elaboração do relatório técnico"). -/
def breachesL (x : Conduct) : List Breach :=
  (if x.validLicence then [] else [.noLicence]) ++
  (if x.withinAlvara then [] else [.outsideAlvara]) ++
  (if x.techComm then [] else [.techReplacement]) ++
  (if x.posted then [] else [.posting]) ++
  (if x.listing then [] else [.listing]) ++
  (if x.livroDeObra then [] else [.livro]) ++
  (if x.reportElaborated then [] else [.report]) ++
  (if x.registerKept then [] else [.register]) ++
  (if x.complaints then [] else [.complaints])

/-- Broad reading of art. 17 n.º 3 b): "nos termos da alínea d)" includes the delivery duty. -/
def breachesB (x : Conduct) : List Breach :=
  breachesL x ++ (if x.reportElaborated && !x.reportDeliveredInTime then [.report] else [])

/-- **Finding (depends on the reading).** A report elaborated but never delivered violates art. 14
n.º 1 d). It is no offence if art. 17 n.º 3 b) only punishes the lack of the report, and a leve
one if it covers the delivery. -/
theorem report_not_delivered_readings_differ :
    ∃ x : Conduct, reportOk 0 x.reportElaborated none = false ∧ x.reportElaborated = true ∧
      x.reportDeliveredInTime = false ∧ breachesL x = [] ∧ breachesB x = [.report] :=
  ⟨⟨true, true, true, true, true, true, true, false, true, true⟩, by decide⟩

/-- Unlicensed works after a licence has expired (no renewal granted) are a muito grave offence. -/
theorem works_after_expiry_mg (i t : Date) (k : Nat) (x : Conduct)
    (hx : x.validLicence = validOn i k t) (he : (expiry i k).key ≤ t.key) :
    Breach.noLicence ∈ breachesL x ∧ classify .noLicence = .mg := by
  have : validOn i k t = false := by
    simp only [validOn, Bool.and_eq_false_iff, decide_eq_false_iff_not]; omega
  simp [breachesL, hx, this, classify]

/-- Source: DL 133/2005 [corpo] art. 19 n.º 2 (vigor 2011-06-25). Publicity allowed for "infracções
muito graves e graves" when "a medida concreta da coima aplicada ultrapasse metade do montante
máximo da coima abstractamente aplicável" (cents). -/
def publicityAllowed (b : Breach) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  classify b != .leve && decide ((frame b w c).hi < 2 * coima)

def allBreaches : List Breach :=
  [.noLicence, .outsideAlvara, .techReplacement, .posting, .listing, .livro, .report, .register,
   .complaints]

theorem publicity_threshold_interior :
    allBreaches.all (fun b => classify b == .leve ||
      [Who.sing, .col].all (fun w => [Cul.neg, .dolo].all (fun c =>
        decide (2 * (frame b w c).lo < (frame b w c).hi)))) = true := by decide

theorem publicity_never_leve (b : Breach) (w : Who) (c : Cul) (coima : Nat)
    (h : classify b = .leve) : publicityAllowed b w c coima = false := by
  simp [publicityAllowed, h]

/-! ## Art. 20 — existing operators -/

/-- Source: DL 133/2005 [corpo] art. 22 (vigor 1900-01-01). "entra em vigor no dia seguinte ao da
sua publicação" (DR n.º 156/2005 of 2005-08-16). -/
def entryIntoForce : Date := ⟨2005, 8, 17⟩

/-- Source: DL 133/2005 [corpo] art. 20 (vigor 1900-01-01). Existing operators "devem apresentar o
respectivo pedido de licença no prazo de 180 dias" from entry into force (calendar days). -/
def art20Deadline : Date := Date.addDays entryIntoForce 180

theorem art20_deadline : art20Deadline = ⟨2006, 2, 13⟩ := by decide +kernel

end Law.Acts.DL_133_2005.P007
