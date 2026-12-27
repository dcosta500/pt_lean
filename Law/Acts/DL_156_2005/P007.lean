import Law.Prazos.Auxiliares

/-!
# DL 156/2005 (livro de reclamações), batch 007

## Articles formalized
3 (duties of the supplier: physical book, immediate and free access, notice, 3-year archive, sending of originals;
no excuse for a missing book; no alternative means or identification first; police; 15 working days for essential
public services), 5 (sending the original sheet within 15 working days to the right entity; attachments; duplicate
and triplicate; the consumer's own route), 5.º-A (electronic sending, 3-year archive, paper fallback), 5.º-B
(electronic format: website / e-mail duties, 15 working days answer, physical book still required), 8 (new book
after closure, loss or misplacement; 5 working days notice; changes that need only an INCM annotation), 9.º-A
(prior warning with 90 consecutive days before proceedings for 5.º-B n.os 1-3), 11 (which authority supervises,
instructs and fines, per item of the annex; sanctioning substitutes; ASAE residual competence).

## Modelling choices and readings
* Every period is counted from its dates. The act says how: «dias úteis» in arts. 3 n.º 5, 5 n.º 1,
  5.º-B n.º 4 and 8 n.º 2 (Monday to Friday, without the national holidays; regional and municipal
  holidays are not in the calendar), and «90 dias consecutivos» in art. 9.º-A n.º 1.
* Art. 9.º-A n.º 1: «consecutivos» says that every day counts, not that the end stays on a Sunday or
  holiday. It passes to the next working day (Código Civil, art. 279 e)). The other reading, in
  which the 90th day is always the last, is not used. Until that day there is no breach to prosecute
  (`afterWarning`, `no_proceedings_before_end`).
* Art. 8 n.º 2 does not say when the five days start. They are counted from the loss or
  misplacement; the other reading counts them from the day the supplier learns of it.
* Art. 3 n.º 1 d): the three years are a duration, so their end does not pass.
* Facts left to judgment ("local bem visível", "indisponibilidade técnica") are `Bool` inputs.
* Art. 5 n.º 1 lets a special law fix a "prazo distinto" (longer or shorter); art. 5.º-B n.º 4 only a "prazo
  inferior"; art. 5.º-A n.º 3 only a "prazo superior". The three overrides are encoded as written
  (`sendDeadline`, `answerDeadline5B`, `archiveYears5A`); `deadline5B_le_15` and `sendDeadline_can_exceed_15`
  show the asymmetry.
* Art. 5 n.º 1 a) sends annex suppliers to the entity "identificada no artigo 11.º"; since art. 11 n.º 1 covers
  every item of the annex (`art11_exactly_one`), alínea a) always yields a sector entity for annex suppliers.
  The consumer's route in n.º 6 coincides with the supplier's route in n.º 1 (`consumer_route_eq_supplier_route`).
* Art. 11: the annex items are encoded as (number, alínea) with alínea 0 for numbers without letters and 1 = a), 2 =
  b), ... Numbers 12 and 18 have alíneas but art. 11 cites them whole. Each alínea of art. 11 n.º 1 is encoded as a
  separate predicate (`listedBy`); every valid annex item is listed by exactly one of them (`art11_exactly_one`).
* Art. 11 n.º 1 n), second limb (cessionário under the RCGCB, on matters of that regime) also names the Banco de
  Portugal for items already given to another authority: read literally the two alíneas overlap
  (`art11_cessionario_overlap`). We read it as a special rule that prevails (`competentEntity`).
* Art. 11 n.º 2 is encoded as a substitution: the IRN's cases are fined by the IGSJ, the OMV's by the ASAE.
* Art. 9.º-A n.º 3 excludes only "o disposto nos números anteriores"; the RJCE's own warning cases stay
  (`warningRequired`).

