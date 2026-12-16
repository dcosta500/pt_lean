import Law.Common
import Law.Prazos.Counting

/-!
# DL 169/2012 (Sistema da Indústria Responsável, SIR), batch 013

## Articles formalized
Decreto: 5 (digital copy of existing titles, 30 days), 6 (revision of the SIR within two years), 11 (transitional
regime: DL 69/2003 / DL 209/2008 / SIR, opt-in, extension of the 7-year period), 12 (entry into force on the first
business day of the following month; phased «Balcão do empreendedor» services).
Anexo (SIR): 6 (Balcão; e-mail fallback; 5-day insertion duties), 11 (typology 1/2/3), 16 (business days,
non-cumulative annex IV deadlines, default 5 days, tacit approval), 17 (RJUE elements for tipo 1/2, deferral, 6-month
cap, tipo 3 MCP precondition, location approval), 19-A (TUA for tipo 3, CAE 38/39 route, 30-day binding opinion with
positive silence), 21 (liminary check 15/25 days, entity requests by day 10/20, 45 days to correct, 5 days after),
22 (meeting: 5 days to convene, held by day 20/10), 24 (installation title: 10 days, causes of non-issuance),
25-A (vistoria within 30 days, 10 days notice, one-week window, refund, 5-day reports), 25-B (exploration title,
conditional title, causes of non-issuance, insurance, 5 days notice of start), 27 (autorização prévia padronizada:
5 / 20-10 / 20 / 5 days, suspension), 28 (dispensed consultations, 20-day pronouncement, request by day 10,
suspension).

## Modelling choices and readings
* SIR periods are in business days (anexo 16 n.º 1 a)). Inside the procedure articles, instants are business-day
  indices counted from the trigger the article names (date of the pedido, of the vistoria, ...). The conversion to
  calendar days is `sirDay`, generic in a holiday calendar `Cal` (`Law.Prazos`); suspension (16 n.º 1 c)) adds the
  suspended business days. Decreto 5 is not part of the SIR, so its 30 days are kept as an abstract count.
* Decreto 12 n.º 1: the decree was published on 2012-08-01 (DB header); the first business day of September 2012 is
  Monday 2012-09-03 for every calendar without a holiday on that day (`entry_into_force_2012`). Decreto 6 n.º 1: two
  years from then, 2014-09-03 (`revision_deadline_2012`), before the DB snapshot: a spent deadline, kept because it
  is a dated rule.
* Decreto 11 n.º 2: the opt-in into the SIR is read as available to every pending process, including those still
  governed by DL 69/2003 under n.º 1 ("aos processos pendentes"). n.º 6: "prorrogação, por igual período" gives at
  most 7 + 7 years.
* Anexo 11: n.º 5 (most demanding type) is the ordering 1 < 2 < 3 of `tipo`; adding circumstances never lowers the
  demand (`tipo_mono`). The 3 e) exception (parte 2-A of annex I, non-hazardous waste valorisation) applies
  "ainda que localizados em edifício cujo alvará admita comércio ou serviços", so the building is not an input.
  n.º 6 ("período superior a seis meses") is strict: exactly six months never triggers a new licensing
  (`supervening_type2_six_months`). n.º 6 speaks only of n.º 3 circumstances; supervening tipo-1 circumstances get no
  such grace (noted, not claimed). n.º 7 overrides n.ºs 2 d) / 3 e) for raw-material substitution
  (`substitution_keeps_type3`).
* Anexo 16 n.º 3 / 19-A n.º 6: a pronouncement counts only if inserted (emitted and notified) by the last day of the
  period; after that day the outcome is the tacit favourable one, and a later insertion does not undo it ("sem
  necessidade de qualquer ulterior ato"). 16 n.º 1 e): annex IV deadlines combine by maximum, never by sum.
* Anexo 21 n.º 9 / 27 n.º 6: a liminary despacho after the period is ineffective; the procedure is regularly
  instructed. Anexo 21 n.º 11 and 27 n.º 8: the second check (5 days) runs from the submission of the corrections.
* Anexo 22 n.º 2 is read as: no meeting when every consultation is dispensed under art. 23 n.º 3. The meeting is always
  due before the liminary deadline of art. 21 (`meeting_before_liminary`), including REI-only cases (art. 22 n.º 1
  names RJAIA or RPAG only, art. 21 n.º 6 also REI: those cases get 10 days for the meeting and 25 for the check).
* Anexo 24 n.º 3: per entity, the trigger is its insertion if timely, otherwise the end of its period (tacit
  pronouncement); the title is due 10 days after the latest such trigger, so never later than the longest period + 10
  (`installation_title_bound`). n.º 5 decisions that are still pending do not block the installation title.
* Anexo 25-A n.º 3 b): the window "não deve exceder uma semana" is measured in calendar days (≤ 7).
* Anexo 25-B n.º 6 f) blocks the exploration title also on "falta de decisão" on the veterinary control number,
  overriding positive silence of 16 n.º 3 (16 n.º 4 subordinates tacit issuance to the SIR causes of non-issuance,
  so this is consistent; `ncv_silence_blocks_exploration`). For the installation title (24 n.º 4 h)) only an
  unfavourable decision blocks.
