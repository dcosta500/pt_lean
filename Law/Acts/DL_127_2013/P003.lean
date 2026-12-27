import Law.Prazos.Auxiliares

/-!
# DL 127/2013 (emissões industriais), capítulos IV a IX: licença de exploração, incineração, solventes, taxas, inspeção

## Articles formalized
* arts. 77, 79, 81 (licença de exploração: validity, outcome of the vistoria, refusal grounds, start of operation, transfer
  and cessation with tacit approval), arts. 83-85 (analysis of the request, project decision, final decision after vistoria),
* arts. 86, 90, 91, 95 (incineration/co-incineration: temperatures, burners, burn-out, which VLE set applies, abnormal
  operation limits), art. 89 (reception of hazardous waste),
* arts. 96, 98, 100, 101, 102 (solvent regime: exclusion, existing installation, derogations, reporting dates, substantial
  change, ban on discharges), arts. 106, 107 (fees and their distribution), art. 110 (inspection intervals and deadlines),
* arts. 115, 117 (reporting and transitional dates), art. 116 (PNRE in force until 31 December 2015), art. 119 d) (conditional
  repeal on the date the portaria of art. 107 n.º 1 enters into force).

## Modelling choices and readings
* The act sets no rule for counting its periods in days, except the «60 dias seguidos» of art. 100
  n.º 4 b). Those of arts. 77 n.º 3, 79, 81, 83, 84 n.º 1 and 85 n.ºs 2 and 5 belong to the
  administrative procedure and count in working days (Código do Procedimento Administrativo (CPA),
  art. 87 b), c)), 90 days included. The other reading counts consecutive days, with the end passing
  from a Sunday or holiday (Código Civil, art. 279 e)). The holidays are the national ones of
  `Law.Prazos.calendario`; regional and municipal holidays are not in it.
* The advances of arts. 77 n.º 10 and 85 n.ºs 3 and 5 are consecutive days and do not move; the
  other reading counts them in working days. With the working-day terms, a request 30 days ahead
  may still be decided after the planned start (`thirty_days_lead_may_not_suffice`).
* Reports and fixed dates for an act (arts. 100 n.ºs 2 and 4 b), 110 n.ºs 6, 10 and 11, 115 n.º 7)
  pass from a Sunday or holiday to the next working day (Código Civil, arts. 279 e) and 296).
  Validities (arts. 77 n.º 1, 84 n.º 5), durations (art. 89 n.º 4) and periodicities (arts. 100
  n.º 4 a), 110 n.º 5) do not move, and the last day counts.
* Terms in months or years use `Law.Prazos.addMonths`, clamping the day to the end of the month.
* Percentages are milli-percent (`Rate`); temperatures are whole °C; concentrations whole mg/Nm3.
* Facts left to judgment (conformity of the installation, "prazo razoável", "motivo não imputável",
  technical or economic viability) are `Bool` inputs. Fee amounts are fixed by portaria and are
  parameters.
* Art. 77 n.º 3-6: refusal grounds of n.º 6 come first. Then a correctable defect (n.º 4) or
  correction measures in the auto (n.º 5) give a conditional LE, also on a favourable auto; then a
  favourable auto gives the LE. Measures expressed in the auto are not tested again for
  feasibility; the other reading asks it of them too, as n.º 4 does. If the auto is unfavourable,
  not correctable and no n.º 6 ground applies, the text gives no outcome (`LEOutcome.silent`).
* Art. 85 n.º 8 literally says both "defere" (favourable auto) and "indefere" (n.º 6 cases) for an
  auto that is favourable while the LA was refused (`art85_letter_conflict`). The mandatory refusal
  of n.º 6 is read as prevailing (`grants85`). Not a finding.
* Silence (arts. 79 n.º 2, 81 n.º 5) has effect only after the last day. A decision dated after
  `today` does not exist yet, and one dated after the term does not undo the tacit approval. For
  art. 81, n.º 5 applies art. 23, whose n.º 1 looks at the notification: the date is that of the
  notice. The other reading is CPA art. 130 n.º 2, by which a notice dispatched «até ao primeiro
  dia útil seguinte ao termo do prazo da decisão» is still in time.
* Art. 81 n.º 6: «O prazo previsto no número anterior» is read as the 90 days of n.º 4, which n.º 5
  takes up (n.º 5 sets no period of its own). The suspension stops the days from that of the
  request to that of the answer, both included, as art. 73 n.º 5 says for the opinions
  («suspende-se na data em que é recebida»). So a request made on the last day leaves one day to
  run, and one made after it changes nothing. The other reading counts the day of the request.
* Art. 84 n.º 5 and art. 61 n.º 3: the project decision «produz efeitos por um período de dois
  anos», as the special rule of the installation stage; the seven years of art. 61 n.º 3 («A decisão
  final, expressa ou tácita, é válida por sete anos») are read as those of the exploitation
  decision. The other reading gives the project decision seven years too.
* Art. 86 n.ºs 1-3: the «dois segundos» of n.º 3 are asked at 850 ºC as well as at 1100 ºC. The
  other reading takes n.º 3 to regulate only the measurement, with no duration at 850 ºC.
* Art. 86 n.º 5: "durante aquelas operações e enquanto a câmara de combustão contiver resíduos não
  queimados" is read as start-up and shut-down, the latter prolonged while unburned waste is in the
  chamber. The other reading asks for the burner whenever there is unburned waste, in any phase.
* Art. 89 n.º 5: «alguma ou algumas das obrigações» is waived duty by duty (`ReceptionDuties`).
* Art. 95 n.º 3: the 4 hours are reached at 240 minutes; operations must be suspended at that
  moment, so exceeding is tolerated only while fewer than 240 minutes have elapsed. A shorter
  period fixed by the APA ends the tolerance (`exceedanceMayContinue`) but not the operations:
  `mustSuspend` looks only at the four hours.
* Art. 98 n.º 2: "na condição de ter entrado em funcionamento até 1 de abril de 2002" is read as
  applying to the licence, registration and application limbs (narrow reading); the wide reading
  applies it only to the application limb (`existing_readings_differ`). Art. 98 n.º 3 "nem técnica
  nem economicamente viável" is one `Bool` input.
* Art. 100 n.º 4 a): «Trimestral» is read as three months from the last report; the other reading
  asks for one report in each quarter of the year.
* Art. 100 n.º 4 b) sends to art. 23 of DL 78/2004, which DL 39/2018 art. 43 a) revoked
  (observation; the 60 days are in art. 100 itself).
* Art. 101 n.º 1 a): "e que tenha um consumo de solventes inferior a 10 toneladas/ano" is read as
  attached only to the "outros números" limb (wide); the alternative attaches it to both
  (`substantial_readings_differ`).
* Art. 106 n.º 6: "arredondando-se o resultado para a casa decimal superior" is read as rounding up
  to the next cent.
* Art. 107 n.º 4 a) i) "No mínimo até 60 %" is read as a floor of 60 % for the APA; with the 5 % of
  the balcão único this leaves 35 % for other entities (`sectionIII_others_cap`), so two entities
  cannot both receive their 20 % cap.
* Art. 107 n.º 4: that the sections meant are II in a) and III in b) is a reading, not applied
  here: b) gives 30 % «para a EC competente», a body other than the APA only in the articulated
  procedure (art. 61 n.º 1).
* Art. 110 n.º 5: the statute gives no interval for installations between the highest and lowest
  risk.
* Art. 117: the carve-outs of n.º 1 and n.º 2 are modelled per part of the decree-law (`Part`).
* Art. 117 n.º 13 speaks of the «instalações previstas no n.º 3», but n.º 3 only keeps an annex in
  force. They are read as those of n.ºs 1 and 2, to which n.º 3 itself sends (observation). Its
  date, 31 December 2013, was a Tuesday.