## Notes (not findings)
* Art. 5.º-B n.º 1 says the electronic format is held "nos termos previstos nos n.os 2 e 3 do artigo 9.º", but art. 9
  n.os 2 and 3 classify contraordenações (read from the DB). The cross-reference is wrong, but the obligation to hold
  the electronic format stands on its own, so no rule is lost.
* Art. 11 n.º 1 a) reads "no n.os 5 do anexo": a drafting slip.
* Art. 11 assigns no authority for a supplier outside the annex that does have a sector regulator or market control
  entity: n.º 1 covers only annex items and n.º 3 only the case without such an entity
  (`art11_nonAnnex_regulated_unassigned`). Presumably the regulator's own statute applies; not claimed as a finding.
* Art. 3 n.º 5 (15 working days for essential public services, physical book) and art. 5.º-B n.º 4 (15 working days,
  electronic format, only shorter special deadlines) agree: the 5.º-B deadline never exceeds the art. 3 n.º 5 one.

## Findings
None.

## Left out
Art. 12 (RTIC: organisational) is triaged. Art. 5.º-A n.º 4 (acknowledgement of receipt) and art. 3 n.º 4 (police)
are encoded only as Boolean entitlements/duties. The distribution of fines (11 n.º 4) points to the RJCE.
-/

namespace Law.Acts.DL_156_2005.P007

open Law
open Law.Prazos (addMonths calendario dentroDeDiasUteis dentroDeUteis emFalta fimDiasUteis
  fimDoPrazo nada_em_falta_no_prazo)

/-! ## Art. 3 -/

/-- What a supplier does with respect to its physical complaints book. -/
structure BookConduct where
  hasBookOnPremises : Bool
  /-- handed over at once when the consumer asked (subject to the queue / priority rules); `true`
  when nobody asked for the book -/
  givenImmediately : Bool
  givenFree : Bool
  /-- notice i) «Este estabelecimento dispõe de livro de reclamações» posted, visible, legible -/
  noticeBookPosted : Bool
  /-- notice ii) with the full identification and address of the competent entity -/
  noticeEntityPosted : Bool
  /-- every closed book still within 3 years of its closure is kept in an organised archive -/
  closedBooksArchived : Bool
  /-- originals and the art. 5 n.º 2 attachments sent -/
  originalsSent : Bool
  deriving Repr

/-- Source: DL 156/2005 [decreto] art. 3 n.º 1 (vigor 2017-07-01). The five duties a) to e) of the supplier. -/
def art3_1_compliant (c : BookConduct) : Bool :=
  c.hasBookOnPremises && c.givenImmediately && c.givenFree &&
  c.noticeBookPosted && c.noticeEntityPosted && c.closedBooksArchived && c.originalsSent

/-- Source: DL 156/2005 [decreto] art. 3 n.º 1 d) (vigor 2017-07-01). A closed book is kept up to
and including the third anniversary of its closure ("período mínimo de três anos"). -/
def mustKeepClosedBook (closure today : Date) : Bool := decide (today ≤ addMonths closure 36)