* Anexo 25-B n.ºs 8-9: start needs the title, the art. 4 n.º 1 insurance, and a notice given ≥ 5 days before the
  start; the notice may precede the title, so the earliest lawful start is max(title, notice + 5).

## Notes (not findings)
* Anexo 22 n.º 4 refers to "O cronograma referido na alínea c) do número anterior"; the cronograma is in al. d) of
  n.º 3. Drafting slip with no effect.
* Anexo 26-29 (autorização prévia padronizada, tipo 1 "por opção do requerente") are in force in the DB, but anexo 12
  (vigor 2015-06-01) lists only three procedures (vistoria prévia for tipo 1, sem vistoria for tipo 2, MCP for tipo 3)
  and the Secção II heading is now "Procedimento ... com realização de vistoria prévia" while art. 26 still speaks of
  "a presente subsecção". Likely a consolidation residue in the DB; 27 and 28 are formalized as they read.
* Decreto 11 n.º 4 (correspondence of offences) and 6 n.º 2 (annual statistical reports) are left as text.

## Findings
None.

## Left out
The functional list of anexo 6 n.º 3 (except the dispensation of documents, al. l), and n.º 4), regulatory powers
(6 n.º 5, 21 n.º 1, 27 n.º 1), the content of the meeting agenda (22 n.º 3) and of the auto de vistoria (25-A n.º 7),
notifications (24 n.ºs 6-7, 25-B n.ºs 7, 10), and art. 19-A n.ºs 1-2 (integration and case-by-case AIA by reference).
-/

namespace Law.Acts.DL_169_2012.P013

open Law Law.Prazos

/-! ## Business-day counting in the SIR -/

/-- Source: DL 169/2012 [anexo] art. 16 n.º 1 a)-c) (vigor 2015-06-01). Calendar day on which a SIR period of `k`
business days started on day `start` ends, with `suspended` business days of suspension added (never interrupted). -/
def sirDay (C : Cal) (start k suspended : Nat) : Nat := addC C.biz start (k + suspended)

/-- Suspension can only push the end later. -/
theorem sirDay_suspension_later (C : Cal) (start k s : Nat) : sirDay C start k 0 ≤ sirDay C start k s :=
  addC_mono_k _ _ (by omega)

/-- Source: DL 169/2012 [anexo] art. 16 n.º 2 (vigor 2015-06-01). Default period of 5 days for communications and
acts, unless a special provision fixes another. -/
def periodOrDefault (special : Option Nat) : Nat := special.getD 5

/-- Source: DL 169/2012 [anexo] art. 16 n.º 1 e) (vigor 2015-06-01). Annex IV deadlines are not cumulative: the
longest applicable maximum prevails. -/
def annexIVDeadline (ds : List Nat) : Nat := ds.foldr max 0

theorem annexIV_ge_each (ds : List Nat) : ∀ d ∈ ds, d ≤ annexIVDeadline ds := by
  induction ds with
  | nil => simp
  | cons a t ih =>
    intro d hd
    simp only [annexIVDeadline, List.foldr] at *
    rcases List.mem_cons.mp hd with h | h
    · subst h; exact Nat.le_max_left _ _
    · exact Nat.le_trans (ih d h) (Nat.le_max_right _ _)

theorem annexIV_le_sum (ds : List Nat) : annexIVDeadline ds ≤ ds.foldr (· + ·) 0 := by
  induction ds with
  | nil => simp [annexIVDeadline]
  | cons a t ih => simp only [annexIVDeadline, List.foldr] at *; omega

/-- Outcome of a pronouncement of a public entity at day `today` (business-day indices). -/
inductive Pronouncement
  | express (favourable : Bool)
  | tacitFavourable
  | pending
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 16 n.º 3 (vigor 2015-06-01). Without insertion in the Balcão within the period,
the entity is deemed to have pronounced favourably / the request is tacitly granted. -/
def pronouncementAt (deadline today : Nat) (insertedAt : Option Nat) (favourable : Bool) : Pronouncement :=
  match insertedAt with
  | some d => if d ≤ deadline ∧ d ≤ today then .express favourable
              else if deadline < today then .tacitFavourable else .pending
  | none => if deadline < today then .tacitFavourable else .pending

/-- After the period, the outcome is never pending, and a late unfavourable insertion is not an unfavourable act. -/
theorem pronouncement_after_deadline (dl t : Nat) (ins : Option Nat) (fav : Bool) (h : dl < t) :
    pronouncementAt dl t ins fav ≠ .pending ∧
    (∀ d, dl < d → pronouncementAt dl t (some d) false = .tacitFavourable) := by
  constructor
  · cases ins with
    | none => simp [pronouncementAt, h]
    | some d => simp only [pronouncementAt]; split <;> simp_all
  · intro d hd; simp only [pronouncementAt]; rw [if_neg (by omega), if_pos h]