## Findings
* `alinea_b_reaches_no_procedure`, `autonomous_fee_has_no_split`: art. 107 n.º 4 a) splits the fee
  «Nos procedimentos com enquadramento na secção III do capítulo IV» and b) «na secção IV do
  capítulo IV». Section IV of chapter IV is «Requisitos técnicos» and holds no procedure, so b)
  never applies; the procedimento de licenciamento autónomo (section II) falls under neither
  alínea, and its fee has no split.

## Left out
Art. 77 n.º 7 (notifications), art. 79 reference to art. 20, art. 81 n.ºs 2-3 (conditions,
documents), art. 84 n.º 4, art. 85 n.ºs 4 and 9, art. 90 n.ºs 2 and 4, arts. 91 n.ºs 1-2 (content
of annex VI, not in the text), art. 91 n.º 8 (mass balance from the measurements of annex VI),
art. 95 n.º 2, art. 96 n.ºs 1 and 4, art. 98 n.º 7, art. 100 n.ºs 1 and 3, art. 101 n.ºs 4-6, art.
106 n.º 5, art. 107 n.º 3, art. 110 n.ºs 1-4, 7-9, 12, art. 115 n.ºs 1-3, 5-6 and art. 117 n.ºs 3,
6, 9-12.
-/

namespace Law.Acts.DL_127_2013.P003

open Law
open Law.Prazos (addMonths passaFim fimDoPrazo fimDiasUteis emFalta dentroDeDiasUteis
  dentroDeUteis uteisEntre calendario)

/-! ## Helpers -/

/-- A request for clarifications: the day it is made and the day they arrive (`none`: not yet). -/
structure Clarification where
  asked : Date
  received : Option Date

/-- The day number `d` is suspended: it is not before a request nor after its answer.

Source: DL 127/2013 [decreto] art. 81 n.º 6 (vigor 1900-01-01). -/
def suspendedOn (requests : List Clarification) (d : Nat) : Bool :=
  requests.any fun c =>
    decide (c.asked.toDays ≤ d) && c.received.all fun r => decide (d ≤ r.toDays)

/-- `day` is not past the last of `days` working days after `start`, without the suspended ones.

Source: DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01). -/
def termRunning (days : Nat) (start : Date) (requests : List Clarification) (day : Date) : Bool :=
  dentroDeDiasUteis (fun d => calendario.biz d && !suspendedOn requests d) start days day

/-- An act that follows an event of `start`, done by the last of `days` working days after it.

Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def withinWorkingDays (days : Nat) (start act : Date) : Bool :=
  decide (start ≤ act) && decide (act ≤ fimDiasUteis start days)

/-- Fate of a request that must be decided within a term, with tacit approval on silence. -/
inductive Status where
  | pending
  | decided (favourable : Bool)
  | tacit
  deriving DecidableEq, Repr

/-- Status at `today` of a request of `start` with a term of `days` working days and a decision
`(date, favourable)`, if any. A decision dated after `today` does not exist yet; one dated after
the term finds a tacit approval already formed. -/
def deadlineStatus (days : Nat) (start today : Date) (requests : List Clarification)
    (decision : Option (Date × Bool)) : Status :=
  match decision.filter fun taken => decide (taken.1 ≤ today) with
  | some (day, favourable) =>
    if termRunning days start requests day then .decided favourable else .tacit
  | none => if termRunning days start requests today then .pending else .tacit

/-- The request is granted (expressly or tacitly). -/
def Status.granted : Status → Bool
  | .decided ok => ok
  | .tacit => true
  | .pending => false

theorem future_decision_ignored (days : Nat) (start today day : Date) (ok : Bool)
    (requests : List Clarification) (h : ¬ day ≤ today) :
    deadlineStatus days start today requests (some (day, ok)) =
      deadlineStatus days start today requests none := by
  simp [deadlineStatus, Option.filter, h]

theorem late_decision_cannot_refuse (days : Nat) (start today day : Date) (ok : Bool)
    (requests : List Clarification) (hlate : termRunning days start requests day = false)
    (hover : termRunning days start requests today = false) :
    (deadlineStatus days start today requests (some (day, ok))).granted = true := by
  by_cases h : day ≤ today <;>
    simp [deadlineStatus, Option.filter, h, hlate, hover, Status.granted]

/-! ## Art. 77: licença de exploração -/

/-- Outcome of the request for the LE after the vistoria. `silent`: the text gives no outcome. -/
inductive LEOutcome where
  | issued
  | conditional
  | refused
  | silent
  deriving DecidableEq, Repr

/-- What the vistoria and the other procedures show. -/
structure VistoriaResult where
  /-- auto "favorável ao início de exploração" -/
  favourable : Bool
  /-- conditions found differ from the approved project or the final decision (n.º 4) -/
  nonConformity : Bool
  /-- correction possible in reasonable time (n.º 4) -/
  correctable : Bool
  /-- the auto expresses correction measures for non-compliance (n.º 5) -/
  correctionMeasuresInAuto : Bool
  /-- n.º 6 a): non-conformity to which the auto gives enough weight to refuse -/
  relevantNonConformity : Bool
  /-- n.º 6 b) -/
  laRefused : Bool
  /-- n.º 6 c): TEGEE missing or refused -/
  tegeeMissingOrRefused : Bool
  /-- n.º 6 d): TURH title or prior-information decision missing or refused -/
  turhMissingOrRefused : Bool

/-- Source: DL 127/2013 [decreto] art. 77 n.º 6 (vigor 1900-01-01). The request is refused in any of the four listed cases. -/
def refusalGround (v : VistoriaResult) : Bool :=
  v.relevantNonConformity || v.laRefused || v.tegeeMissingOrRefused || v.turhMissingOrRefused

/-- A correction that conditions the LE: a correctable defect (n.º 4) or correction measures
expressed in the auto (n.º 5).

Source: DL 127/2013 [decreto] art. 77 n.º 4 and 5 (vigor 1900-01-01). -/
def needsCorrection (v : VistoriaResult) : Bool :=
  (v.nonConformity && v.correctable) || v.correctionMeasuresInAuto

/-- The corrections are looked at before the favourable auto: a favourable auto with correction
measures gives a conditional LE.

Source: DL 127/2013 [decreto] art. 77 n.º 3, 4, 5 and 6 (vigor 1900-01-01). -/
def leOutcome (v : VistoriaResult) : LEOutcome :=
  if refusalGround v then .refused
  else if needsCorrection v then .conditional
  else if v.favourable then .issued
  else .silent

example : leOutcome ⟨true, false, false, true, false, false, false, false⟩ = .conditional ∧
    leOutcome ⟨true, true, true, false, false, false, false, false⟩ = .conditional := by
  decide

/-- Source: DL 127/2013 [decreto] art. 77 n.º 2 (vigor 1900-01-01). The LE may be issued only after the vistoria and with a copy of the
liability insurance policy. -/
def leMayBeIssued (vistoriaDone insuranceCopy : Bool) : Bool := vistoriaDone && insuranceCopy

/-- Source: DL 127/2013 [decreto] art. 77 n.º 3 (vigor 1900-01-01). The APA issues the LE within
10 working days of the vistoria. -/
def leIssuedOnTime (vistoria issue : Date) : Bool := withinWorkingDays 10 vistoria issue

