import Law.Common
import Law.Prazos.Counting

/-!
# DL 72/2023 (Sistema Nacional de Informação Cadastral, cadastro predial), batch 013

## Articles formalized
art. 10 (electronic means: document dispensation on consent, log retention of at least 10 years), 12 (certified
ficha de prédio cadastrado valid for at most six months from issue, no reclamação or recurso), 20 (mera comunicação
prévia of legal persons: immediate effect, 8-day payment or caducidade, five-year habilitation from payment renewed
by renewal payment, 60-day communication of cessation), 30 (prédios não cadastrados: the seven situations, 60-day
execução simples on geometry changes, 60 working days for owner changes of prédios omissos no registo, IRN 30 days,
RGG barred), 31 (cadastro transitório: non-harmonised prédios are cadastrados, 60-day harmonisation after the first
alteration), 34 (start of the systematic operation: notice 60 days ahead, 10-day rejection or tacit validation,
10-day executante communication, 10-day approval of changes, single extension of at most the original period,
caducidade), 37 (90 days for the provisional characterisation), 38 (public consultation announced 30 days ahead,
lasting at least 30 days), 39 (reclamações: 20-day parecer unless another period was programmed, 20-day decision,
decision by the national authority when the promotor is a titular, 10-day hearing and tacit continuation, 10-day
amendment, failure leads to art. 30), 40 (definitive characterisation, 30-day submission), 44 (declaração de
confinantes, 60-day consultation, 15-day resolution or extinction), 48 (DGADR / municipality competence, 60 days),
49 (municipality / titular competence and the three 60-day triggers), 50 (expropriating entity, 60 days), 52
(conservation: 60 days from the facto, from the adjudicação for expropriating entities), 54 (10-day notice to the
DGT, 60 days for State property), 56 (60 days), 58 (30-day signalling and submission, three-month caducidade unless
justified), 61 n.º 5 (10-year archive), 63 (grounds for cancellation, 90-day rectification), 64 (title required,
30-day registrar notice, n.º 6 situations that do not alter the geometry).

Triaged: art. 6 (CNCP composition and functioning).

## Modelling choices and readings
* Day periods are counted on day numbers (`Date.toDays`), continuously: the act states no counting rule, and the
  CPA business-day reading would move every end equally. Only art. 30 n.º 5 says "dias úteis"; there the working-day
  calendar is a parameter `c` and `Law.Prazos.addC` counts it.
* Month and year periods (arts. 12, 20, 58) use `Law.Prazos.addMonths` on dates; five years are 60 months.
* "Motivos não imputáveis ao executante", "devidamente fundamentado", "justificação" are `Bool` inputs.
* Art. 39 n.º 8 gives the national authority 20 days without saying from when; we count from the parecer, like n.º 5.

## Notes (not findings)
* Art. 39 n.º 5 says "parecer referido no número anterior", but the parecer is in n.º 2 (n.º 4 is about giving
  notice). The reference changes nothing: there is only one parecer.
* Art. 39 n.º 3 lets the promotor fix another parecer period with no bound, so the 40-day default bound
  (`n39_default_bound`) is not a ceiling of the procedure.
* Art. 58: the 30-day submission period of n.º 4 has no consequence of its own; the procedure lapses only after three
  months, and not at all if a justification was presented (`n58_late_not_lapsed`).
* Art. 30 n.º 2 ("60 dias") and n.º 5 ("60 dias úteis") cover different acts; the n.º 5 end is never earlier
  (`n30_uteis_ge`).
* Art. 54 n.º 2 (10 days, any entity, notice) and arts. 52 n.º 4 / 56 (60 days, titular, start of conservation) are
  different duties; arts. 52 n.º 4 and 56 state the same period.

## Findings
None.