/-- Source: DL 169/2012 [anexo] art. 16 n.º 4 (vigor 2015-06-01). In the tacit case the digital title is issued unless
a cause of non-issuance of the SIR applies. -/
def tacitTitleIssued (tacit noIssuanceCause : Bool) : Bool := tacit && !noIssuanceCause

/-! ## Decreto art. 12 and 6 — entry into force, phased services, revision -/

/-- Publication date: Diário da República n.º 148/2012, Série I de 2012-08-01 (DB header of the act). -/
def publication : Date := ⟨2012, 8, 1⟩

def firstOfNextMonth (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 169/2012 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Entry into force on the first business day of the
month following publication (day number, `Date.toDays`). -/
def entryIntoForce (C : Cal) (pub : Date) : Nat := roll C.biz (firstOfNextMonth pub).toDays

theorem entry_into_force_2012 (C : Cal) (h : C.hol (Date.toDays ⟨2012, 9, 3⟩) = false) :
    entryIntoForce C publication = Date.toDays ⟨2012, 9, 3⟩ := by
  have e0 : (firstOfNextMonth publication).toDays = Date.toDays ⟨2012, 9, 1⟩ := by decide
  have e2 : Date.toDays ⟨2012, 9, 1⟩ + 1 + 1 = Date.toDays ⟨2012, 9, 3⟩ := by decide
  have b0 : C.biz (Date.toDays ⟨2012, 9, 1⟩) = false := by
    unfold Cal.biz; rw [show wd (Date.toDays ⟨2012, 9, 1⟩) = 5 from by decide]; rfl
  have b1 : C.biz (Date.toDays ⟨2012, 9, 1⟩ + 1) = false := by
    unfold Cal.biz; rw [show wd (Date.toDays ⟨2012, 9, 1⟩ + 1) = 6 from by decide]; rfl
  have b2 : C.biz (Date.toDays ⟨2012, 9, 1⟩ + 1 + 1) = true := by
    rw [e2]; unfold Cal.biz; rw [show wd (Date.toDays ⟨2012, 9, 3⟩) = 0 from by decide, h]; rfl
  unfold entryIntoForce roll
  rw [e0, show W = 61 + 1 + 1 + 1 from rfl]
  simp only [firstFrom, b0, b1, b2]
  exact e2

/-- Services of the «Balcão do empreendedor» grouped by the tranche of decreto art. 12 n.º 2. -/
inductive BalcaoService
  | trancheA  -- SIR art. 7 n.ºs 1 and 4, 29 n.º 13, 32 n.º 13, 35 n.º 5, 38, 74 n.º 2, 84
  | trancheB  -- SIR arts. 33 and 34
  | others
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [decreto] art. 12 n.º 2 a)-c) (vigor 1900-01-01). Date by which each group of Balcão
services had to be available. -/
def serviceDeadline : BalcaoService → Date
  | .trancheA => ⟨2012, 12, 31⟩
  | .trancheB => ⟨2013, 3, 31⟩
  | .others => ⟨2013, 6, 30⟩

/-- The tranches are ordered, all after the entry into force and all spent at the DB snapshot. -/
theorem tranches_ordered_and_spent :
    serviceDeadline .trancheA < serviceDeadline .trancheB ∧
    serviceDeadline .trancheB < serviceDeadline .others ∧
    (⟨2012, 9, 3⟩ : Date) < serviceDeadline .trancheA ∧
    serviceDeadline .others < snapshot := by decide

/-- Source: DL 169/2012 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The SIR is revised within two years of its entry
into force. -/
def revisionDeadline (C : Cal) : Date :=
  let e := Date.ofDays (entryIntoForce C publication)
  ⟨e.y + 2, e.m, e.d⟩

theorem revision_deadline_2012 (C : Cal) (h : C.hol (Date.toDays ⟨2012, 9, 3⟩) = false) :
    revisionDeadline C = ⟨2014, 9, 3⟩ ∧ revisionDeadline C < snapshot := by
  unfold revisionDeadline; rw [entry_into_force_2012 C h]; decide

/-! ## Decreto art. 5 — digital copy of existing titles -/

/-- Source: DL 169/2012 [decreto] art. 5 (vigor 1900-01-01). An industrial holding a title at the entry into force may
ask for it in digital form; the coordinating entity must insert it within 30 days of the request. Returns whether
the coordinating entity is in breach at `today` (`insertedAt` = day of insertion, if any). -/
def art5Breach (hadTitleAtEntry requested : Bool) (requestDay today : Nat) (insertedAt : Option Nat) : Bool :=
  hadTitleAtEntry && requested &&
    match insertedAt with
    | some d => decide (requestDay + 30 < d)
    | none => decide (requestDay + 30 < today)

/-! ## Decreto art. 11 — application in time -/