example : [16, 17].map (fun d => leIssuedOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- A validity does not move from a Sunday or holiday; it includes the seventh anniversary.

Source: DL 127/2013 [decreto] art. 77 n.º 1 (vigor 1900-01-01). -/
def leInForce (issue t : Date) : Bool := decide (issue ≤ t ∧ t ≤ addMonths issue 84)

example : [10, 11].map (fun d => leInForce ⟨2019, 3, 10⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide

/-- Source: DL 127/2013 [decreto] art. 77 n.º 1, 8 and 9 (vigor 1900-01-01). Operation may start with the LE or tacit approval, and, if an
urban operation subject to prior control was involved, with the utilisation title or its tacit approval. -/
def mayStartOperation (hasLE tacitApproval urbanOperation useTitle useTitleTacit : Bool) : Bool :=
  (hasLE || tacitApproval) && (!urbanOperation || useTitle || useTitleTacit)

/-- Source: DL 127/2013 [decreto] art. 77 n.º 10 (vigor 1900-01-01). The operator informs the APA
at least five days before the start. -/
def startNoticeOk (notice start : Date) : Bool := decide (notice.toDays + 5 ≤ start.toDays)

theorem refusal_overrides_favourable (v : VistoriaResult) (h : refusalGround v = true) : leOutcome v = .refused := by
  simp [leOutcome, h]

theorem issued_needs_no_ground (v : VistoriaResult) (h : leOutcome v = .issued) :
    refusalGround v = false := by
  unfold leOutcome at h
  by_cases g : refusalGround v = true <;> simp_all

theorem issued_needs_no_correction (v : VistoriaResult) (h : leOutcome v = .issued) :
    needsCorrection v = false := by
  unfold leOutcome at h
  by_cases g : refusalGround v = true
  · simp [g] at h
  · by_cases c : needsCorrection v = true
    · simp [g, c] at h
    · simpa using c

/-! ## Art. 79: transfer -/

/-- Source: DL 127/2013 [decreto] art. 79 n.º 2 (vigor 1900-01-01). The APA decides the transfer
within 15 working days of the request; silence is tacit approval. -/
def transferStatus (request today : Date) (decision : Option (Date × Bool)) : Status :=
  deadlineStatus 15 request today [] decision

/-- A request of 2 March 2026: decisions dated 12 or 20 March do not exist on 9 March, and silence
counts only after 23 March. -/
example : ([12, 20].map fun d =>
      transferStatus ⟨2026, 3, 2⟩ ⟨2026, 3, 9⟩ (some (⟨2026, 3, d⟩, false))) =
      [.pending, .pending] ∧
    transferStatus ⟨2026, 3, 2⟩ ⟨2026, 3, 12⟩ (some (⟨2026, 3, 12⟩, false)) = .decided false ∧
    [23, 24].map (fun d => transferStatus ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none) =
      [.pending, .tacit] := by
  decide +kernel

/-- Source: DL 127/2013 [decreto] art. 79 n.º 1 (vigor 1900-01-01). The applicant must prove a liability insurance on the same terms as
the transferor. -/
def transferRequestComplete (insuranceProof : Bool) : Bool := insuranceProof

/-! ## Art. 81: cessation of activity -/

/-- Source: DL 127/2013 [decreto] art. 81 n.º 4, 5 and 6 (vigor 1900-01-01). The APA decides within
90 working days, suspended while clarifications are awaited; silence is tacit approval. -/
def cessationStatus (request : Date) (requests : List Clarification) (today : Date)
    (decision : Option (Date × Bool)) : Status :=
  deadlineStatus 90 request today requests decision

/-- 90 working days from 2 March 2026 end on 10 July. A clarification asked on that day and never
answered keeps the term running. -/
example : [10, 11].map (fun d => cessationStatus ⟨2026, 3, 2⟩ [] ⟨2026, 7, d⟩ none) =
      [.pending, .tacit] ∧
    cessationStatus ⟨2026, 3, 2⟩ [⟨⟨2026, 7, 10⟩, none⟩] ⟨2026, 9, 1⟩ none = .pending ∧
    cessationStatus ⟨2026, 3, 2⟩ [⟨⟨2026, 7, 11⟩, none⟩] ⟨2026, 9, 1⟩ none = .tacit := by
  decide +kernel

/-- Source: DL 127/2013 [decreto] art. 81 n.º 1 (vigor 1900-01-01). The LE lapses only once cessation is approved. -/
def leLapses (s : Status) : Bool := s.granted

theorem suspension_only_extends (days : Nat) (start day : Date) (requests : List Clarification)
    (h : termRunning days start [] day = true) : termRunning days start requests day = true := by
  simp only [termRunning, dentroDeDiasUteis, dentroDeUteis, uteisEntre,
    decide_eq_true_eq] at *
  refine Nat.lt_of_le_of_lt (List.countP_mono_left fun i _ hi => ?_) h
  simp only [Bool.and_eq_true] at hi
  simp [suspendedOn, hi.1]

/-- A clarification asked once the term has run does not reopen it. -/
theorem late_request_does_not_reopen (days : Nat) (start day : Date) (c : Clarification)
    (hover : termRunning days start [] c.asked = false) (hlater : c.asked.toDays ≤ day.toDays) :
    termRunning days start [c] day = false := by
  simp only [termRunning, dentroDeDiasUteis, dentroDeUteis, uteisEntre,
    decide_eq_false_iff_not, Nat.not_lt] at *
  have sub : (List.range (c.asked.toDays - 1 - start.toDays)).Sublist
      (List.range (day.toDays - 1 - start.toDays)) := List.range_sublist.mpr (by omega)
  refine Nat.le_trans hover (Nat.le_trans (List.countP_mono_left fun i hi h => ?_) sub.countP_le)
  rw [List.mem_range] at hi
  have : ¬ c.asked.toDays ≤ start.toDays + 1 + i := by omega
  simp only [Bool.and_eq_true] at h
  simp [suspendedOn, this, h.1]

/-! ## Arts. 83-85: licensing procedure -/

/-- Source: DL 127/2013 [decreto] art. 83 n.º 1 (vigor 1900-01-01). Verification, technical analysis
and request for opinions within 10 working days of the application. -/
def analysisOnTime (application act : Date) : Bool := withinWorkingDays 10 application act

/-- Source: DL 127/2013 [decreto] art. 83 n.º 2 (vigor 1900-01-01). The operator is invited to correct deficiencies once only. -/
def mayInviteToCorrect (nonConformity alreadyInvited : Bool) : Bool := nonConformity && !alreadyInvited

/-- Source: DL 127/2013 [decreto] art. 83 n.º 3 and 4 (vigor 1900-01-01). The request is refused
once the 60 working days from the notification have passed without the deficiencies being cured,
unless the delay is not imputable to the operator (recognised by the EC). -/
def refusedForNoCure (notified : Date) (cure : Option Date) (today : Date)
    (notImputable : Bool) : Bool :=
  !notImputable && emFalta (fimDiasUteis notified 60) today cure

example : [27, 28].map (fun d => refusedForNoCure ⟨2026, 3, 2⟩ none ⟨2026, 5, d⟩ false) =
    [false, true] := by
  decide +kernel

/-- Decision of the APA after receiving the additional elements. -/
inductive Art83Step where
  | refuse
  | publish
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 83 n.º 5 (vigor 1900-01-01). Within five days of receiving the elements, refuse if the
non-conformity persists, otherwise publish them. -/
def afterAdditionalElements (nonConformityPersists : Bool) : Art83Step :=
  if nonConformityPersists then .refuse else .publish

/-- Source: DL 127/2013 [decreto] art. 83 n.º 5 (vigor 1900-01-01). Five working days from receipt
of the additional elements. -/
def step83OnTime (receipt act : Date) : Bool := withinWorkingDays 5 receipt act

/-- Source: DL 127/2013 [decreto] art. 84 n.º 1 (vigor 1900-01-01). The APA tells the EC its project
decision within 40 working days of the request for an opinion. -/
def projectDecisionOnTime (opinionRequest decision : Date) : Bool :=
  withinWorkingDays 40 opinionRequest decision

/-- Source: DL 127/2013 [decreto] art. 84 n.º 2 and 3 (vigor 1900-01-01). The application is refused in the cases of art. 74 n.º 4; the
LA, TURH and TEGEE decisions are only conditions of operation and do not hold up the project decision. -/
def projectApprovable (ground74n4 : Bool) : Bool := !ground74n4

/-- Source: DL 127/2013 [decreto] art. 84 n.º 5 (vigor 1900-01-01). The project decision has effect
for two years from the decision. -/
def projectDecisionEffective (decision t : Date) : Bool :=
  decide (decision ≤ t ∧ t ≤ addMonths decision 24)

/-- Source: DL 127/2013 [decreto] art. 85 n.º 1 (vigor 2023-02-11). Operation only after the APA's final decision. -/
def mayOperateAfterFinalDecision (finalDecisionGiven : Bool) : Bool := finalDecisionGiven

/-- Source: DL 127/2013 [decreto] art. 85 n.º 2 (vigor 2023-02-11). Final decision within 10 working
days of the vistoria. -/
def finalDecisionOnTime (vistoria decision : Date) : Bool := withinWorkingDays 10 vistoria decision

/-- Source: DL 127/2013 [decreto] art. 85 n.º 3 (vigor 2023-02-11). Absent another regime for the
vistoria, it is requested at least 30 days before the planned start of operation. -/
def vistoriaRequestOk (otherRegimeProvidesVistoria : Bool) (request plannedStart : Date) : Bool :=
  otherRegimeProvidesVistoria || decide (request.toDays + 30 ≤ plannedStart.toDays)

/-- Source: DL 127/2013 [decreto] art. 85 n.º 5 (vigor 2023-02-11). The vistoria takes place within
20 working days of the request, with at least 10 days' notice to the applicant. -/
def vistoriaTimingOk (request notice vistoria : Date) : Bool :=
  withinWorkingDays 20 request vistoria &&
    decide (request.toDays ≤ notice.toDays ∧ notice.toDays + 10 ≤ vistoria.toDays)

example : [20, 21].map (fun d => vistoriaTimingOk ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ ⟨2026, 3, 30⟩) =
      [true, false] ∧
    vistoriaTimingOk ⟨2026, 3, 2⟩ ⟨2026, 3, 9⟩ ⟨2026, 3, 31⟩ = false := by
  decide +kernel

/-- Source: DL 127/2013 [decreto] art. 85 n.º 6 (vigor 2023-02-11). A later vistoria request must prove compliance with conditions imposed. -/
def subsequentRequestComplete (conditionsImposed proofAttached : Bool) : Bool := !conditionsImposed || proofAttached

/-- Source: DL 127/2013 [decreto] art. 85 n.º 7 (vigor 2023-02-11). The auto is signed and states conformity with the project and
compliance with earlier conditions. -/
def autoComplete (signed statesConformity statesPriorConditions : Bool) : Bool :=
  signed && statesConformity && statesPriorConditions

/-- Source: DL 127/2013 [decreto] art. 85 n.º 8 (vigor 2023-02-11). Granted if the auto is
favourable and no case of art. 77 n.º 6 requires refusal. -/
def grants85 (v : VistoriaResult) : Bool := v.favourable && !refusalGround v

/-- Source: DL 127/2013 [decreto] art. 85 n.º 8 (vigor 2023-02-11). Refused in the cases of art. 77 n.º 6. -/
def refuses85 (v : VistoriaResult) : Bool := refusalGround v

/-- To the letter both halves of n.º 8 apply to a favourable auto with the LA refused. -/
theorem art85_letter_conflict :
    ∃ v : VistoriaResult, v.favourable = true ∧ refuses85 v = true ∧ grants85 v = false :=
  ⟨⟨true, false, false, false, false, true, false, false⟩, rfl, rfl, rfl⟩

/-- A request made 30 days ahead, a vistoria on its last day and a decision on its own last day end
after the planned start of 1 April 2026. -/
theorem thirty_days_lead_may_not_suffice :
    vistoriaRequestOk false ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ = true ∧
      withinWorkingDays 20 ⟨2026, 3, 2⟩ ⟨2026, 3, 30⟩ = true ∧
      finalDecisionOnTime ⟨2026, 3, 30⟩ ⟨2026, 4, 14⟩ = true := by
  decide +kernel

/-- The last days of arts. 77 n.º 3, 83 n.ºs 1 and 5, and 84 n.º 1, from 2 March 2026. -/
example : [16, 17].map (fun d => analysisOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => step83OnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [28, 29].map (fun d => projectDecisionOnTime ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 86, 89, 90, 91, 95: incineration and co-incineration -/

/-- Source: DL 127/2013 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Hazardous waste with more than 1 % of halogenated organic substances
(milli-percent, expressed as chlorine). -/
def highHalogen (hazardous : Bool) (halogenMilliPct : Nat) : Bool := hazardous && decide (1000 < halogenMilliPct)

/-- Source: DL 127/2013 [decreto] art. 86 n.º 1 and 2 (vigor 1900-01-01). Minimum gas temperature in °C: 850, or 1100 for high-halogen hazardous waste. -/
def requiredTemp (high : Bool) : Nat := if high then 1100 else 850

/-- Source: DL 127/2013 [decreto] art. 86 n.º 1, 2 and 3 (vigor 1900-01-01). The temperature is
reached and held for at least two seconds. -/
def meetsTemperature (high : Bool) (tempC seconds : Nat) : Bool :=
  decide (requiredTemp high ≤ tempC) && decide (2 ≤ seconds)

example : meetsTemperature false 850 1 = false ∧ meetsTemperature false 850 2 = true := by decide

/-- Phase of the furnace. `afterShutDown`: the stop operations are over. -/
inductive FurnacePhase where
  | startUp
  | normal
  | shutDown
  | afterShutDown
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 86 n.º 4 and 5 (vigor 1900-01-01). In incineration plants the
auxiliary burner works below the threshold, during start-up and shut-down, and after the shut-down
while unburned waste is in the chamber. -/
def burnerMustBeOn (isIncineration high : Bool) (tempC : Nat) (phase : FurnacePhase)
    (unburnedWaste : Bool) : Bool :=
  isIncineration && (decide (tempC < requiredTemp high) ||
    match phase with
    | .startUp | .shutDown => true
    | .afterShutDown => unburnedWaste
    | .normal => false)

example : burnerMustBeOn true false 900 .normal true = false ∧
    burnerMustBeOn true false 900 .afterShutDown true = true := by decide

/-- Source: DL 127/2013 [decreto] art. 86 n.º 6 (vigor 1900-01-01). While the burner is required (start-up, shut-down, temperature below
the threshold) in an incineration plant its fuel may not emit more than gasoil would. -/
def burnerFuelOk (isIncineration startupShutdownOrBelow fuelEmitsNoMoreThanGasoil : Bool) : Bool :=
  !(isIncineration && startupShutdownOrBelow) || fuelEmitsNoMoreThanGasoil

theorem high_halogen_is_stricter (h : Bool) : requiredTemp false ≤ requiredTemp h := by
  cases h <;> simp [requiredTemp]

theorem no_burner_in_normal_operation (isInc high unburned : Bool) (t : Nat)
    (h : requiredTemp high ≤ t) : burnerMustBeOn isInc high t .normal unburned = false := by
  simp [burnerMustBeOn]; omega

/-- The duties of art. 89 n.ºs 2 and 3, each of which the APA may waive (n.º 5). The same record
says which were met and which were waived.

Source: DL 127/2013 [decreto] art. 89 n.º 2, 3 and 5 (vigor 1900-01-01). -/
structure ReceptionDuties where
  /-- n.º 2 a) -/
  processInformation : Bool
  /-- n.º 2 b) -/
  composition : Bool
  /-- n.º 2 c) -/
  hazards : Bool
  /-- n.º 3 a) -/
  documentsVerified : Bool
  /-- n.º 3 b) -/
  sampled : Bool