example : [10, 11].map (fun d => mustKeepClosedBook ⟨2023, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Excuses a supplier might offer for not having the book where it was asked for. -/
inductive Excuse where
  | none
  | availableInOtherEstablishment
  | electronicFormatAvailable
  deriving DecidableEq, Repr

/-- Source: DL 156/2005 [decreto] art. 3 n.º 2 (vigor 2017-07-01). A missing book is a breach "em caso algum"
justified by availability elsewhere or by the electronic format: the excuse is ignored. -/
def missingBookBreach (hasBookHere : Bool) (_excuse : Excuse) : Bool := !hasBookHere

theorem excuse_never_cures (e : Excuse) : missingBookBreach false e = true := rfl

/-- Source: DL 156/2005 [decreto] art. 3 n.º 3 (vigor 2017-07-01). Breach: imposing another means before handing
over the book, or making the complaint conditional (e.g. on the consumer identifying himself). -/
def art3_3_breach (alternativeImposedBeforeBook conditionImposed : Bool) : Bool :=
  alternativeImposedBeforeBook || conditionImposed

/-- Source: DL 156/2005 [decreto] art. 3 n.º 4 (vigor 2017-07-01). The consumer may call the police when the book
is not handed over immediately. -/
def mayCallPolice (givenImmediately : Bool) : Bool := !givenImmediately

/-- Source: DL 156/2005 [decreto] art. 3 n.º 5 (vigor 2017-07-01). An essential public service provider (Lei 23/96)
answers within at most 15 working days from the complaint written in the book. -/
def essentialServiceAnswerOnTime (complaint answer : Date) : Bool :=
  dentroDeDiasUteis calendario.biz complaint 15 answer

/-- From Monday, 2 March 2026, the 15 working days end on Monday the 23rd. -/
example : [23, 24].map (fun d => essentialServiceAnswerOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 5 -/

/-- Source: DL 156/2005 [decreto] art. 5 n.º 1 (vigor 2017-07-01). Deadline (working days) to send the original
sheet: 15, unless a special law sets a different one (longer or shorter). -/
def sendDeadline (special : Option Nat) : Nat := special.getD 15

theorem sendDeadline_can_exceed_15 : ∃ s, sendDeadline (some s) > 15 := ⟨16, by decide⟩

/-- Who receives the original sheet. -/
inductive Recipient where
  /-- the market control entity or sector regulator (for annex suppliers, the one of art. 11) -/
  | sectorEntity
  /-- the entity that issues the accreditation -/
  | accreditationEntity
  | asae
  deriving DecidableEq, Repr

/-- Source: DL 156/2005 [decreto] art. 5 n.º 1 a)-d) (vigor 2017-07-01). Routing of the original sheet.
`hasSectorEntity`: a competent market control entity or sector regulator exists; `accredited`: the supplier is
subject to accreditation. Annex suppliers always have an art. 11 entity (`art11_exactly_one`). -/
def supplierRecipient (inAnnex hasSectorEntity accredited : Bool) : Recipient :=
  if inAnnex then .sectorEntity
  else if hasSectorEntity then .sectorEntity
  else if accredited then .accreditationEntity
  else .asae

/-- Source: DL 156/2005 [decreto] art. 5 n.º 6 (vigor 2017-07-01). Where the consumer may send the duplicate. -/
def consumerRecipient (inAnnex hasSectorEntity accredited : Bool) : Recipient :=
  if inAnnex || hasSectorEntity then .sectorEntity
  else if accredited then .accreditationEntity
  else .asae

theorem consumer_route_eq_supplier_route (a h c : Bool) :
    consumerRecipient a h c = supplierRecipient a h c := by
  cases a <;> cases h <;> cases c <;> rfl

/-- Source: DL 156/2005 [decreto] art. 5 n.º 2 (vigor 2017-07-01). The original must go with the answer already
sent (if any) and with the advertisement (if the complaint is about advertising). -/
def attachmentsComplete (answerSent answerAttached aboutAdvertising adAttached : Bool) : Bool :=
  (!answerSent || answerAttached) && (!aboutAdvertising || adAttached)

/-- Source: DL 156/2005 [decreto] art. 5 n.º 4 (vigor 2017-07-01) and art. 5 n.º 5. The duplicate is handed to the
consumer, or archived with a note of refusal if he refuses it; the triplicate stays in the book. -/
def duplicateDutyMet (consumerRefused handedOver archivedWithNote triplicateKept : Bool) : Bool :=
  triplicateKept && (if consumerRefused then archivedWithNote else handedOver)

/-- Source: DL 156/2005 [decreto] art. 5 n.º 1 (vigor 2017-07-01). The original of the sheet filled
in on the day `complaint` was sent on time. -/
def sentOnTime (special : Option Nat) (complaint sent : Date) : Bool :=
  dentroDeDiasUteis calendario.biz complaint (sendDeadline special) sent