inductive Regime | dl69_2003 | dl209_2008 | sir
  deriving DecidableEq, Repr

structure PendingProcess where
  pendingAtSIR : Bool          -- em curso at the entry into force of DL 169/2012
  pendingAtDL209 : Bool        -- já em curso at the entry into force of DL 209/2008
  optInRequested : Bool        -- n.º 2 "a requerimento do interessado"
  optInAuthorised : Bool       -- n.º 2 "a entidade coordenadora pode autorizar"
  deriving Repr

/-- Source: DL 169/2012 [decreto] art. 11 n.ºs 1-2 (vigor 2015-01-02). Regime governing a process. -/
def applicableRegime (p : PendingProcess) : Regime :=
  if !p.pendingAtSIR then .sir
  else if p.optInRequested && p.optInAuthorised then .sir
  else if p.pendingAtDL209 then .dl69_2003
  else .dl209_2008

/-- The coordinating entity cannot move a pending process to the SIR on its own initiative. -/
theorem no_optin_without_request (p : PendingProcess) (h1 : p.pendingAtSIR = true)
    (h2 : p.optInRequested = false) : applicableRegime p ≠ .sir := by
  unfold applicableRegime; rw [h1, h2]; cases p.pendingAtDL209 <;> simp

/-- Source: DL 169/2012 [decreto] art. 11 n.º 3 (vigor 2015-01-02). The initial coordinating entity must forward the
authorisation and the file when the opt-in changes the competent coordinating entity. -/
def mustForwardFile (p : PendingProcess) (competenceChanges : Bool) : Bool :=
  p.pendingAtSIR && p.optInRequested && p.optInAuthorised && competenceChanges

/-- Source: DL 169/2012 [decreto] art. 11 n.º 6 (vigor 2015-01-02). Maximum duration (years) of an exploitation
limited in time by location: 7 years, extendable once "por igual período" on request and authorisation. -/
def locationLimitedMaxYears (requested authorised : Bool) : Nat :=
  if requested && authorised then 7 + 7 else 7

/-! ## Anexo art. 6 — Balcão do empreendedor -/

inductive Channel | balcao | emailWithAMA
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 6 n.ºs 1, 6, 7 (vigor 2015-06-01). Acts are practised in the Balcão; on temporary
unavailability, by e-mail to the coordinating entity with copy to AMA (or in digital format). -/
def channel (balcaoAvailable : Bool) : Channel := if balcaoAvailable then .balcao else .emailWithAMA

/-- Source: DL 169/2012 [anexo] art. 6 n.º 8 (vigor 2015-06-01). Elements sent by e-mail must be inserted by the
coordinating entity within 5 business days after the unavailability ends. -/
def reinsertionDeadline (unavailabilityEnd : Nat) : Nat := unavailabilityEnd + 5

/-- Source: DL 169/2012 [anexo] art. 6 n.º 10 (vigor 2015-06-01). Missing file elements must be inserted within 5
business days of the request of the interested party or entity. -/
def insertOnRequestDeadline (requestDay : Nat) : Nat := requestDay + 5

/-- Source: DL 169/2012 [anexo] art. 6 n.º 3 l) and n.º 4 (vigor 2015-06-01). Documents already held by the
Administration are dispensed only with the consent of the interested party, who then pays the itemised charges of
collecting them. Returns (dispensed, chargesPassedOn). -/
def documentDispensation (heldByAdministration consent : Bool) : Bool × Bool :=
  (heldByAdministration && consent, consent)

/-! ## Anexo art. 11 — typology -/

structure Circumstances where
  rjaia : Bool                 -- 2 a)
  rjpcip : Bool                -- 2 b)
  rpag : Bool                  -- 2 c)
  wasteOpWithVistoria : Bool   -- 2 d)
  cele : Bool                  -- 3 d)
  wasteLicenceNoVistoria : Bool  -- 3 e)
  annexIPart2A : Bool          -- 3 e) exception
  nonHazardousValorisation : Bool
  deriving DecidableEq, Repr

def Circumstances.type1 (c : Circumstances) : Bool :=
  c.rjaia || c.rjpcip || c.rpag || c.wasteOpWithVistoria

def Circumstances.type2 (c : Circumstances) : Bool :=
  c.cele || (c.wasteLicenceNoVistoria && !(c.annexIPart2A && c.nonHazardousValorisation))

/-- Source: DL 169/2012 [anexo] art. 11 n.ºs 2-5 (vigor 2023-02-11). Tipo 1 if any n.º 2 regime applies, else tipo 2
if any n.º 3 circumstance applies, else tipo 3; mixed circumstances go to the most demanding type. -/
def tipo (c : Circumstances) : Nat := if c.type1 then 1 else if c.type2 then 2 else 3

/-- More type-1 / type-2 circumstances (pointwise) never make the type less demanding. -/
def Circumstances.weaker (a b : Circumstances) : Prop :=
  (a.type1 = true → b.type1 = true) ∧ (a.type2 = true → b.type2 = true)