/-- A waiver counts only for an integrated plant burning its own waste, and only for the duty
waived; the data of n.º 1 cannot be waived.

Source: DL 127/2013 [decreto] art. 89 n.º 1, 2, 3 and 5 (vigor 1900-01-01). -/
def mayReceiveHazardous (dataObtained samplingInappropriate integratedOwnWasteOnly : Bool)
    (done waived : ReceptionDuties) : Bool :=
  let met (duty : ReceptionDuties → Bool) := duty done || (integratedOwnWasteOnly && duty waived)
  dataObtained && met (·.processInformation) && met (·.composition) && met (·.hazards) &&
    met (·.documentsVerified) && (met (·.sampled) || samplingInappropriate)

/-- A waiver of the samples alone does not waive the check of the documents. -/
example : mayReceiveHazardous true false true ⟨true, true, true, false, false⟩
      ⟨false, false, false, false, true⟩ = false ∧
    mayReceiveHazardous true false true ⟨true, true, true, true, false⟩
      ⟨false, false, false, false, true⟩ = true := by decide

/-- Source: DL 127/2013 [decreto] art. 89 n.º 4 (vigor 1900-01-01). Samples are kept for at least one month after the operation. -/
def sampleRetentionOk (operation keptUntil : Date) : Bool := decide (addMonths operation 1 ≤ keptUntil)