/-- The Saturday after the last working day is already late: a special period of 14 working days
from Monday, 2 March 2026, ends on Friday the 20th. -/
example : [20, 21].map (fun d => sentOnTime (some 14) ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 5.º-A -/

/-- Source: DL 156/2005 [decreto] art. 5-A n.º 1 (vigor 2017-07-01), with n.ºs 2 and 5. Paper sending is allowed
unless the entity has made electronic sending mandatory, and always when electronic sending is technically
unavailable. -/
def paperAllowed (electronicMandated technicallyUnavailable : Bool) : Bool :=
  !electronicMandated || technicallyUnavailable

/-- Source: DL 156/2005 [decreto] art. 5-A n.º 2 (vigor 2017-07-01), with n.º 5. Electronic sending is always an
option while it is technically available. -/
def electronicAllowed (technicallyUnavailable : Bool) : Bool := !technicallyUnavailable

/-- Source: DL 156/2005 [decreto] art. 5-A n.º 5 (vigor 2017-07-01). Paper fallback within the art. 5 n.º 1
deadline. -/
def fallbackOnTime (special : Option Nat) (complaint sent : Date) : Bool :=
  sentOnTime special complaint sent

/-- Some way of sending is always open (n.ºs 1, 2 and 5). -/
theorem some_mode_open (m u : Bool) : paperAllowed m u || electronicAllowed u := by
  cases m <;> cases u <;> rfl

/-- Source: DL 156/2005 [decreto] art. 5-A n.º 3 (vigor 2017-07-01). Years the originals and proofs of electronic
sending are archived: 3, unless special law fixes a longer period. -/
def archiveYears5A (special : Option Nat) : Nat :=
  match special with
  | some s => max 3 s
  | none => 3

theorem archiveYears5A_ge_3 (s : Option Nat) : 3 ≤ archiveYears5A s := by
  cases s <;> simp [archiveYears5A] <;> omega

/-! ## Art. 5.º-B -/

/-- Source: DL 156/2005 [decreto] art. 5-B n.º 2 (vigor 1900-01-01), with n.º 3. With a website: show access to the
Plataforma Digital prominently; without one: hold an e-mail address for complaints. -/
def onlineDutiesMet (hasWebsite platformLinkShown hasEmail : Bool) : Bool :=
  if hasWebsite then platformLinkShown else hasEmail

/-- Source: DL 156/2005 [decreto] art. 5-B n.º 4 (vigor 1900-01-01). Answer to an electronic complaint within at
most 15 working days, unless a special law sets a shorter deadline. -/
def answerDeadline5B (special : Option Nat) : Nat :=
  match special with
  | some s => min 15 s
  | none => 15

theorem deadline5B_le_15 (s : Option Nat) : answerDeadline5B s ≤ 15 := by
  cases s <;> simp [answerDeadline5B] <;> omega

/-- Source: DL 156/2005 [decreto] art. 5-B n.º 4 (vigor 1900-01-01). The electronic complaint was
answered on time. -/
def answeredOnTime5B (special : Option Nat) (complaint answer : Date) : Bool :=
  dentroDeDiasUteis calendario.biz complaint (answerDeadline5B special) answer

/-- An electronic answer in time is also within the art. 3 n.º 5 period for essential services. -/
theorem deadline5B_within_art3_5 (s : Option Nat) (complaint answer : Date)
    (h : answeredOnTime5B s complaint answer = true) :
    essentialServiceAnswerOnTime complaint answer = true := by
  have := deadline5B_le_15 s
  simp only [answeredOnTime5B, essentialServiceAnswerOnTime, dentroDeDiasUteis, dentroDeUteis,
    decide_eq_true_eq] at *
  omega

/-- Source: DL 156/2005 [decreto] art. 5-B n.º 6 (vigor 1900-01-01). The physical book is required in every
establishment of art. 2 n.º 1, whether or not the electronic format exists. -/
def physicalBookRequired (art2_1Establishment _hasElectronic : Bool) : Bool := art2_1Establishment

theorem electronic_does_not_replace_physical (e : Bool) : physicalBookRequired true e = true := rfl

/-! ## Art. 8 -/

inductive BookEvent where
  | closed | lost | misplaced | addressChange | activityOrCAEChange | nameChange
  deriving DecidableEq, Repr

/-- Source: DL 156/2005 [decreto] art. 8 n.º 1 (vigor 2017-07-01), with n.º 4. Closure, loss or misplacement oblige
the supplier to acquire a new book; address, activity/CAE or name changes do not. -/
def mustAcquireNewBook : BookEvent → Bool
  | .closed | .lost | .misplaced => true
  | _ => false

/-- Source: DL 156/2005 [decreto] art. 8 n.º 2 (vigor 2017-07-01). Last day of the written notice to
the regulator / market control entity: 5 working days, only on loss or misplacement. -/
def regulatorNoticeDeadline (event : BookEvent) (day : Date) : Option Date :=
  match event with
  | .lost | .misplaced => some (fimDiasUteis day 5)
  | _ => none

example : regulatorNoticeDeadline .lost ⟨2026, 3, 2⟩ = some ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 156/2005 [decreto] art. 8 n.º 3 (vigor 2017-07-01). While without a book after closure, loss or
misplacement, the supplier must tell consumers which entity takes complaints. -/
def mustInformConsumers (e : BookEvent) (stillWithoutBook : Bool) : Bool :=
  mustAcquireNewBook e && stillWithoutBook

/-- Source: DL 156/2005 [decreto] art. 8 n.º 5 (vigor 2017-07-01). Changes of n.º 4 are communicated electronically
to INCM for annotation in the book. -/
def mustNotifyINCM : BookEvent → Bool
  | .addressChange | .activityOrCAEChange | .nameChange => true
  | _ => false

/-- Every event triggers exactly one of: a new book, or an INCM annotation. -/
theorem newBook_xor_annotation (e : BookEvent) : mustAcquireNewBook e = !mustNotifyINCM e := by
  cases e <;> rfl

/-- A closed (full) book needs a new one but no notice to the regulator. -/
theorem closure_no_regulator_notice (day : Date) :
    mustAcquireNewBook .closed = true ∧ regulatorNoticeDeadline .closed day = none := ⟨rfl, rfl⟩

/-! ## Art. 9.º-A -/

/-- Source: DL 156/2005 [decreto] art. 9-A n.º 1 (vigor 2021-07-28), with n.º 3. A warning must precede
proceedings in the RJCE's own cases, or for a breach of art. 5.º-B n.os 1-3 by a provider that is not an essential
public service provider. -/
def warningRequired (rjceCase breach5B_1to3 essentialService : Bool) : Bool :=
  rjceCase || (breach5B_1to3 && !essentialService)

/-- Outcome after the warning; `pending` while the offender may still comply. -/
inductive Outcome where
  | pending | archive | proceedings
  deriving DecidableEq, Repr

/-- Source: DL 156/2005 [decreto] art. 9-A n.º 1 (vigor 2021-07-28). Last day to comply: 90
consecutive days after the notice of the warning. -/
def complianceDeadline (warning : Date) : Date := fimDoPrazo warning 90

/-- Source: DL 156/2005 [decreto] art. 9-A n.º 2 (vigor 2021-07-28), with n.º 1. On the day `today`:
proceedings once the last day has passed without compliance, archive if the offender complied. -/
def afterWarning (warning today : Date) (complied : Option Date) : Outcome :=
  if emFalta (complianceDeadline warning) today complied then .proceedings
  else if complied.any (fun c => decide (c ≤ today)) then .archive
  else .pending

/-- The day after the warning nothing is decided yet. The 90th day from 2 March 2026 is Sunday, 31
May: whoever complies on Monday is in time, and on Tuesday is not. -/
example : afterWarning ⟨2026, 3, 2⟩ ⟨2026, 3, 3⟩ none = .pending ∧
    [1, 2].map (fun d => afterWarning ⟨2026, 3, 2⟩ ⟨2026, 6, 2⟩ (some ⟨2026, 6, d⟩)) =
      [.archive, .proceedings] ∧
    [1, 2].map (fun d => afterWarning ⟨2026, 3, 2⟩ ⟨2026, 6, d⟩ none) =
      [.pending, .proceedings] := by
  decide +kernel

/-- No proceedings while the offender still has time to comply. -/
theorem no_proceedings_before_end (warning today : Date) (complied : Option Date)
    (h : ¬ complianceDeadline warning < today) :
    afterWarning warning today complied ≠ .proceedings := by
  rw [afterWarning, nada_em_falta_no_prazo _ _ _ h]
  cases complied.any (fun c => decide (c ≤ today)) <;> simp

/-- An essential public service provider gets no 9.º-A warning for a 5.º-B breach (outside RJCE cases). -/
theorem essential_no_warning : warningRequired false true true = false := rfl

/-! ## Art. 11 -/

inductive Entity where
  | ASAE | IGAC | IRN | AMT | IMPIC | Capitania | SRIJ | OMV | ERSE | ANACOM | ERSAR | ANAC | ISS | BdP
  | ASF | CMVM | IGEC | ERS | INFARMED | IGSJ
  deriving DecidableEq, Repr

def allEntities : List Entity :=
  [.ASAE, .IGAC, .IRN, .AMT, .IMPIC, .Capitania, .SRIJ, .OMV, .ERSE, .ANACOM, .ERSAR, .ANAC, .ISS, .BdP,
   .ASF, .CMVM, .IGEC, .ERS, .INFARMED, .IGSJ]

/-- An item of the annex: number and alínea (0 = none, 1 = a), 2 = b), ...). -/
structure AnnexItem where
  num : Nat
  al : Nat
  deriving DecidableEq, Repr