theorem tipo_mono (a b : Circumstances) (h : a.weaker b) : tipo b ≤ tipo a := by
  unfold tipo
  cases ha1 : a.type1 <;> cases ha2 : a.type2 <;> cases hb1 : b.type1 <;> cases hb2 : b.type2 <;>
    simp_all [Circumstances.weaker]

/-- Source: DL 169/2012 [anexo] art. 11 n.º 6 (vigor 2023-02-11). A supervening n.º 3 circumstance making the
establishment tipo 2 requires a new licensing only if it lasts more than six months. -/
def newLicensingRequired (becomesType2 : Bool) (monthsPersisted : Nat) : Bool :=
  becomesType2 && decide (6 < monthsPersisted)

theorem supervening_type2_six_months :
    newLicensingRequired true 6 = false ∧ newLicensingRequired true 7 = true := by decide

/-- Source: DL 169/2012 [anexo] art. 11 n.º 7 (vigor 2023-02-11). Replacing raw materials by waste that the process
can valorise does not change the type. -/
def tipoAfterChange (before after : Circumstances) (onlyWasteSubstitution : Bool) : Nat :=
  if onlyWasteSubstitution then tipo before else tipo after

/-- n.º 7 prevails over n.º 2 d): a tipo-3 establishment stays tipo 3 even if the substitution brings a waste
operation that needs prior inspection. -/
theorem substitution_keeps_type3 :
    let before : Circumstances := ⟨false, false, false, false, false, false, false, false⟩
    let after : Circumstances := { before with wasteOpWithVistoria := true }
    tipo after = 1 ∧ tipoAfterChange before after true = 3 := by decide

/-! ## Anexo art. 17 — RJUE -/

structure UrbanCase where
  tipo : Nat
  urbanOpUnderPriorControl : Bool
  architectureApproved : Bool
  favourablePIP : Bool        -- informação prévia favorável, RJUE art. 14 n.º 2
  deriving Repr

/-- Source: DL 169/2012 [anexo] art. 17 n.º 2 (vigor 2015-06-01). For tipo 1 / 2 with an urban operation under prior
control, the installation title needs approval of the architecture project or a favourable PIP. -/
def urbanElementsOk (u : UrbanCase) : Bool :=
  !((u.tipo == 1 || u.tipo == 2) && u.urbanOpUnderPriorControl) || u.architectureApproved || u.favourablePIP

/-- Source: DL 169/2012 [anexo] art. 17 n.ºs 3-4 (vigor 2015-06-01). Delivery may be deferred to the end of the
title period; then the applicant is notified to deliver within a period of at most six months, failing which the
procedure may be declared deserted (CPA art. 132). `fixedMonths` is the period set in the notification. -/
def desertionPossible (fixedMonths monthsElapsed : Nat) (delivered : Bool) : Bool :=
  decide (fixedMonths ≤ 6) && !delivered && decide (fixedMonths < monthsElapsed)

theorem no_desertion_before_fixed_period (f m : Nat) (d : Bool) (hfm : m ≤ f) : desertionPossible f m d = false := by
  simp [desertionPossible]; omega

/-- Source: DL 169/2012 [anexo] art. 17 n.º 5 (vigor 2015-06-01). A tipo-3 MCP involving an urban operation under prior
control can be filed only after the autorização de utilização or the certificate of its tacit grant. -/
def mcpAdmissible (tipo : Nat) (urbanOp useAuthorisation : Bool) : Bool :=
  !(tipo == 3 && urbanOp) || useAuthorisation

/-- Source: DL 169/2012 [anexo] art. 17 n.º 7 (vigor 2015-06-01). No approval of the location for an establishment in an
area licensed or conceded for geological resources and related to that exploitation. -/
def locationApprovalNeeded (inGeologicalArea relatedToExploitation : Bool) : Bool :=
  !(inGeologicalArea && relatedToExploitation)

/-! ## Anexo art. 19-A — environmental regimes -/

/-- Source: DL 169/2012 [anexo] art. 19-A n.º 3 (vigor 2023-02-11). A tipo-3 establishment under environmental
licensing regimes (DL 75/2015) may start only after obtaining the TUA. -/
def tipo3MayStart (tipo : Nat) (envRegimes hasTUA : Bool) : Bool :=
  !(tipo == 3 && envRegimes) || hasTUA

/-- Source: DL 169/2012 [anexo] art. 19-A n.ºs 4-5 (vigor 2023-02-11). In an establishment with CAE 38 or 39 the
title is issued under the RGGR, after a binding opinion, and that title suffices for the industrial activity. -/
def rggrRoute (cae : Nat) : Bool := cae == 38 || cae == 39