theorem waiver_needs_integrated_own_waste (data inappropriate : Bool)
    (done waived : ReceptionDuties) :
    mayReceiveHazardous data inappropriate false done waived =
      mayReceiveHazardous data inappropriate false done ⟨false, false, false, false, false⟩ := by
  simp [mayReceiveHazardous]

/-- Source: DL 127/2013 [decreto] art. 90 n.º 1 (vigor 1900-01-01). Burn-out of slag and bottom ash: TOC below 3 % or loss on ignition
below 5 % of dry weight (milli-percent). -/
def burnoutOk (tocMilliPct lossOnIgnitionMilliPct : Nat) : Bool :=
  decide (tocMilliPct < 3000) || decide (lossOnIgnitionMilliPct < 5000)

/-- Source: DL 127/2013 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Infectious hospital waste goes straight into the furnace, not mixed
and without direct handling. -/
def hospitalWasteHandlingOk (mixedWithOtherWaste directlyHandled : Bool) : Bool := !mixedWithOtherWaste && !directlyHandled

/-- Annex VI set of emission limit values. -/
inductive VleSet where
  | part2
  | part3
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 91 n.º 1, 2, 3 and 4 (vigor 2025-08-13). Incineration: part 2. Co-incineration: part 2 for untreated
mixed municipal waste or when more than 40 % of the heat comes from hazardous waste (milli-percent), otherwise part 3. -/
def applicableVleSet (isCoincineration untreatedMixedMunicipal : Bool) (hazardousHeatMilliPct : Nat) : VleSet :=
  if !isCoincineration then .part2
  else if untreatedMixedMunicipal || decide (40000 < hazardousHeatMilliPct) then .part2
  else .part3

theorem forty_percent_is_part3 : applicableVleSet true false 40000 = .part3 := by decide

theorem over_forty_is_part2 (x : Nat) (h : 40000 < x) : applicableVleSet true false x = .part2 := by
  simp [applicableVleSet, h]

/-- Where the wastewater VLE of part 5 apply. -/
inductive CheckPoint where
  | dischargeFromInstallation
  | exitOfTreatmentPlant
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 91 n.º 6 and 7 (vigor 2025-08-13). At the discharge from the installation, or at the exit of a separate plant
treating only that wastewater. -/
def wastewaterCheckPoint (treatedInSeparateDedicatedPlant : Bool) : CheckPoint :=
  if treatedInSeparateDedicatedPlant then .exitOfTreatmentPlant else .dischargeFromInstallation

/-- Source: DL 127/2013 [decreto] art. 91 n.º 5 and 9 (vigor 2025-08-13). Concentration may not exceed the VLE, and dilution to comply is banned. -/
def wastewaterCompliant (concentration vle : Nat) (dilutedToComply : Bool) : Bool :=
  decide (concentration ≤ vle) && !dilutedToComply

/-- Source: DL 127/2013 [decreto] art. 95 n.º 1, 3 and 4 (vigor 1900-01-01). Longest uninterrupted exceedance in minutes: what the LE fixes,
but never beyond four hours. -/
def maxExceedanceMinutes (fixedByApaMinutes : Nat) : Nat := min fixedByApaMinutes 240

/-- Source: DL 127/2013 [decreto] art. 95 n.º 3 (vigor 1900-01-01). After four hours the incineration operations in course are suspended at once. -/
def mustSuspend (elapsedMinutes : Nat) : Bool := decide (240 ≤ elapsedMinutes)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 3 (vigor 1900-01-01). Exceeding the VLE may continue only while the term has not run out. -/
def exceedanceMayContinue (fixedByApaMinutes elapsedMinutes : Nat) : Bool :=
  decide (elapsedMinutes < maxExceedanceMinutes fixedByApaMinutes)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 4 and 5 (vigor 1900-01-01). Accumulated yearly time in abnormal operation per gas-treatment
system must be under sixty hours. -/
def annualAbnormalOk (accumulatedMinutesPerSystem : Nat) : Bool := decide (accumulatedMinutesPerSystem < 3600)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 6 (vigor 1900-01-01). In co-incineration the checks presuppose no hourly mean above twice the VLE. -/
def coincinerationHourlyOk (hourlyMean vle : Nat) : Bool := decide (hourlyMean ≤ 2 * vle)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 7 (vigor 1900-01-01). Particulates from an incineration plant never exceed 150 mg/Nm3 as half-hour means. -/
def particulatesOk (halfHourMeanMgNm3 : Nat) : Bool := decide (halfHourMeanMgNm3 ≤ 150)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 8 (vigor 1900-01-01). The CO and TOC VLE are never exceeded, even in abnormal operation. -/
def coAndTocOk (co coVle toc tocVle : Nat) : Bool := decide (co ≤ coVle) && decide (toc ≤ tocVle)

theorem exceedance_below_four_hours (a e : Nat) (h : exceedanceMayContinue a e = true) : e < 240 := by
  simp [exceedanceMayContinue, maxExceedanceMinutes] at h
  omega

theorem exceedance_and_suspension_exclusive (a e : Nat) :
    ¬ (exceedanceMayContinue a e = true ∧ mustSuspend e = true) := by
  simp [exceedanceMayContinue, maxExceedanceMinutes, mustSuspend]
  omega

/-! ## Arts. 96, 98, 100, 101, 102: solvents -/

/-- Number of trailing years (most recent last) with consumption below the threshold. -/
def trailingYearsBelow (consumption : List Nat) (threshold : Nat) : Nat :=
  ((consumption.reverse).takeWhile (fun c => decide (c < threshold))).length

/-- Source: DL 127/2013 [decreto] art. 96 n.º 2 and 3 (vigor 1900-01-01). An operator may ask for exclusion after three consecutive years below
the part 2 threshold, or after one year when the fall is due to a change of the production process. -/
def mayRequestExclusion (consumption : List Nat) (threshold : Nat) (dueToProcessChange : Bool) : Bool :=
  decide ((if dueToProcessChange then 1 else 3) ≤ trailingYearsBelow consumption threshold)

/-- Source: DL 127/2013 [decreto] art. 96 n.º 5 (vigor 1900-01-01). Above the threshold the operator must notify again. -/
def mustRenotify (consumption threshold : Nat) : Bool := decide (threshold < consumption)

theorem three_years_suffice_for_process_change (c : List Nat) (t : Nat) (h : mayRequestExclusion c t false = true) :
    mayRequestExclusion c t true = true := by
  simp [mayRequestExclusion] at *
  omega

/-- Facts about the installation relevant to being "existente". -/
structure ExistingFacts where
  operatingOn19990329 : Bool
  licenceOrRegistration : Option Date
  completeApplication : Option Date
  startOfOperation : Option Date