## Left out
Art. 10 n.os 1–5 (technical requirements, iAP, authentication and signature means), art. 12 n.os 1, 2, 4 (content
and access), art. 20 n.os 2, 5, 7 (form, fee amount, portaria), art. 30 n.º 7 (liability), art. 31 n.os 4–6
(presumption, correction, declaration), art. 34 n.os 3, 11–13 (content and communications), art. 37 n.os 2–5,
art. 38 n.os 2, 3, 6–8, art. 40 n.º 3, art. 49 n.º 4, art. 50 n.º 5, art. 52 n.os 1–3, 6 (definitions and
accompanying documents), art. 61 n.os 1–4, 6 (competence), art. 63 n.os 3–5 (communications, liability),
art. 64 n.os 1, 2, 5, 7, 8 (cross-regime checks).
-/

namespace Law.Acts.DL_72_2023.P013

open Law Law.Prazos

/-- A period of `k` days counted from day `s` (day numbers, start excluded). -/
def endDay (s k : Nat) : Nat := s + k

/-- An act on day `t` is within the period of `k` days that started on `s`. -/
def within (s k t : Nat) : Bool := s ≤ t && t ≤ endDay s k

/-! ## Art. 10 -/

/-- Source: DL 72/2023 [corpo] art. 10 n.º 6 (vigor 1900-01-01). Dispensed from presenting a document held by a
public service when consent is given for its retrieval (iAP or Lei 37/2014 art. 4.º-A n.º 2). -/
def n10_dispensed (heldByPublicService consentGiven : Bool) : Bool := heldByPublicService && consentGiven

/-- Source: DL 72/2023 [corpo] art. 10 n.º 7 (vigor 1900-01-01). Accesses and data operations are kept at least
10 years. -/
def n10_retentionOk (yearsKept : Nat) : Bool := 10 ≤ yearsKept

/-! ## Art. 12 -/

/-- Source: DL 72/2023 [corpo] art. 12 n.º 3 (vigor 1900-01-01). A certified ficha de prédio cadastrado is valid
for at most six months from its issue date. -/
def n12_fichaValid (issued d : Date) : Bool := decide (issued ≤ d) && decide (d ≤ addMonths issued 6)

/-- Source: DL 72/2023 [corpo] art. 12 n.º 5 (vigor 1900-01-01). The ficha cannot be the object of reclamação or
recurso. -/
def n12_challengeable : Bool := false

/-! ## Art. 20 -/

/-- Source: DL 72/2023 [corpo] art. 20 n.º 3 (vigor 1900-01-01). The mera comunicação prévia (immediately
effective) lapses unless the fee is paid within 8 days of the electronic receipt. -/
def n20_comunicacaoLapsed (receiptDay : Nat) (paidDay : Option Nat) : Bool :=
  match paidDay with
  | none => true
  | some p => !within receiptDay 8 p

/-- Source: DL 72/2023 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Habilitation lasts five years from the payment of
the fee (initial or renewal), as a date window. -/
def n20_habilitado (paid d : Date) : Bool := decide (paid ≤ d) && decide (d < addMonths paid 60)

/-- Source: DL 72/2023 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Renewal: the renewal fee must be paid within the
same 8 days of the DGT notification, under the same caducidade. -/
def n20_renewalLapsed (notifiedDay : Nat) (paidDay : Option Nat) : Bool := n20_comunicacaoLapsed notifiedDay paidDay

/-- Source: DL 72/2023 [corpo] art. 20 n.º 6 (vigor 1900-01-01). Cessation is communicated to the DGT within
60 days of the cessation date. -/
def n20_cessationOnTime (ceasedDay commDay : Nat) : Bool := within ceasedDay 60 commDay

/-! ## Art. 30 -/

/-- The situations of art. 30 n.º 1 a)–g). -/
structure N30Situation where
  dataInsufficient : Bool      -- a)
  pendingLawsuit : Bool        -- b)
  reclamacaoBlocking : Bool    -- c)
  boundaryDisagreement : Bool  -- d)
  overlapWithNeighbour : Bool  -- e)
  bupiNotEligible : Bool       -- f)
  cadastroDiferido : Bool      -- g) (DL 224/2007)