/-- Source: DL 169/2012 [anexo] art. 19-A n.º 6 (vigor 2023-02-11). The binding opinion is unfavourable only if it is
both emitted and notified within 30 days and unfavourable; otherwise it counts as favourable. -/
def bindingOpinionFavourable (emittedDay notifiedDay : Option Nat) (favourable : Bool) : Bool :=
  match emittedDay, notifiedDay with
  | some e, some n => if e ≤ 30 ∧ n ≤ 30 then favourable else true
  | _, _ => true

theorem late_notification_is_favourable (e n : Nat) (hn : 30 < n) :
    bindingOpinionFavourable (some e) (some n) false = true := by
  simp [bindingOpinionFavourable]; omega

/-! ## Anexo art. 21 and 27 — liminary check -/

inductive Despacho | invite | reject
  deriving DecidableEq, Repr

inductive Instruction | regular | rejected
  deriving DecidableEq, Repr

/-- Generic liminary check: despacho at day `d` (from the pedido), corrections submitted at `c`, second rejection at
`r`. A late first despacho is ineffective; corrections must arrive within `corr` days of the invitation; the second
rejection must come within 5 days of the corrections. -/
def liminary (period corr : Nat) (desp : Option (Nat × Despacho)) (c r : Option Nat) : Instruction :=
  match desp with
  | none => .regular
  | some (d, k) =>
    if period < d then .regular
    else match k with
      | .reject => .rejected
      | .invite =>
        match c with
        | none => .rejected
        | some c =>
          if d + corr < c then .rejected
          else match r with
            | some r => if r ≤ c + 5 then .rejected else .regular
            | none => .regular

/-- Source: DL 169/2012 [anexo] art. 21 n.ºs 5-6 (vigor 1900-01-01). Liminary period: 15 days, 25 for RJAIA, RPAG or
REI. -/
def liminaryPeriod21 (rjaiaRpagRei : Bool) : Nat := if rjaiaRpagRei then 25 else 15

/-- Source: DL 169/2012 [anexo] art. 21 n.ºs 7-8 (vigor 1900-01-01). Last day for an entity to ask (once) for an
invitation or to back a rejection: day 10, or day 20 for RJAIA, RPAG or REI. -/
def entityRequestLimit21 (rjaiaRpagRei : Bool) : Nat := if rjaiaRpagRei then 20 else 10

/-- Source: DL 169/2012 [anexo] art. 21 n.ºs 5, 9-12 (vigor 1900-01-01). Outcome of the liminary check: 45 days to
correct, 5 days for the second check, regular instruction certified otherwise. -/
def art21Instruction (rjaiaRpagRei : Bool) (desp : Option (Nat × Despacho)) (c r : Option Nat) : Instruction :=
  liminary (liminaryPeriod21 rjaiaRpagRei) 45 desp c r

/-- Entities always have 5 days left to the coordinating entity after their own last day. -/
theorem entity_window_before_coordinator (b : Bool) :
    entityRequestLimit21 b + 5 = liminaryPeriod21 b := by cases b <;> rfl

/-- A despacho after the period never prevents regular instruction (n.º 9). -/
theorem late_despacho_ineffective (b : Bool) (d : Nat) (k : Despacho) (c r : Option Nat)
    (h : liminaryPeriod21 b < d) : art21Instruction b (some (d, k)) c r = .regular := by
  simp [art21Instruction, liminary, h]

/-- Source: DL 169/2012 [anexo] art. 27 n.ºs 4-8 (vigor 1900-01-01). Autorização prévia padronizada: verification and
forwarding within 5 days; despacho within 20 days (consultations) or 10; up to 20 days to correct; second check in 5. -/
def liminaryPeriod27 (consultations : Bool) : Nat := if consultations then 20 else 10

def forwardingLimit27 : Nat := 5

def art27Instruction (consultations : Bool) (desp : Option (Nat × Despacho)) (c r : Option Nat) : Instruction :=
  liminary (liminaryPeriod27 consultations) 20 desp c r

/-- Source: DL 169/2012 [anexo] art. 27 n.º 5 a) (vigor 1900-01-01). The decision period is suspended from the
invitation until the elements arrive or the 20-day correction period ends, whichever first. -/
def suspension27 (inviteDay : Nat) (receivedDay : Option Nat) : Nat :=
  match receivedDay with
  | some c => min (c - inviteDay) 20
  | none => 20

theorem suspension27_le (i : Nat) (c : Option Nat) : suspension27 i c ≤ 20 := by
  cases c <;> simp [suspension27]; omega

/-! ## Anexo art. 28 — pronouncements in the autorização prévia padronizada -/

/-- Source: DL 169/2012 [anexo] art. 28 n.º 1 (vigor 1900-01-01). No consultation when the pronouncement is covered by
the standard licence, or the request carries a still-valid title with unchanged premises, or an accredited conformity
report in OSH and food safety. -/
def consultation28 (coveredByStandard validTitleUnchanged accreditedReport : Bool) : Bool :=
  !(coveredByStandard || validTitleUnchanged || accreditedReport)