/-- Source: DL 127/2013 [decreto] art. 98 n.º 2 (vigor 2025-08-13). Existing installation (narrow reading): operating on 29 March 1999, or licensed
or registered before 1 April 2001, or with a complete application before April 2001, the last two on condition of operating by 1 April 2002. -/
def isExisting (f : ExistingFacts) : Bool :=
  let cut : Date := ⟨2001, 4, 1⟩
  let by2002 := match f.startOfOperation with | some d => decide (d ≤ (⟨2002, 4, 1⟩ : Date)) | none => false
  f.operatingOn19990329 ||
    ((match f.licenceOrRegistration with | some d => decide (d < cut) | none => false) && by2002) ||
    ((match f.completeApplication with | some d => decide (d < cut) | none => false) && by2002)

/-- Source: DL 127/2013 [decreto] art. 98 n.º 2 (vigor 2025-08-13). Wide reading: the 2002 condition applies only to the application limb. -/
def isExistingWide (f : ExistingFacts) : Bool :=
  let cut : Date := ⟨2001, 4, 1⟩
  let by2002 := match f.startOfOperation with | some d => decide (d ≤ (⟨2002, 4, 1⟩ : Date)) | none => false
  f.operatingOn19990329 ||
    (match f.licenceOrRegistration with | some d => decide (d < cut) | none => false) ||
    ((match f.completeApplication with | some d => decide (d < cut) | none => false) && by2002)

theorem existing_readings_differ :
    ∃ f : ExistingFacts, isExisting f = false ∧ isExistingWide f = true :=
  ⟨⟨false, some ⟨2000, 1, 1⟩, none, none⟩, by decide, by decide⟩

theorem narrow_implies_wide (f : ExistingFacts) (h : isExisting f = true) : isExistingWide f = true := by
  unfold isExisting at h
  unfold isExistingWide
  simp only [Bool.or_eq_true, Bool.and_eq_true] at h ⊢
  rcases h with (h | h) | h
  · exact Or.inl (Or.inl h)
  · exact Or.inl (Or.inr h.1)
  · exact Or.inr h

/-- Source: DL 127/2013 [decreto] art. 98 n.º 1 (vigor 2025-08-13). Compliance by the VLE route (a) or by the reduction plan (b). -/
def chapterCompliant (vleRoute reductionPlan : Bool) : Bool := vleRoute || reductionPlan

/-- Source: DL 127/2013 [decreto] art. 98 n.º 3 (vigor 2025-08-13). Diffuse-emission limits may be exceeded if compliance was shown not to be technically
and economically viable, no significant risk is foreseen and the MTD are used. -/
def diffuseDerogationAllowed (shownNotViable noSignificantRisk mtdUsed : Bool) : Bool := shownNotViable && noSignificantRisk && mtdUsed

/-- Source: DL 127/2013 [decreto] art. 98 n.º 4 (vigor 2025-08-13). Coating activities of item 8 that cannot be confined: derogation if shown not
viable and the MTD are used. -/
def coatingDerogationAllowed (item8Coating cannotBeConfined shownNotViable mtdUsed : Bool) : Bool :=
  item8Coating && cannotBeConfined && shownNotViable && mtdUsed

/-- Source: DL 127/2013 [decreto] art. 98 n.º 5 (vigor 2025-08-13). VOC with H340, H350, H350i, H360D or H360F, or halogenated VOC with H341 or H351, must
be confined as far as viable and respect the part 4 VLE. -/
def requiresConfinement (halogenated : Bool) (hazardStatements : List String) : Bool :=
  hazardStatements.any (fun h => h == "H340" || h == "H350" || h == "H350i" || h == "H360D" || h == "H360F")
    || (halogenated && hazardStatements.any (fun h => h == "H341" || h == "H351"))

/-- Source: DL 127/2013 [decreto] art. 98 n.º 6 (vigor 2025-08-13). Two or more activities above the thresholds: the n.º 5 substances meet their
requirements for each activity, the rest meet n.º 1 for each activity or have total emissions no higher than that would give. -/
def multiActivityCompliant (n5SubstancesOk othersEachMeetN1 totalNotAbove : Bool) : Bool :=
  n5SubstancesOk && (othersEachMeetN1 || totalNotAbove)

theorem confinement_for_h350 : requiresConfinement false ["H350"] = true := by decide
theorem no_confinement_for_h341_unhalogenated : requiresConfinement false ["H341"] = false := by decide

/-- Source: DL 127/2013 [decreto] art. 100 n.º 2 (vigor 1900-01-01). Data for year `y` are due by
30 April of year `y + 1`, or the next working day. -/
def annualDataDue (dataYear : Nat) : Date := passaFim ⟨dataYear + 1, 4, 30⟩

example : annualDataDue 2022 = ⟨2023, 5, 2⟩ := by decide +kernel

/-- Source: DL 127/2013 [decreto] art. 100 n.º 2 (vigor 1900-01-01). The submission is on time. -/
def annualDataOnTime (dataYear : Nat) (submitted : Date) : Bool := decide (submitted ≤ annualDataDue dataYear)

/-- Source: DL 127/2013 [decreto] art. 100 n.º 4 a) (vigor 1900-01-01). Continuous monitoring:
quarterly reports, read as three months from the last one; a periodicity does not move. -/
def nextContinuousReportDue (last : Date) : Date := addMonths last 3

/-- Source: DL 127/2013 [decreto] art. 100 n.º 4 b) (vigor 1900-01-01). Spot monitoring report
within 60 consecutive days of the measurement. -/
def spotReportOnTime (measurement report : Date) : Bool :=
  decide (measurement ≤ report) && decide (report ≤ fimDoPrazo measurement 60)

example : [9, 10].map (fun d => spotReportOnTime ⟨2026, 1, 7⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Percentage above which an increase in VOC emissions is a substantial
change: 25 for the lower-threshold activities of the listed items or, wide reading, other items under 10 t/year; 10 otherwise. -/
def substantialThreshold (lowerThresholdListedItems otherItems : Bool) (solventTonsPerYear : Nat) : Nat :=
  if lowerThresholdListedItems || (otherItems && decide (solventTonsPerYear < 10)) then 25 else 10

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Narrow reading: the 10-tonne condition also governs the lower-threshold limb. -/
def substantialThresholdNarrow (lowerThresholdListedItems otherItems : Bool) (solventTonsPerYear : Nat) : Nat :=
  if (lowerThresholdListedItems || otherItems) && decide (solventTonsPerYear < 10) then 25 else 10

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). The change is substantial if emissions rise by more than `pct` percent. -/
def isSubstantialChange (pct oldEmissions newEmissions : Nat) : Bool := decide (oldEmissions * (100 + pct) < newEmissions * 100)

theorem substantial_readings_differ :
    substantialThreshold true false 50 ≠ substantialThresholdNarrow true false 50 := by decide

theorem ten_percent_is_not_substantial_above_cap : isSubstantialChange 10 100 110 = false := by decide

/-- Classification of the altered part. -/
inductive PartClass where
  | newInstallation
  | existingInstallation
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 101 n.º 2 and 3 (vigor 1900-01-01). The altered part is new if the whole installation's VOC emissions exceed
what they would be were the part treated as new, otherwise existing. -/
def alteredPartClass (totalEmissions emissionsIfPartNew : Nat) : PartClass :=
  if emissionsIfPartNew < totalEmissions then .newInstallation else .existingInstallation

/-- Source: DL 127/2013 [decreto] art. 102 (vigor 1900-01-01). Description of a residue for the discharge ban. -/
structure DischargeResidue where
  solid : Bool
  sulfateMotherLiquor : Bool
  sulfateAssociatedAcidResidue : Bool
  chlorideProcessResidue : Bool
  chlorideDilutedFromAbove : Bool
  heavyMetals : Bool
  freeAcidMilliPct : Nat
  treatmentResidueOfBorC : Bool
  neutralisedFilteredOrDecanted : Bool
  metalsOnlyTraces : Bool
  phTenths : Nat