/-- Source: DL 72/2023 [corpo] art. 30 n.º 1 (vigor 1900-01-01). In an area under an execution operation a prédio
is não cadastrado when any of the situations a)–g) holds. -/
def n30_naoCadastrado (s : N30Situation) : Bool :=
  s.dataInsufficient || s.pendingLawsuit || s.reclamacaoBlocking || s.boundaryDisagreement ||
  s.overlapWithNeighbour || s.bupiNotEligible || s.cadastroDiferido

/-- Source: DL 72/2023 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Acts altering geometry or boundaries of a prédio
não cadastrado oblige an operação de execução simples within 60 days of the act. -/
def n30_2_deadline (actDay : Nat) : Nat := endDay actDay 60

/-- Source: DL 72/2023 [corpo] art. 30 n.º 5 (vigor 1900-01-01). Acts changing only the titulares must mention the
duty to promote execução simples within 60 working days, when the prédio is omisso no registo predial;
`c` is the working-day calendar. -/
def n30_5_deadline (c : Nat → Bool) (actDay : Nat) (omissoNoRegisto : Bool) : Option Nat :=
  if omissoNoRegisto then some (addC c actDay 60) else none

/-- Source: DL 72/2023 [corpo] art. 30 n.º 6 (vigor 1900-01-01). The IRN assigns the NIP within 30 days of the
registo. -/
def n30_6_deadline (registoDay : Nat) : Nat := endDay registoDay 30

/-- Source: DL 72/2023 [corpo] art. 30 n.º 8 (vigor 1900-01-01). Titulares of prédios in the n.º 1 situations
cannot promote RGG in the BUPi. -/
def n30_rggAllowed (s : N30Situation) : Bool := !n30_naoCadastrado s

/-- The working-day end of n.º 5 is never earlier than the calendar-day end of n.º 2 from the same day. -/
theorem n30_uteis_ge (c : Nat → Bool) (d : Nat) :
    n30_2_deadline d ≤ addC c d 60 := addC_ge c d 60

/-! ## Art. 31 -/

/-- Source: DL 72/2023 [corpo] art. 31 n.os 1, 2 (vigor 1900-01-01). A prédio whose cadastral data cannot be
matched with the registo and matriz is in cadastro transitório, and is nevertheless a prédio cadastrado. -/
def n31_status (matchesRegisto matchesMatriz : Bool) : Bool × Bool :=
  let transitorio := !(matchesRegisto && matchesMatriz)
  (transitorio, true)

/-- Source: DL 72/2023 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Harmonisation is mandatory within 60 days of the
first alteration of geometry, registo or matriz by act, negócio or operação urbanística. -/
def n31_harmonisationDeadline (firstAlterationDay : Nat) : Nat := endDay firstAlterationDay 60

/-! ## Art. 34 -/

/-- Source: DL 72/2023 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The notice is published at least 60 days before
the start of data collection. -/
def n34_noticeOk (noticeDay collectionStart : Nat) : Bool := noticeDay + 60 ≤ collectionStart

/-- Source: DL 72/2023 [corpo] art. 34 n.º 4 (vigor 1900-01-01). Grounds for rejecting the area: overlap with a
cadastrada area or ongoing systematic operation, or promotor / executante not habilitado. -/
def n34_rejectable (overlap promotorNotHabilitado executanteNotHabilitado : Bool) : Bool :=
  overlap || promotorNotHabilitado || executanteNotHabilitado

/-- Source: DL 72/2023 [corpo] art. 34 n.os 4, 5 (vigor 1900-01-01). The area is validated unless an express
rejection, on a n.º 4 ground, was sent within 10 days of publication. -/
def n34_validated (pubDay : Nat) (rejectionDay : Option Nat) (ground : Bool) : Bool :=
  match rejectionDay with
  | some r => !(ground && within pubDay 10 r)
  | none => true