/-- Source: DL 169/2012 [anexo] art. 28 n.ºs 2, 3, 5 (vigor 1900-01-01). The entity pronounces within 20 days of
receipt of the elements, suspended between its request (by day 10) and receipt of the additional elements or of
the refusal. Returns the last day, counted from the pedido. -/
def pronouncementEnd28 (receiptDay suspendedDays : Nat) : Nat := receiptDay + 20 + suspendedDays

def entityRequestOk28 (receiptDay requestDay : Nat) : Bool := decide (requestDay ≤ receiptDay + 10)

/-- With elements forwarded on time (art. 27 n.º 4), any admissible entity request reaches the coordinating entity
by day 15, within its own 20-day despacho period of art. 27 n.º 5. -/
theorem entity_request_within_coordinator_period (receipt req : Nat) (h1 : receipt ≤ forwardingLimit27)
    (h2 : entityRequestOk28 receipt req = true) : req ≤ 15 ∧ req < liminaryPeriod27 true := by
  simp [entityRequestOk28, forwardingLimit27, liminaryPeriod27] at *; omega

/-! ## Anexo art. 22 — meeting -/

/-- Source: DL 169/2012 [anexo] art. 22 n.ºs 1-2 (vigor 1900-01-01). Whether a meeting takes place: at the coordinating
entity's discretion, never when every consultation is dispensed under art. 23 n.º 3. -/
def meetingHeld (convenient allDispensed : Bool) : Bool := convenient && !allDispensed

/-- Source: DL 169/2012 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Convene within 5 days; meeting by day 20 (RJAIA or
RPAG) or 10. -/
def meetingLimit (rjaiaOrRpag : Bool) : Nat := if rjaiaOrRpag then 20 else 10

def meetingValid (rjaiaOrRpag : Bool) (convDay meetDay : Nat) : Bool :=
  decide (convDay ≤ 5) && decide (convDay ≤ meetDay) && decide (meetDay ≤ meetingLimit rjaiaOrRpag)

/-- The meeting is always due before the art. 21 liminary deadline, for every combination of regimes. -/
theorem meeting_before_liminary (rjaiaOrRpag rei : Bool) :
    meetingLimit rjaiaOrRpag < liminaryPeriod21 (rjaiaOrRpag || rei) := by
  cases rjaiaOrRpag <;> cases rei <;> decide

/-! ## Anexo art. 24 — installation title -/

/-- Per entity: its trigger is the insertion if timely, else the end of its period (tacit pronouncement). -/
def entityTrigger (deadline : Nat) (insertedAt : Option Nat) : Nat :=
  match insertedAt with
  | some d => if d ≤ deadline then d else deadline
  | none => deadline

theorem entityTrigger_le (dl : Nat) (i : Option Nat) : entityTrigger dl i ≤ dl := by
  cases i <;> simp [entityTrigger]; split <;> omega

/-- Source: DL 169/2012 [anexo] art. 24 n.º 3 (vigor 2023-02-11). The installation title is issued within 10 days of
the last insertion or of the end of the period of the silent entities. -/
def installationTitleDue (es : List (Nat × Option Nat)) : Nat :=
  es.foldr (fun e acc => max (entityTrigger e.1 e.2) acc) 0 + 10

theorem installation_title_bound (es : List (Nat × Option Nat)) :
    installationTitleDue es ≤ annexIVDeadline (es.map (·.1)) + 10 := by
  unfold installationTitleDue
  suffices h : es.foldr (fun e acc => max (entityTrigger e.1 e.2) acc) 0 ≤ annexIVDeadline (es.map (·.1)) by omega
  induction es with
  | nil => simp [annexIVDeadline]
  | cons a t ih =>
    simp only [List.foldr, List.map, annexIVDeadline] at *
    have := entityTrigger_le a.1 a.2
    omega

/-- Causes of non-issuance of art. 24 n.º 4 (al. f) and g) revoked). -/
structure InstallationBlocks where
  diaUnfavourable : Bool          -- a)
  envLicenceRefused : Bool        -- b)
  safetyReportRefused : Bool      -- c)
  gheTitleRefused : Bool          -- d)
  waterTitleRefused : Bool        -- e)
  vetNumberUnfavourable : Bool    -- h) (only an unfavourable decision)
  tearRefused : Bool              -- j)
  deriving Repr

/-- Source: DL 169/2012 [anexo] art. 24 n.ºs 4-5 (vigor 2023-02-11). The installation title is issued unless a cause of
n.º 4 applies, including (i)) failure of the art. 17 n.º 2 elements; pending n.º 5 decisions do not block it. -/
def installationTitleIssued (b : InstallationBlocks) (u : UrbanCase) : Bool :=
  !(b.diaUnfavourable || b.envLicenceRefused || b.safetyReportRefused || b.gheTitleRefused ||
    b.waterTitleRefused || b.vetNumberUnfavourable || b.tearRefused || !urbanElementsOk u)

/-! ## Anexo art. 25-A — vistoria -/