/-- Source: DL 156/2005 [anexo] art. Anexo I (vigor 2026-05-27). Number of alíneas of each number of the annex. -/
def annexAlineas : Nat → Nat
  | 1 => 14 | 2 => 9 | 3 => 8 | 10 => 7 | 11 => 5 | 12 => 7 | 18 => 4 | _ => 0

/-- Source: DL 156/2005 [anexo] art. Anexo I (vigor 2026-05-27). The items that exist in the annex (n.os 1-19). -/
def AnnexItem.valid (i : AnnexItem) : Bool :=
  1 ≤ i.num && i.num ≤ 19 &&
  (if annexAlineas i.num = 0 then i.al == 0 else 1 ≤ i.al && i.al ≤ annexAlineas i.num)

/-- Source: DL 156/2005 [decreto] art. 11 n.º 1 a)-s) (vigor 2025-12-10). Each alínea of n.º 1 as written (first
limb of n) only: annex n.º 13). -/
def listedBy : Entity → AnnexItem → Bool
  | .ASAE, i => (i.num == 1 && 1 ≤ i.al && i.al ≤ 11) || (i.num == 3 && 1 ≤ i.al && i.al ≤ 6) || i.num == 5
  | .IGAC, i => (i.num == 1 && i.al == 13) || i.num == 4
  | .IRN, i => i.num == 1 && i.al == 14
  | .AMT, i => (i.num == 1 && i.al == 12) || i.num == 6 || (i.num == 11 && 1 ≤ i.al && i.al ≤ 4)
  | .IMPIC, i => i.num == 2 && 1 ≤ i.al && i.al ≤ 9
  | .Capitania, i => i.num == 3 && i.al == 8
  | .SRIJ, i => i.num == 8
  | .OMV, i => i.num == 9
  | .ERSE, i => i.num == 7 || (i.num == 10 && (i.al == 2 || i.al == 3))
  | .ANACOM, i => i.num == 10 && (i.al == 4 || i.al == 5)
  | .ERSAR, i => i.num == 10 && (i.al == 1 || i.al == 6 || i.al == 7)
  | .ANAC, i => i.num == 11 && i.al == 5
  | .ISS, i => i.num == 12
  | .BdP, i => i.num == 13
  | .ASF, i => i.num == 14
  | .CMVM, i => i.num == 15
  | .IGEC, i => i.num == 16 || i.num == 17
  | .ERS, i => (i.num == 3 && i.al == 7) || i.num == 18
  | .INFARMED, i => i.num == 19
  | .IGSJ, _ => false