/-- Source: DL 72/2023 [corpo] art. 34 n.º 6 (vigor 1900-01-01). When the executante was not designated at the
start, the promotor communicates it 10 days before the start of the owners' mobilisation. -/
def n34_executanteCommOk (commDay mobilisationStart : Nat) : Bool := commDay + 10 ≤ mobilisationStart

/-- Source: DL 72/2023 [corpo] art. 34 n.os 7, 8 (vigor 1900-01-01). Execution periods can be altered on a
reasoned request for reasons not attributable to the executante, approved within 10 days of filing. -/
def n34_alterationAdmissible (notImputable reasoned : Bool) : Bool := notImputable && reasoned

/-- Source: DL 72/2023 [corpo] art. 34 n.º 8 (vigor 1900-01-01). Approval deadline for the request. -/
def n34_approvalDeadline (filedDay : Nat) : Nat := endDay filedDay 10

/-- Source: DL 72/2023 [corpo] art. 34 n.º 9 (vigor 1900-01-01). The final period may be extended once, by at
most the period originally set; `extensions` lists the extensions granted. -/
def n34_extensionsOk (original : Nat) (extensions : List Nat) : Bool :=
  match extensions with
  | [] => true
  | [e] => e ≤ original
  | _ => false

/-- Source: DL 72/2023 [corpo] art. 34 n.º 10 (vigor 1900-01-01). Missed periods or lack of habilitation of
promotor or executante determine the caducidade of the procedure. -/
def n34_caduca (periodMissed promotorNotHabilitado executanteNotHabilitado : Bool) : Bool :=
  periodMissed || promotorNotHabilitado || executanteNotHabilitado

/-- With admissible extensions, the operation lasts at most twice the original period. -/
theorem n34_total_le_double (original : Nat) (ext : List Nat) (h : n34_extensionsOk original ext = true) :
    original + ext.sum ≤ 2 * original := by
  match ext, h with
  | [], _ => simp only [List.sum_nil]; omega
  | [e], h => simp [n34_extensionsOk] at h; simp; omega
  | _ :: _ :: _, h => simp [n34_extensionsOk] at h

/-- A rejection after day 10, or without a n.º 4 ground, leaves the area validated. -/
theorem n34_late_rejection_void (p r : Nat) (g : Bool) (h : p + 10 < r) :
    n34_validated p (some r) g = true := by
  simp [n34_validated, within, endDay]; omega

/-! ## Arts. 37, 38 -/

/-- Source: DL 72/2023 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The executante submits the provisional
characterisation within 90 days after data collection. -/
def n37_deadline (collectionEnd : Nat) : Nat := endDay collectionEnd 90