/-- Source: DL 169/2012 [anexo] art. 25-A n.ºs 1-3 (vigor 1900-01-01). Vistoria within 30 days of the pedido of the
exploration title, notified at least 10 days ahead; on fixed days (single day) or within a window of at most one
week (calendar days, `windowCalDays`). -/
def vistoriaValid (noticeDay startDay endDay windowCalDays : Nat) (fixedDays : Bool) : Bool :=
  decide (endDay ≤ 30) && decide (noticeDay + 10 ≤ startDay) && decide (startDay ≤ endDay) &&
    (if fixedDays then decide (startDay = endDay) else decide (windowCalDays ≤ 7))

theorem notice_by_day_20 (n s e w : Nat) (f : Bool) (h : vistoriaValid n s e w f = true) : n ≤ 20 := by
  simp [vistoriaValid] at h; omega

/-- Source: DL 169/2012 [anexo] art. 25-A n.ºs 4 and 11 (vigor 1900-01-01). If the vistoria is not held within 30 days
for reasons not imputable to the applicant, the fee is refunded and accredited entities may be used. Returns
(refund, accreditedAllowed). -/
def vistoriaMissed (heldDay : Option Nat) (imputableToApplicant : Bool) (today : Nat) : Bool × Bool :=
  let missed := match heldDay with
    | some d => decide (30 < d)
    | none => decide (30 < today)
  let r := missed && !imputableToApplicant
  (r, r)

/-- Source: DL 169/2012 [anexo] art. 25-A n.ºs 10 and 12 (vigor 1900-01-01). The auto (or the accredited entity's
result) is submitted on the last day of the vistoria or within the 5 following days. -/
def reportDeadline25A (lastVistoriaDay : Nat) : Nat := lastVistoriaDay + 5

/-! ## Anexo art. 25-B — exploration title -/

/-- Source: DL 169/2012 [anexo] art. 25-B n.º 3 (vigor 2023-02-11). Licences needed for exploration are due 10 days
after the vistoria. -/
def licencesDue (vistoriaDay : Nat) : Nat := vistoriaDay + 10

/-- With a timely vistoria, every licence for exploration is due by day 40 from the pedido of the exploration title. -/
theorem licences_by_day_40 (n s e w : Nat) (f : Bool) (h : vistoriaValid n s e w f = true) :
    licencesDue e ≤ 40 := by
  simp [vistoriaValid, licencesDue] at *; omega

structure ExplorationFacts where
  nonconformity : Bool            -- with conditions or the installation title
  relevantEnough : Bool           -- n.º 6 a): relevance stated in the auto / report
  correctable : Bool              -- n.º 4: "passíveis de correção em prazo razoável"
  envLicenceRefused : Bool        -- b)
  gheTitleRefused : Bool          -- c)
  waterTitleRefused : Bool        -- d)
  vetNumberMissingOrUnfavourable : Bool  -- f): "falta de decisão ou decisão desfavorável"
  tearRefusedOrBreached : Bool    -- g)
  deriving Repr

inductive ExplorationTitle | issued | conditional | refused
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 25-B n.ºs 2, 4-6 (vigor 2023-02-11). Exploration title: refused on an n.º 6
cause, conditional on correctable nonconformities, issued otherwise. -/
def explorationTitle (x : ExplorationFacts) : ExplorationTitle :=
  if (x.nonconformity && x.relevantEnough) || x.envLicenceRefused || x.gheTitleRefused ||
      x.waterTitleRefused || x.vetNumberMissingOrUnfavourable || x.tearRefusedOrBreached then .refused
  else if x.nonconformity && x.correctable then .conditional
  else .issued

/-- Silence on the veterinary control number blocks the exploration title despite the tacit rule of art. 16 n.º 3
(which art. 16 n.º 4 subordinates to the SIR causes of non-issuance); for the installation title it does not. -/
theorem ncv_silence_blocks_exploration (x : ExplorationFacts) (u : UrbanCase)
    (h : x.vetNumberMissingOrUnfavourable = true) (hu : urbanElementsOk u = true) :
    explorationTitle x = .refused ∧
    installationTitleIssued ⟨false, false, false, false, false, false, false⟩ u = true := by
  simp [explorationTitle, installationTitleIssued, h, hu]

/-- Source: DL 169/2012 [anexo] art. 25-B n.ºs 1, 8-9 (vigor 2023-02-11). Exploration may start on `startDay` if the
title (issued or conditional) exists, the art. 4 n.º 1 insurance is contracted, and the start was notified at least
5 days before. -/
def mayStart (title : ExplorationTitle) (titleDay startDay noticeDay : Nat) (insured : Bool) : Bool :=
  title != .refused && insured && decide (titleDay ≤ startDay) && decide (noticeDay + 5 ≤ startDay)

theorem earliest_start (t : ExplorationTitle) (td sd nd : Nat) (h : mayStart t td sd nd true = true) :
    max td (nd + 5) ≤ sd := by
  simp [mayStart] at h; omega

end Law.Acts.DL_169_2012.P013