theorem art11_exactly_one_bounded :
    ∀ n < 20, ∀ a < 15, (AnnexItem.valid ⟨n, a⟩ = true →
      (allEntities.filter (fun e => listedBy e ⟨n, a⟩)).length = 1) := by
  decide

/-- Art. 11 n.º 1 gives every item of the annex to exactly one authority: no gap, no overlap. -/
theorem art11_exactly_one (i : AnnexItem) (h : i.valid = true) :
    (allEntities.filter (fun e => listedBy e i)).length = 1 := by
  have hb : i.num < 20 ∧ i.al < 15 := by
    obtain ⟨n, a⟩ := i
    simp only [AnnexItem.valid, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨_, h2⟩, h3⟩ := h
    refine ⟨by simpa using (by omega : n < 20), ?_⟩
    simp only at h2 h3 ⊢
    split at h3
    · simp at h3; omega
    · simp only [Bool.and_eq_true, decide_eq_true_eq] at h3
      have : annexAlineas n ≤ 14 := by
        unfold annexAlineas; split <;> omega
      omega
  exact art11_exactly_one_bounded i.num hb.1 i.al hb.2 h

/-- Source: DL 156/2005 [decreto] art. 11 n.º 1 n) (vigor 2025-12-10). The Banco de Portugal's second limb: an
annex supplier that is a cessionário under the RCGCB, on matters of that regime. -/
def listedByFull (e : Entity) (i : AnnexItem) (cessionarioRCGCB : Bool) : Bool :=
  listedBy e i || (e == .BdP && cessionarioRCGCB && i.valid)