/-- Source: DL 72/2023 [corpo] art. 38 n.os 1, 4, 5 (vigor 1900-01-01). The public consultation is announced at
least 30 days ahead and lasts at least 30 days (extensions by the authority only lengthen it). -/
def n38_consultationOk (announceDay startDay endDay' : Nat) : Bool :=
  announceDay + 30 ≤ startDay && startDay + 30 ≤ endDay'

/-! ## Art. 39 -/

/-- Source: DL 72/2023 [corpo] art. 39 n.os 2, 3 (vigor 1900-01-01). The executante's parecer is due 20 days after
the reclamação, unless the programming fixed another period. -/
def n39_parecerDeadline (reclamacaoDay : Nat) (programmed : Option Nat) : Nat :=
  endDay reclamacaoDay (programmed.getD 20)

/-- Source: DL 72/2023 [corpo] art. 39 n.os 5, 8 (vigor 1900-01-01). The reclamação is decided within 20 days of
the parecer, by the promotor, or by the national authority when the promotor is also a titular cadastral
(`true` = national authority). -/
def n39_decision (parecerDay : Nat) (promotorIsTitular : Bool) : Bool × Nat :=
  (promotorIsTitular, endDay parecerDay 20)

/-- Source: DL 72/2023 [corpo] art. 39 n.os 6, 7 (vigor 1900-01-01). A draft decision moving other prédios'
boundaries goes to a 10-day hearing; the operation continues if all agree or nobody objects within the period. -/
def n39_proceeds (hearingStart : Nat) (objections : List Nat) (allAgree : Bool) : Bool :=
  allAgree || !(objections.any (within hearingStart 10))

/-- Source: DL 72/2023 [corpo] art. 39 n.º 9 (vigor 1900-01-01). Upheld reclamação: the executante amends the
provisional characterisation within 10 days. -/
def n39_amendDeadline (upheldDay : Nat) : Nat := endDay upheldDay 10

/-- Source: DL 72/2023 [corpo] art. 39 n.os 10, 11 (vigor 1900-01-01). A decision preventing inscription makes the
prédio não cadastrado (art. 30); there is no appeal. -/
def n39_afterDecision (preventsInscription : Bool) : Bool × Bool := (preventsInscription, false)

/-- With the default periods the decision is due at most 40 days after the reclamação, whatever the parecer day. -/
theorem n39_default_bound (r p : Nat) (hp : p ≤ n39_parecerDeadline r none) :
    (n39_decision p false).2 ≤ r + 40 := by
  simp [n39_parecerDeadline, n39_decision, endDay] at *; omega

/-! ## Arts. 40, 44 -/

/-- Source: DL 72/2023 [corpo] art. 40 n.os 1, 2 (vigor 1900-01-01). After the consultation without reclamações, or
once they are decided, the characterisation of every prédio except the não cadastrados is definitive, and is
submitted within 30 days. Returns (definitive, submission deadline). -/
def n40 (consultationOverOrDecided naoCadastrado : Bool) (day : Nat) : Bool × Nat :=
  (consultationOverOrDecided && !naoCadastrado, endDay day 30)

/-- Outcome of the art. 44 procedure. -/
inductive N44Outcome | inscribed | consultationPending | extinct
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 44 n.os 1–5 (vigor 1900-01-01). When some boundary does not face a cadastrado
prédio, a declaração de confinantes is needed; failing identification, 60 days of public consultation; reclamações
are resolved within 15 days, failing agreement the procedure is extinct. -/
def n44_outcome (declaracao : Bool) (consultStart today : Nat) (reclamacoes : Bool)
    (agreementDay : Option Nat) : N44Outcome :=
  if declaracao then .inscribed
  else if today ≤ endDay consultStart 60 then .consultationPending
  else if !reclamacoes then .inscribed
  else match agreementDay with
    | some a => if within (endDay consultStart 60) 15 a then .inscribed
                else if today ≤ endDay consultStart 75 then .consultationPending else .extinct
    | none => if today ≤ endDay consultStart 75 then .consultationPending else .extinct

/-- After 75 days from the start of the consultation the art. 44 procedure is always settled. -/
theorem n44_settled (d : Bool) (s t : Nat) (r : Bool) (a : Option Nat) (h : s + 75 < t) :
    n44_outcome d s t r a ≠ .consultationPending := by
  have h1 : ¬ t ≤ s + 60 := by omega
  have h2 : ¬ t ≤ s + 75 := by omega
  unfold n44_outcome endDay
  cases d <;> cases r <;> cases a <;> simp [h1, h2] <;> split <;> simp

/-! ## Arts. 48–50 -/

/-- Kind of RJEF project (art. 48 n.º 1). -/
inductive N48Project | integral | simplesMunicipal | simplesMunicipioAprovado | valorizacaoComIntegral
  | valorizacaoSemIntegral
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 48 n.º 1 (vigor 1900-01-01). DGADR is competent (`true`) for integral
emparcelamento, simple ones of municipal initiative and valorização with integral; municipalities otherwise. -/
def n48_dgadrCompetent : N48Project → Bool
  | .integral | .simplesMunicipal | .valorizacaoComIntegral => true
  | .simplesMunicipioAprovado | .valorizacaoSemIntegral => false

/-- Source: DL 72/2023 [corpo] art. 48 n.os 2, 3 (vigor 1900-01-01). Integration within 60 days of the RJEF auto /
approval (DGADR) or of the approval (municipality). -/
def n48_deadline (triggerDay : Nat) : Nat := endDay triggerDay 60

/-- Area of art. 49. -/
inductive N49Kind | planoPormenor | loteamento | reparcelamento | destaque
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 49 n.os 1, 2 (vigor 1900-01-01). The municipality is responsible (`true`)
except for destaque, where the titulares are. -/
def n49_municipalityResponsible : N49Kind → Bool
  | .destaque => false
  | _ => true

/-- Source: DL 72/2023 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Integration within 60 days of the plan's entry
into force, the alvará, or the receipt of the certidão de destaque (the trigger day for the kind). -/
def n49_deadline (_k : N49Kind) (triggerDay : Nat) : Nat := endDay triggerDay 60

/-- Source: DL 72/2023 [corpo] art. 50 n.os 1, 2 (vigor 1900-01-01). The expropriating beneficiary submits the
geometry within 60 days of adjudication, amicable auto, deed or reversion agreement. -/
def n50_deadline (triggerDay : Nat) : Nat := endDay triggerDay 60

/-! ## Arts. 52, 54, 56, 58 -/

/-- Source: DL 72/2023 [corpo] art. 52 n.os 4, 5 (vigor 1900-01-01). The conservation procedure starts within
60 days of the legal fact; for an expropriating entity, of the adjudication of the property. -/
def n52_deadline (byExpropriator : Bool) (factDay adjudicationDay : Nat) : Nat :=
  endDay (if byExpropriator then adjudicationDay else factDay) 60

/-- Source: DL 72/2023 [corpo] art. 56 (vigor 1900-01-01). Titulares promote conservation within 60 days of the
fact or act altering the land structure. -/
def n56_deadline (factDay : Nat) : Nat := endDay factDay 60

/-- Source: DL 72/2023 [corpo] art. 54 n.os 2, 3 (vigor 1900-01-01). Any entity altering cadastral data notifies the
DGT within 10 days, 60 days for prédios of the State's public or private domain. -/
def n54_deadline (stateProperty : Bool) (actDay : Nat) : Nat :=
  endDay actDay (if stateProperty then 60 else 10)

theorem n54_state_more_time (d : Nat) : n54_deadline false d < n54_deadline true d := by
  simp [n54_deadline, endDay]

/-- Arts. 52 n.º 4 and 56 give titulares the same period. -/
theorem n52_n56_agree (f a : Nat) : n52_deadline false f a = n56_deadline f := rfl

/-- Source: DL 72/2023 [corpo] art. 58 n.os 3, 4 (vigor 1900-01-01). Within 30 days of the request the prédio is
signalled (overlapping requests rejected) and the executante submits the characterisation. -/
def n58_submissionDeadline (requestDay : Nat) : Nat := endDay requestDay 30

/-- Source: DL 72/2023 [corpo] art. 58 n.º 3 (vigor 1900-01-01). Overlapping requests are rejected liminarly. -/
def n58_admitted (overlaps : Bool) : Bool := !overlaps

/-- Source: DL 72/2023 [corpo] art. 58 n.º 6 (vigor 1900-01-01). The procedure lapses after three months from the
request without submission and without a justification for its absence. -/
def n58_lapsed (request today : Date) (submitted justified : Bool) : Bool :=
  !submitted && !justified && decide (addMonths request 3 < today)

/-- A late submission is not sanctioned: on 2025-03-15 a request of 2025-01-02 is past the 30 days of n.º 4 but has
not lapsed under n.º 6. -/
theorem n58_late_not_lapsed :
    n58_lapsed ⟨2025, 1, 2⟩ ⟨2025, 3, 15⟩ false false = false ∧
    n58_submissionDeadline (Date.toDays ⟨2025, 1, 2⟩) < Date.toDays ⟨2025, 3, 15⟩ := by
  decide

/-! ## Arts. 61, 63, 64 -/

/-- Source: DL 72/2023 [corpo] art. 61 n.º 5 (vigor 1900-01-01). Promotores and executantes keep the operation
archives for at least 10 years. -/
def n61_archiveOk (yearsKept : Nat) : Bool := 10 ≤ yearsKept

/-- Grounds of art. 63 n.º 1 a)–g). -/
structure N63Grounds where
  termoNonCompliant : Bool      -- a)
  rulesNotMet : Bool            -- b)
  executanteNotHabilitado : Bool -- c)
  rggTecnicoNotHabilitado : Bool -- d)
  alreadyInscribed : Bool       -- e)
  predioCeased : Bool           -- f)
  transformationAnnulled : Bool -- g)