/-- Source: DL 127/2013 [decreto] art. 102 (vigor 1900-01-01). Discharge to any water body, sea or ocean is banned for solids, sulfate-process mother
liquors and their acid residues, chloride-process residues, and the treatment residues of those, except neutralised residues with only
traces of metals and pH above 5.5 before dilution. -/
def dischargeBanned (r : DischargeResidue) : Bool :=
  r.solid ||
  r.sulfateMotherLiquor ||
  (r.sulfateAssociatedAcidResidue && decide (500 < r.freeAcidMilliPct) && r.heavyMetals) ||
  (r.chlorideProcessResidue && r.heavyMetals && (decide (500 < r.freeAcidMilliPct) || r.chlorideDilutedFromAbove)) ||
  (r.treatmentResidueOfBorC && r.heavyMetals &&
    !(r.neutralisedFilteredOrDecanted && r.metalsOnlyTraces && decide (55 < r.phTenths)))

theorem solids_always_banned (r : DischargeResidue) (h : r.solid = true) : dischargeBanned r = true := by
  simp [dischargeBanned, h]

/-! ## Arts. 106, 107: fees -/

/-- Source: DL 127/2013 [decreto] art. 106 n.º 1 and 2 (vigor 1900-01-01). The single fee of the licensing regime applies if there is one; otherwise
the fee fixed by portaria (cents). -/
def feeApplicable (singleFee : Option Cents) (portariaFee : Cents) : Cents :=
  match singleFee with
  | some f => f
  | none => portariaFee

/-- Source: DL 127/2013 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Receipts split 30 % EC and 70 % APA (in units of 10⁻⁵ cent). -/
def ecShare (fee : Cents) : Int := scaled fee 30000
/-- Source: DL 127/2013 [decreto] art. 106 n.º 2 (vigor 1900-01-01). The APA's 70 %. -/
def apaShare (fee : Cents) : Int := scaled fee 70000

/-- Source: DL 127/2013 [decreto] art. 106 n.º 3 (vigor 1900-01-01). Self-assessed payment before the act that starts the procedure. -/
def paidInTime (paymentDay startDay : Nat) : Bool := decide (paymentDay ≤ startDay)

/-- Source: DL 127/2013 [decreto] art. 106 n.º 4 (vigor 1900-01-01). On liminar refusal 70 % of the fee paid is refunded (units of 10⁻⁵ cent). -/
def refundOnLiminarRefusal (feePaid : Cents) : Int := scaled feePaid 70000

/-- Source: DL 127/2013 [decreto] art. 106 n.º 6 and art. 107 n.º 5 (vigor 1900-01-01). Annual update by the consumer price index (milli-percent), rounded up
to the next cent. -/
def updatedFee (fee : Cents) (cpiMilliPct : Int) : Cents :=
  let num := fee * (100000 + cpiMilliPct)
  (num + 99999) / 100000

theorem split_sums_to_fee (fee : Cents) : ecShare fee + apaShare fee = fee * 100000 := by
  simp [ecShare, apaShare, scaled]; rw [← Int.mul_add]; rfl

theorem refund_less_than_fee (fee : Cents) (h : 0 < fee) : refundOnLiminarRefusal fee < fee * 100000 := by
  unfold refundOnLiminarRefusal scaled
  exact Int.mul_lt_mul_of_pos_left (by decide) h

theorem update_never_below_fee (fee : Cents) (cpi : Int) (h0 : 0 ≤ fee) (h : 0 ≤ cpi) : fee ≤ updatedFee fee cpi := by
  show fee ≤ (fee * (100000 + cpi) + 99999) / 100000
  have h1 : fee * 100000 ≤ fee * (100000 + cpi) := Int.mul_le_mul_of_nonneg_left (by omega) h0
  generalize fee * (100000 + cpi) = num at h1 ⊢
  have key : ∀ f n : Int, f * 100000 ≤ n → f ≤ (n + 99999) / 100000 := by intro f n hh; omega
  exact key fee num h1

/-- Shares of the proceeds, milli-percent: (APA, EC, balcão único, other entities in total). -/
structure Shares where
  apa : Int
  ec : Int
  balcao : Int
  others : Int

/-- Source: DL 127/2013 [decreto] art. 107 n.º 4 b) (vigor 1900-01-01). Section IV: 50 % APA, 30 % EC, 5 % balcão único, 15 % among other entities, or to the EC
if none intervened. -/
def sectionIVShares (otherEntities : Nat) : Shares :=
  if otherEntities = 0 then ⟨50000, 45000, 5000, 0⟩ else ⟨50000, 30000, 5000, 15000⟩

/-- Source: DL 127/2013 [decreto] art. 107 n.º 4 a) (vigor 1900-01-01). Section III: APA at least 60 %, 5 % to the balcão único, up to 20 % to each other entity that
spoke in the procedure; with none, everything else reverts to the APA. `others` are the shares of the entities. -/
def sectionIIIValid (apa balcao : Int) (others : List Int) : Bool :=
  decide (balcao = 5000) && decide (60000 ≤ apa) && others.all (fun o => decide (0 ≤ o ∧ o ≤ 20000)) &&
    decide (apa + balcao + others.sum = 100000) && (!others.isEmpty || decide (apa = 95000))

theorem sectionIV_sums (n : Nat) :
    (sectionIVShares n).apa + (sectionIVShares n).ec + (sectionIVShares n).balcao + (sectionIVShares n).others = 100000 := by
  unfold sectionIVShares; split <;> simp

theorem sectionIII_others_cap (apa balcao : Int) (others : List Int) (h : sectionIIIValid apa balcao others = true) :
    others.sum ≤ 35000 := by
  simp [sectionIIIValid] at h
  omega

theorem sectionIII_two_entities_not_both_capped :
    sectionIIIValid 55000 5000 [20000, 20000] = false := by decide

/-- The two licensing procedures of chapter IV. -/
inductive LicensingProcedure where
  | autonomous
  | articulated
  deriving DecidableEq, Repr

/-- The section of chapter IV headed by each procedure: II «Procedimento de licenciamento
autónomo», III «Procedimento de licenciamento articulado». IV is «Requisitos técnicos». -/
def procedureSection : LicensingProcedure → Nat
  | .autonomous => 2
  | .articulated => 3

/-- The two alíneas of art. 107 n.º 4. -/
inductive FeeAllocationRule where
  | alineaA
  | alineaB
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 107 n.º 4 a) and b) (vigor 1900-01-01). The section of
chapter IV to which each alínea sends. -/
def feeRuleSection : FeeAllocationRule → Nat
  | .alineaA => 3
  | .alineaB => 4

/-- The alíneas that apply, by their own words, to the fee of a procedure. -/
def feeRulesFor (procedure : LicensingProcedure) : List FeeAllocationRule :=
  [.alineaA, .alineaB].filter fun rule => feeRuleSection rule == procedureSection procedure

/-- **Finding.** Art. 107 n.º 4 b) sends to a section with no procedure: it never applies. -/
theorem alinea_b_reaches_no_procedure (procedure : LicensingProcedure) :
    FeeAllocationRule.alineaB ∉ feeRulesFor procedure := by
  cases procedure <;> decide

/-- **Finding.** No alínea splits the fee of the autonomous procedure. -/
theorem autonomous_fee_has_no_split : feeRulesFor .autonomous = [] := by decide

/-! ## Art. 110: inspection -/

/-- Risk level of an installation. -/
inductive RiskLevel where
  | highest
  | intermediate
  | lowest
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 110 n.º 5 (vigor 2025-08-13). Maximum months between on-site visits: one year (highest risk), three years (lowest risk);
none stated in between. -/
def maxVisitIntervalMonths : RiskLevel → Option Nat
  | .highest => some 12
  | .intermediate => none
  | .lowest => some 36