/-- Read literally, alínea n) second limb overlaps the other alíneas: e.g. a retailer (annex 1 a)) that is a
cessionário is listed under both a) (ASAE) and n) (BdP). -/
theorem art11_cessionario_overlap :
    listedByFull .ASAE ⟨1, 1⟩ true = true ∧ listedByFull .BdP ⟨1, 1⟩ true = true := ⟨rfl, rfl⟩

/-- Source: DL 156/2005 [decreto] art. 11 n.º 1 (vigor 2025-12-10). Competent authority for an annex
item, reading the cessionário limb of n) as a special rule that prevails. Outside the annex there is
none: n) too asks for a supplier «constante desse anexo». -/
def competentEntity (i : AnnexItem) (cessionarioRCGCB : Bool) : Option Entity :=
  if !i.valid then none
  else if cessionarioRCGCB then some .BdP
  else allEntities.find? (fun e => listedBy e i)

example : competentEntity ⟨99, 0⟩ true = none ∧ competentEntity ⟨1, 1⟩ true = some .BdP ∧
    competentEntity ⟨1, 1⟩ false = some .ASAE := by decide

/-- Source: DL 156/2005 [decreto] art. 11 n.º 2 (vigor 2025-12-10). Where the instructing entity has no sanctioning
powers: IRN's cases are fined by the IGSJ, the OMV's by the ASAE. -/
def sanctioningEntity : Entity → Entity
  | .IRN => .IGSJ
  | .OMV => .ASAE
  | e => e

/-- Source: DL 156/2005 [decreto] art. 11 n.º 3 (vigor 2025-12-10). Outside the annex, the ASAE is competent only
when there is neither a market control entity nor a sector regulator; otherwise art. 11 names no one. -/
def competentNonAnnex (hasSectorEntity : Bool) : Option Entity :=
  if hasSectorEntity then none else some .ASAE

theorem art11_nonAnnex_regulated_unassigned : competentNonAnnex true = none := rfl

end Law.Acts.DL_156_2005.P007