/-- Source: DL 72/2023 [corpo] art. 63 n.º 1 (vigor 1900-01-01). In successive inspection the DGT may cancel the
inscription when any ground a)–g) holds. -/
def n63_cancellable (g : N63Grounds) : Bool :=
  g.termoNonCompliant || g.rulesNotMet || g.executanteNotHabilitado || g.rggTecnicoNotHabilitado ||
  g.alreadyInscribed || g.predioCeased || g.transformationAnnulled

/-- Source: DL 72/2023 [corpo] art. 63 n.º 2 (vigor 1900-01-01). In case e) the inscription must be rectified,
ex officio or on request within 90 days of knowledge; otherwise the later prédio is refused and, on partial overlap,
the existing inscription is cancelled. Returns (refuse later, cancel existing). -/
def n63_2_consequence (knowledgeDay : Nat) (requestDay : Option Nat) (exOfficio partialOverlap : Bool) :
    Bool × Bool :=
  let rectified := exOfficio || (match requestDay with
    | some r => within knowledgeDay 90 r
    | none => false)
  if rectified then (false, false) else (true, partialOverlap)

/-- Source: DL 72/2023 [corpo] art. 64 n.º 3 (vigor 1900-01-01). Geometry changes by emparcelamento, loteamento,
reparcelamento, destaque or fracionamento require a valid title in cadastral operations. -/
def n64_admissible (changesGeometry validTitle : Bool) : Bool := !changesGeometry || validTitle