/-- Source: DL 127/2013 [decreto] art. 110 n.º 5 (vigor 2025-08-13). The next visit respects the maximum interval for the risk level. -/
def nextVisitOk (risk : RiskLevel) (last next : Date) : Bool :=
  match maxVisitIntervalMonths risk with
  | some m => decide (next ≤ addMonths last m)
  | none => true

/-- Source: DL 127/2013 [decreto] art. 110 n.º 6 (vigor 2025-08-13). After a serious non-compliance
a follow-up visit is made within six months. -/
def followUpOnTime (inspection followUp : Date) : Bool :=
  decide (inspection ≤ followUp ∧ followUp ≤ passaFim (addMonths inspection 6))

/-- Source: DL 127/2013 [decreto] art. 110 n.º 10 and 11 (vigor 2025-08-13). The report goes to the
operator within two months and to the public within four months of the inspection. -/
def reportOnTime (inspection operatorDate publicDate : Date) : Bool :=
  decide (operatorDate ≤ passaFim (addMonths inspection 2)) &&
    decide (publicDate ≤ passaFim (addMonths inspection 4))

example : [16, 17].map (fun d => followUpOnTime ⟨2025, 9, 15⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [17, 18].map (fun d => reportOnTime ⟨2026, 6, 16⟩ ⟨2026, 8, d⟩ ⟨2026, 8, d⟩) =
      [true, false] ∧
    [11, 12].map (fun d => reportOnTime ⟨2026, 1, 10⟩ ⟨2026, 3, 10⟩ ⟨2026, 5, d⟩) =
      [true, false] := by
  decide +kernel

theorem highest_risk_shorter_than_lowest :
    ∃ a b, maxVisitIntervalMonths .highest = some a ∧ maxVisitIntervalMonths .lowest = some b ∧ a < b :=
  ⟨12, 36, rfl, rfl, by decide⟩

/-! ## Arts. 115 and 117: reporting and transitional dates -/

/-- Source: DL 127/2013 [decreto] art. 115 n.º 4 and 8 (vigor 1900-01-01). The annual inventory and report to the Commission start on 1 January 2016. -/
def inventoryDutyApplies (year : Nat) : Bool := decide (2016 ≤ year)

/-- Source: DL 127/2013 [decreto] art. 115 n.º 7 (vigor 1900-01-01). The summary of the three-year
inventories is sent within 12 months of the end of the period. -/
def summaryDue (periodEnd : Date) : Date := passaFim (addMonths periodEnd 12)

example : summaryDue ⟨2027, 12, 31⟩ = ⟨2029, 1, 2⟩ := by decide +kernel

/-- Source: DL 127/2013 [decreto] art. 115 n.º 8 (vigor 1900-01-01). Plants not operating more than 1 500 hours a year as a five-year moving average. -/
def limitedHoursPlant (hoursLastFiveYears : List Nat) : Bool :=
  decide (hoursLastFiveYears.length = 5) && decide (hoursLastFiveYears.sum ≤ 7500)

/-- Parts of the decree-law relevant to the carve-outs of art. 117. -/
inductive Part where
  | chapterIII
  | chapterIV
  | annexV
  | annexVI
  | other
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Parts covered by the 7 January 2014 date: all except chapter III and annex V. -/
def coveredByN1 (p : Part) : Bool := !(p == .chapterIII || p == .annexV)

/-- Source: DL 127/2013 [decreto] art. 117 n.º 2 (vigor 1900-01-01). Parts covered by the 7 July 2015 date: all except chapters III and IV and annexes V and VI. -/
def coveredByN2 (p : Part) : Bool := !(p == .chapterIII || p == .chapterIV || p == .annexV || p == .annexVI)

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Installations of the old annex I in operation and licensed before 7 January 2013, or with a complete
application before it that start operating by 7 January 2014. -/
def n1Installation (inOldAnnex operatingBefore licensedBefore completeApplicationBefore : Bool) (start : Option Date) : Bool :=
  inOldAnnex &&
    ((operatingBefore && licensedBefore) ||
      (completeApplicationBefore && (match start with | some d => decide (d ≤ (⟨2014, 1, 7⟩ : Date)) | none => false)))

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 and 2 (vigor 1900-01-01). Date from which the part
applies to such an installation: 7 January 2014 (n.º 1), 7 July 2015 (n.º 2, installations outside
the old annex I operating before 7 January 2013). `none`: neither number sets a date (a new
installation, or a part they leave out), and art. 120 applies. -/
def applicationDate (p : Part) (n1 : Bool) (outsideOldAnnexOperatingBefore : Bool) : Option Date :=
  if n1 && coveredByN1 p then some ⟨2014, 1, 7⟩
  else if outsideOldAnnexOperatingBefore && coveredByN2 p then some ⟨2015, 7, 7⟩
  else none

/-- Source: DL 127/2013 [decreto] art. 117 n.º 4 and 5 (vigor 1900-01-01). Combustion plants of art. 46 n.º 2 and 3 are covered from 1 January 2016, those of n.º 4
from 7 January 2013. -/
def combustionApplicationDate (art46Para : Nat) : Option Date :=
  if art46Para = 2 || art46Para = 3 then some ⟨2016, 1, 1⟩ else if art46Para = 4 then some ⟨2013, 1, 7⟩ else none

/-- Regime for the confinement of hazardous VOC. -/
inductive ConfinementRegime where
  | transitional
  | art98n5
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 117 n.º 7 (vigor 1900-01-01). Until 1 June 2015 the
transitional wording governs; from then art. 98 n.º 5. -/
def confinementRegime (d : Date) : ConfinementRegime :=
  if d < (⟨2015, 6, 1⟩ : Date) then .transitional else .art98n5

/-- Source: DL 127/2013 [decreto] art. 117 n.º 8 (vigor 1900-01-01). Until 1 June 2015, halogenated VOC with H341, H351, R40 or R68 whose summed mass flow is at least 100 g/h
must respect a VLE of 20 mg/Nm3 on the sum. -/
def transitionalHalogenatedVle (d : Date) (flagged : Bool) (massFlowGramsPerHour : Nat) : Option Nat :=
  if d < (⟨2015, 6, 1⟩ : Date) && flagged && decide (100 ≤ massFlowGramsPerHour) then some 20 else none

/-- Source: DL 127/2013 [decreto] art. 117 n.º 13 (vigor 1900-01-01). Operators of the installations
of n.ºs 1 and 2 (a reading) register by 31 December 2013. -/
def registeredInTime (d : Date) : Bool := decide (d ≤ (⟨2013, 12, 31⟩ : Date))

theorem chapterIV_deferred_only_by_n1 : coveredByN1 .chapterIV = true ∧ coveredByN2 .chapterIV = false := by decide

theorem transitional_ends_before_june_2015 : confinementRegime ⟨2015, 5, 31⟩ = .transitional ∧ confinementRegime ⟨2015, 6, 1⟩ = .art98n5 := by
  decide

/-! ## Arts. 116 and 119 -/

/-- Source: DL 127/2013 [decreto] art. 116 (vigor 1900-01-01). The national plan for reducing emissions of large combustion plants
(DL 178/2003) stays in force until 31 December 2015, inclusive. -/
def pnreInForce (t : Date) : Bool := decide (t ≤ (⟨2015, 12, 31⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 119 d) (vigor 1900-01-01). Art. 32 m) and art. 56 of DL 178/2006 are repealed on the date the portaria of
art. 107 n.º 1 enters into force (`none`: not yet in force). The other items of art. 119 repeal whole acts without a condition. -/
def art119dRepealed (portariaEntryIntoForce : Option Date) (t : Date) : Bool :=
  match portariaEntryIntoForce with
  | some d => decide (d ≤ t)
  | none => false

theorem art119d_not_before_portaria (d t : Date) (h : t < d) : art119dRepealed (some d) t = false := by
  simp only [art119dRepealed]
  have : ¬ d ≤ t := Nat.not_le.mpr h
  simp [this]

end Law.Acts.DL_127_2013.P003