/-- Source: DL 72/2023 [corpo] art. 64 n.º 4 (vigor 1900-01-01). The registrar informs the DGT within 30 days of
the registo. -/
def n64_registrarDeadline (registoDay : Nat) : Nat := endDay registoDay 30

/-- Acts considered in art. 64 n.º 6. -/
inductive N64Act | partialTransfer | partilhaHeranca | usucapiaoParte | divisaoCoisaComum (allGeometries : Bool)
  | other (altersGeometry : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 72/2023 [corpo] art. 64 n.º 6 (vigor 1900-01-01). Partial transfers of an undivided prédio,
partilha of an undivided inheritance and usucapião of part do not alter the geometry; divisão de coisa comum does
not unless accompanied by the geometry of all resulting prédios. -/
def n64_altersGeometry : N64Act → Bool
  | .partialTransfer | .partilhaHeranca | .usucapiaoParte => false
  | .divisaoCoisaComum all => all
  | .other a => a

/-- Hence those acts never need the title of n.º 3. -/
theorem n64_6_no_title (a : N64Act) (h : ∀ b, a ≠ .other b) (hd : a ≠ .divisaoCoisaComum true) :
    n64_admissible (n64_altersGeometry a) false = true := by
  cases a with
  | other b => exact absurd rfl (h b)
  | divisaoCoisaComum all => cases all <;> simp_all [n64_altersGeometry, n64_admissible]
  | _ => rfl

end Law.Acts.DL_72_2023.P013
