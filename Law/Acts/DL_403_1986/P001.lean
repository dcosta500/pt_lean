import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 403/86 (Código do Registo Comercial): prazos, caducidade, qualificação e reclamação

## Articles formalized
Decreto art. 2 (transitional rules); Anexo (Código) arts. 15, 16, 18, 19, 29-A, 36-B, 50, 52, 54, 65, 71, 75, 80, 88, 90,
91, 93, 95, 96, 99, 100, 101, 101-B.

## Modelling choices and readings
* Counting rule: art. 115 applies the Código do Registo Predial, whose art. 155 (DL 224/1984) says
  «É havido como prazo de um ou dois dias o designado por 24 ou 48 horas» (n.º 1), «O prazo é
  contínuo» (n.º 2) and «O prazo que termine em sábado, domingo, feriado, [...] transfere-se para o
  primeiro dia útil seguinte» (n.º 3). So the last day of a period for an act passes
  (`fimDiasNoRegisto`, `fimNoRegisto`), the six months of art. 2 n.º 2 of the decree included.
  Validities and durations (arts. 18, 19, 65 and 75) do not pass. Tolerância de ponto and days on
  which the service is closed are not in the calendar.
* Dates are `Law.Date`. `onTime start act k` means that `act` is no later than that last day of `k`
  days after `start`; the day of the trigger is not counted. The statute says "dias úteis" only in
  art. 54 n.º 2.
* Arts. 80 n.º 1 and 93 n.º 1: the 10 days run before the judge, so they are read as procedural
  (`fimProcessual`: suspended in the judicial holidays, the end passed from a closed day). In art.
  80 n.º 1 an arresto and a seizure in insolvency are urgent, with no suspension (CPC, arts. 138
  n.º 1 and 363 n.º 1: «revestem sempre caráter urgente»; CIRE, art. 9 n.º 1: «tem carácter
  urgente»). The three working days with a fine (CPC, art. 139 n.º 5) are left out of both. Other
  reading: only the rule of the registry, without judicial holidays.
* Art. 80 n.º 6: «no prazo de oito dias» is counted as eight days. Other reading (Código Civil,
  art. 279 d)): it is one week.
* Month and year terms use `Law.Prazos.addMonths` (a year is twelve months). A registration governed
  by such a term is read as lapsed when `today` is strictly after the anniversary date (arts. 18 and
  19); this is a reading, the text says only "decorridos". A certificate (art. 75 n.º 2) and the
  free online service (n.º 6) do not exist before the day they start.
* Cross-references to articles outside this batch (art. 3, 4, 5, 6, 7, 8, 9, 10, 28, 48, 64, 112 of the Código) cannot be
  resolved from the text here, so the facts they describe are inputs (`FactRef`, letters of art. 64 n.º 1, grounds of art. 48 n.º 1).
* Art. 15: the five time limits are modelled by `DeadlineClass`; which class a fact falls in (accounts, suspension suit, final
  decision) is an input flag because the defining articles are not in this batch. The exemptions of n.º 6 are applied
  literally and are not transitive (`art15_n6_not_transitive`).
* Art. 29-A: the conservador's decision on a company's opposition (n.º 4) is a judgment, so it is an
  input. The promotion and the opposition of the company count only when dated on or before the end
  of the 10 days and not after `today`. The reimbursement rule of n.º 5 is read as applying whenever
  the conservador ends up registering or refusing, whichever path led there.
* Art. 29-A n.º 5: in «no caso de o conservador indeferir o pedido, deve este entregar à sociedade»,
  "este" is read as the applicant, as in the first half of the sentence (`applicantPaysCompany`);
  the 2006 republication has «rejeitar o pedido do requerente, deve este entregar». Other reading:
  "este" is the conservador, and the conservatória pays.
* Art. 36-B: "justificação" requires both a timely presentation and a "motivo devidamente comprovado" (input). The three-day period
  of n.º 5 for fixing the new date is read as running from the justification. n.os 5 and 6 allow any number of justified
  postponements (`postponements_never_cost_the_right`); the text sets no cap.
* Art. 52: the grounds of art. 48 n.º 1 are letters; the conservatória-side facts (deficiency can be filled officiously,
  would need a new request, omitted public-body document unobtainable) are inputs.
* Arts. 52 n.º 2 and 80 n.º 1: until the end of the period, an act not yet done leaves the matter
  pending.
* Art. 65: the validity periods of the provisional inscriptions are expressed per (n.º, alínea) of art. 64 (not in this batch);
  any other provisional inscription falls back on the six months of art. 18 n.º 3. Inscriptions that are also provisional on another
  ground take the validity of that ground (n.º 2, "se não forem também provisórias com outro fundamento").
* Art. 71 n.º 3: the "prazo previsto no n.º 1" is "imediatamente"; no numeric term is encoded for it.
* Art. 91 n.º 6: the ten days run from the close of the evidence (input date), the text gives no start.
* Art. 99: the claim period is counted in `Date.toDays` from the end of the registration period; n.º 2 replaces the start by the notification.
* Art. 101 n.º 2: the challenge goes in at the conservatória, which sustains or repairs its decision
  (art. 101-B n.º 1), so the end passes from a Saturday, a Sunday or a holiday (Código do Registo
  Predial, art. 155 n.º 3, applied through art. 115). The other reading: it is an act in court, and
  the judicial holidays also move the end.
* Art. 100 n.º 2: the 48 hours are two days (DL 224/1984, art. 155 n.º 1) from the day of the
  ruling.

## Observations
DL 76-A/2006 [decreto] art. 61 c) says «São revogados: [...] os artigos 19.º, 21.º, 24.º», «os
artigos 79.º e 80.º» and «os artigos 98.º, 99.º, 100.º» of this Código, and the republication in its
annex II prints «(Revogado.)» for arts. 19, 80, 99 and 100. The DB text of DL 403/1986 still gives
them as in force, and this module formalizes the text of the batch.

## Findings
Art. 16 n.º 2 sends the court secretariats to «as decisões previstas no n.º 6 do artigo anterior»,
and art. 15 n.º 6 speaks of no decision; «O registo das decisões finais» is in n.º 8
(`art16_remete_para_numero_errado`). In the 2006 republication the number was right (DL 76-A/2006,
annex II, art. 15 n.º 6), so this is not a consolidation running behind. The module reads the
monthly duty of the secretariats as covering those decisions.

## Left out
Art. 15 n.º 1 cross-referred contents; art. 18 n.º 4 (the lapse is annotated once verified); art.
29-A n.º 6 (appeal route, only a pointer to art. 101); art. 36-B n.º 3 delivery by registered letter
beyond the content check; art. 50 n.º 3 (the date of notification is annotated); art. 52 n.os 4, 6
(revoked) and 8 (no appeal); art. 71 n.º 4 (certificates carry the indications required by Community
law); art. 75 n.os 3 to 5 (form of electronic certificates; evidential equivalence); art. 80 n.º 2
(citation of heirs); art. 88 n.os 2 (pointer); art. 91 n.os 3 to 5 (evidence methods); art. 96 n.º
4; art. 101-B n.º 4 (electronic processing by portaria).
-/

namespace Law.Acts.DL_403_1986.P001

open Law
open Law.Prazos (roll roll_mono calendario addMonths fimNoRegisto passaFimNoRegisto fimProcessual)

/-! ### Calendar helpers -/

/-- Day `day` of the month that is `n` months after the month of `d`. -/
def dayOfMonthAfter (d : Date) (n day : Nat) : Date :=
  let t := addMonths ⟨d.y, d.m, 1⟩ n
  ⟨t.y, t.m, day⟩

/-- Last day of a period of `k` days for an act of the registry, passed to the next working day.
Source: DL 224/1984 [decreto] art. 155 n.os 2 and 3 (vigor 2013-09-01), through DL 403/1986 [anexo]
art. 115 (vigor 1990-01-01). -/
def fimDiasNoRegisto (inicio : Date) (k : Nat) : Date := passaFimNoRegisto (Date.addDays inicio k)

/-- `act` is no later than the last day of the `k` days after `start`. -/
def onTime (start act : Date) (k : Nat) : Bool :=
  decide (act.toDays ≤ (fimDiasNoRegisto start k).toDays)

/-- The act exists on `today` and was done by the end of the `k` days after `start`. -/
def actCounts (start today : Date) (k : Nat) (act : Option Date) : Bool :=
  act.any fun a => onTime start a k && decide (a ≤ today)

/-- The later of two dates. -/
def Date.maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ### Decreto art. 2: transitional rules -/

/-- Source: DL 403/1986 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The art. 19 term is counted from the registration date,
including time elapsed before the Código entered into force (not from the entry into force). -/
def art19CountStart (registration _entryIntoForce : Date) : Date := registration

/-- Source: DL 403/1986 [decreto] art. 2 n.º 2 (vigor 1900-01-01). A registration that was not subject to lapse under the old law
may be renewed in the six months after the Código entered into force. -/
def renewableUnderTransitionalRule (lapsedUnderOldLaw : Bool) (entryIntoForce today : Date) : Bool :=
  !lapsedUnderOldLaw && decide (entryIntoForce.toDays < today.toDays)
    && decide (today ≤ fimNoRegisto entryIntoForce 6)

/-- The six months end on Saturday, 13 June 1987: the last day is Monday the 15th. -/
example : [15, 16].map (fun d =>
    renewableUnderTransitionalRule false ⟨1986, 12, 13⟩ ⟨1987, 6, d⟩) = [true, false] := by
  decide +kernel

/-! ### Art. 15: mandatory registration and its deadlines -/

/-- A reference to a fact of the Código: article, number (0 if none), letter (if any). -/
structure FactRef where
  art : Nat
  num : Nat
  letter : Option Char

/-- Source: DL 403/1986 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Whether registration of a fact is mandatory: art. 3 n.º 1 a) to c) and e) to z),
art. 3 n.º 2, art. 4, art. 5 a), e), f), arts. 6, 7, 8 and art. 10 c), d). -/
def isMandatory (f : FactRef) : Bool :=
  match f.art with
  | 3 => (f.num == 1 && (match f.letter with
            | some c => (decide ('a' ≤ c) && decide (c ≤ 'c')) || (decide ('e' ≤ c) && decide (c ≤ 'z'))
            | none => false)) || f.num == 2
  | 4 | 6 | 7 | 8 => true
  | 5 => f.letter == some 'a' || f.letter == some 'e' || f.letter == some 'f'
  | 10 => f.letter == some 'c' || f.letter == some 'd'
  | _ => false

/-- The kinds of proceeding of art. 9. -/
inductive Art9Kind
  | mainAction | injunction | injunctionProcedure | decision
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 15 n.os 5 and 6 (vigor 1900-01-01). Registration of the
actions, decisions and injunctions of art. 9 is mandatory, except that the procedure is not if the
injunction's registration is already requested, and the injunction is not if the main action's is.
-/
def art9Mandatory (k : Art9Kind)
    (injunctionRegistrationRequested mainActionRegistrationRequested : Bool) : Bool :=
  match k with
  | .mainAction | .decision => true
  | .injunction => !mainActionRegistrationRequested
  | .injunctionProcedure => !injunctionRegistrationRequested

/-- The exemptions of n.º 6 do not reach decisions. -/
example : art9Mandatory .decision true true = true := by decide

/-- The exemptions of n.º 6 are not transitive: a procedure stays mandatory when only the main action (not the injunction)
has been requested, even though the injunction itself would then be exempt. -/
theorem art15_n6_not_transitive :
    art9Mandatory .injunctionProcedure false true = true ∧ art9Mandatory .injunction false true = false := by decide

/-- Which of the time limits of art. 15 applies to a mandatory fact. -/
inductive DeadlineClass
  | titling | decreePublication | accounts | suspensionSuit | finalDecision
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 15 n.os 2, 3, 4, 7 and 8 (vigor 1900-01-01). Chooses the class:
art. 5 a), e) and f) run from the decree (n.º 3), accounts from the fiscal year end (n.º 4),
suspension suits from filing (n.º 7), their final decisions from res judicata (n.º 8), all else from
titling (n.º 2). -/
def deadlineClass (f : FactRef) (isAccounts isSuspensionSuit isFinalDecision : Bool) : DeadlineClass :=
  if f.art == 5 && (f.letter == some 'a' || f.letter == some 'e' || f.letter == some 'f') then
    .decreePublication
  else if isAccounts then .accounts
  else if isSuspensionSuit then .suspensionSuit
  else if isFinalDecision then .finalDecision
  else .titling

/-- Art. 5 b) is not one of the facts of n.º 3. -/
example : deadlineClass ⟨5, 0, some 'b'⟩ false false false = .titling ∧
    deadlineClass ⟨5, 0, some 'a'⟩ false false false = .decreePublication := by decide

/-- Source: DL 403/1986 [anexo] art. 15 n.os 2, 3, 4, 7 and 8 (vigor 1900-01-01). Last day to request registration: two months from the trigger
date (titling, decree publication, filing of the suit, res judicata), or the 15th of the 7th month after the fiscal year end for accounts. -/
def filingDeadline (c : DeadlineClass) (trigger : Date) : Date :=
  match c with
  | .accounts => passaFimNoRegisto (dayOfMonthAfter trigger 7 15)
  | _ => fimNoRegisto trigger 2

/-- Source: DL 403/1986 [anexo] art. 15 n.º 4 (vigor 1900-01-01). A company with a calendar fiscal year ending 31 December 2023 must request registration of its accounts by 15 July 2024. -/
theorem accounts_deadline_calendar_year :
    filingDeadline .accounts ⟨2023, 12, 31⟩ = ⟨2024, 7, 15⟩ := by decide +kernel

/-- 15 July 2023 and 14 March 2026 are Saturdays: the last day is the Monday after. -/
example : filingDeadline .accounts ⟨2022, 12, 31⟩ = ⟨2023, 7, 17⟩ ∧
    filingDeadline .titling ⟨2026, 1, 14⟩ = ⟨2026, 3, 16⟩ := by decide +kernel

/-- A request is timely if made on or before the deadline. -/
def filingTimely (c : DeadlineClass) (trigger requested : Date) : Bool :=
  decide (requested ≤ filingDeadline c trigger)

/-! ### Art. 16: monthly lists -/

/-- Who must send a monthly list. -/
inductive Sender
  | notary | courtSecretariat
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 16 n.os 1 and 2 (vigor 1900-01-01). The list for documents (notaries) or decisions (court secretariats) of a month is due by the 15th of the following month. -/
def monthlyListDeadline (_s : Sender) (month : Date) : Date :=
  passaFimNoRegisto (dayOfMonthAfter month 1 15)

/-- 15 March 2026 is a Sunday. -/
example : monthlyListDeadline .notary ⟨2026, 2, 10⟩ = ⟨2026, 3, 16⟩ := by decide +kernel

/-- Source: DL 403/1986 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The number of art. 15 that it
cites for the decisions that the court secretariats list. -/
def art16CitedNumber : Nat := 6

/-- Source: DL 403/1986 [anexo] art. 15 n.os 6 and 8 (vigor 1900-01-01). The words of these two
numbers, by number; the others are not needed here. -/
def art15Words : Nat → String
  | 6 => "O registo do procedimento cautelar não é obrigatório se já se encontrar pedido o \
      registo da providência cautelar requerida e o registo desta não é obrigatório se já se \
      encontrar pedido o registo da acção principal."
  | 8 => "O registo das decisões finais proferidas nas acções e procedimentos referidos no número \
      anterior deve ser pedido no prazo de dois meses a contar do trânsito em julgado."
  | _ => ""

/-- Whether `word` occurs in a text. -/
def occursIn (word : List Char) : List Char → Bool
  | [] => word.isEmpty
  | c :: rest => word.isPrefixOf (c :: rest) || occursIn word rest

/-- **Finding.** The number that art. 16 n.º 2 cites for the decisions speaks of none, not even by
the stem «decis»; the final decisions are in n.º 8. -/
theorem art16_remete_para_numero_errado :
    occursIn "decis".data (art15Words art16CitedNumber).data = false ∧
      occursIn "decisões finais".data (art15Words 8).data = true := by
  decide +kernel

/-- Source: DL 403/1986 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The list goes to the conservatória in the concelho of the registered entity's seat (concelho codes are inputs). -/
def listAddressedCorrectly (concelhoOfConservatoria concelhoOfSeat : Nat) : Bool :=
  concelhoOfConservatoria == concelhoOfSeat

/-! ### Art. 18: lapse -/

/-- Source: DL 403/1986 [anexo] art. 18 n.os 2 and 3 (vigor 1900-01-01). Provisional registration is valid for six months unless another term is given; it lapses once that term has passed without conversion or renewal. -/
def provisionalLapsed (registration today : Date) (otherTermMonths : Option Nat) (convertedInTime renewedInTime : Bool) : Bool :=
  !convertedInTime && !renewedInTime && decide (addMonths registration (otherTermMonths.getD 6) < today)

/-- Source: DL 403/1986 [anexo] art. 18 n.º 1 (vigor 1900-01-01). A registration lapses by operation of law or when the term of the underlying business ends. -/
def registrationLapses (byOperationOfLaw : Bool) (businessTermEnd : Option Date) (today : Date) : Bool :=
  byOperationOfLaw || (match businessTermEnd with | some e => decide (e < today) | none => false)

/-! ### Art. 19: special lapse terms -/

/-- Kinds of registration with a special term. -/
inductive RegKind
  | arresto | penhora | penhor | consignacaoRendimentos | apreensao | arrolamento | otherInjunction | prestacaoContas
  | usufrutoQuotas | usufrutoPartesSociais | mandatoComercial
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 19 n.os 1 and 2 (vigor 1900-01-01). Lapse term in years: 10 for the seizure-type registrations and accounts, 50 for usufruct of quotas/shares and commercial mandate. -/
def lapseYears : RegKind → Nat
  | .usufrutoQuotas | .usufrutoPartesSociais | .mandatoComercial => 50
  | _ => 10

/-- Source: DL 403/1986 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Expiry date after `renewals` renewals, each for a period equal to the original. -/
def expiry (k : RegKind) (registration : Date) (renewals : Nat) : Date :=
  addMonths registration (12 * (lapseYears k * (renewals + 1)))

/-- Source: DL 403/1986 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Lapsed once the expiry date (read as the anniversary) has passed. -/
def lapsedByTerm (k : RegKind) (registration today : Date) (renewals : Nat) : Bool :=
  decide (expiry k registration renewals < today)

/-- `n` years after a date, counted as `12 * n` months. -/
theorem addMonths_years (d : Date) (n : Nat) :
    addMonths d (12 * n) = ⟨d.y + (d.m - 1) / 12 + n, (d.m - 1) % 12 + 1,
      min d.d (Date.daysInMonth (d.y + (d.m - 1) / 12 + n) ((d.m - 1) % 12 + 1))⟩ := by
  have hy : (d.m - 1 + 12 * n) / 12 = (d.m - 1) / 12 + n := by omega
  have hm : (d.m - 1 + 12 * n) % 12 = (d.m - 1) % 12 := by omega
  simp only [addMonths, hy, hm, Nat.add_assoc]

/-- Each renewal moves the expiry date later (for plausible calendar dates). -/
theorem expiry_strictly_later_with_renewal (k : RegKind) (r : Date) (n : Nat) (hd : r.d ≤ 31) :
    (expiry k r n).key < (expiry k r (n + 1)).key := by
  have h : 0 < lapseYears k := by cases k <;> decide
  have h4 : lapseYears k * (n + 1 + 1) = lapseYears k * (n + 1) + lapseYears k := by
    rw [Nat.mul_succ]
  simp only [expiry, addMonths_years, Date.key]
  rw [h4]
  generalize lapseYears k * (n + 1) = a
  generalize Date.daysInMonth (r.y + (r.m - 1) / 12 + a) ((r.m - 1) % 12 + 1) = x
  generalize Date.daysInMonth (r.y + (r.m - 1) / 12 + (a + lapseYears k)) ((r.m - 1) % 12 + 1) = z
  omega

/-- Usufruct of quotas and commercial mandate outlast seizure-type registrations by 40 years. -/
theorem long_term_kinds_outlast : lapseYears .mandatoComercial = lapseYears .penhora + 40 := by decide

/-- Art. 2 n.º 1 of the decree shows its bite: a penhora registered in 1970 is already lapsed on 1
January 1987 when counted from its own date, but would not be if counting started at the entry into
force (here taken as 1 January 1987). A registration not subject to lapse under the old law may
still be renewed in the six months of art. 2 n.º 2 (`renewableUnderTransitionalRule`), which this
statement leaves aside. -/
theorem decree_art2_counts_pre_entry_time :
    lapsedByTerm .penhora (art19CountStart ⟨1970, 3, 1⟩ ⟨1987, 1, 1⟩) ⟨1987, 1, 1⟩ 0 = true ∧
    lapsedByTerm .penhora ⟨1987, 1, 1⟩ ⟨1987, 1, 1⟩ 0 = false := by decide

/-! ### Art. 29-A: registration promoted by the conservatória -/

/-- Outcome of a request under art. 29-A. -/
inductive PromotionOutcome
  | notApplicable | pending | promotedByCompany | registeredByDefault | registeredAfterOpposition | refusedAfterOpposition | oppositionAwaitingDecision
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 29-A n.os 1 to 4 (vigor 2007-01-18). After a request (the
company did not promote, art. 29 n.º 5), it is notified and has 10 days to promote or to oppose
(then the conservador decides); if it does neither in time, the conservatória registers. -/
def promotionOutcome (requested : Bool) (notified today : Date) (promoted opposed : Option Date)
    (conservadorRegisters : Option Bool) : PromotionOutcome :=
  if !requested then .notApplicable
  else if actCounts notified today 10 promoted then .promotedByCompany
  else if actCounts notified today 10 opposed then
    (match conservadorRegisters with
     | some true => .registeredAfterOpposition
     | some false => .refusedAfterOpposition
     | none => .oppositionAwaitingDecision)
  else if onTime notified today 10 then .pending
  else .registeredByDefault

/-- An opposition filed by the end of the 10 days never leads to the automatic registration of
n.º 3. -/
theorem timely_opposition_blocks_default (n t o : Date) (p : Option Date) (d : Option Bool)
    (h : actCounts n t 10 (some o) = true) :
    promotionOutcome true n t p (some o) d ≠ .registeredByDefault := by
  unfold promotionOutcome
  rw [h]
  cases actCounts n t 10 p
  · cases d with
    | none => simp
    | some b => cases b <;> simp
  · simp

/-- Notified on 4 March 2026, the company has until Monday the 16th; an opposition of May is late.
-/
example : promotionOutcome true ⟨2026, 3, 4⟩ ⟨2026, 3, 15⟩ none none none = .pending ∧
    promotionOutcome true ⟨2026, 3, 4⟩ ⟨2026, 3, 17⟩ none none none = .registeredByDefault ∧
    promotionOutcome true ⟨2026, 3, 4⟩ ⟨2026, 6, 1⟩ none (some ⟨2026, 5, 1⟩) none =
      .registeredByDefault ∧
    promotionOutcome true ⟨2026, 3, 4⟩ ⟨2026, 6, 1⟩ none (some ⟨2026, 3, 16⟩) none =
      .oppositionAwaitingDecision := by decide +kernel

/-- Who pays whom after a decision. -/
inductive Reimbursement
  | none | companyPaysApplicant | applicantPaysCompany
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 29-A n.º 5 (vigor 2007-01-18). If the registration is made the
company refunds the applicant's fees; if the request is refused the applicant refunds the
company's. -/
def reimbursement : PromotionOutcome → Reimbursement
  | .registeredByDefault | .registeredAfterOpposition => .companyPaysApplicant
  | .refusedAfterOpposition => .applicantPaysCompany
  | _ => .none

/-! ### Art. 36-B: notification of the withdrawing shareholder (SE transfer of seat) -/

/-- The contents the auto of n.º 2 must show. -/
structure RequestAuto where
  identifiesPartner : Bool
  statesIntentionToAcquire : Bool
  requestsDateAndNotification : Bool

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 2 (vigor 2007-01-01). A verbal request is reduced to an auto that must contain items a), b) and c). -/
def RequestAuto.complete (a : RequestAuto) : Bool :=
  a.identifiesPartner && a.statesIntentionToAcquire && a.requestsDateAndNotification

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 3 (vigor 2007-01-01). The conservatória notifies the partner by registered letter within three days, repeating the auto's items and warning of loss of the right. -/
def notificationValid (request notified : Date) (registeredLetter includesAutoItems includesLossWarning : Bool) : Bool :=
  onTime request notified 3 && registeredLetter && includesAutoItems && includesLossWarning

/-- Requested on 5 March 2026: the third day is a Sunday. -/
example : notificationValid ⟨2026, 3, 5⟩ ⟨2026, 3, 9⟩ true true true = true := by decide +kernel

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 4 (vigor 2007-01-01). A justification is accepted if the reason is duly proven and presented within five days of the fixed date. -/
def justificationAccepted (fixedDate : Date) (justifiedOn : Option Date) (reasonProven : Bool) : Bool :=
  match justifiedOn with
  | some d => reasonProven && onTime fixedDate d 5
  | none => false

/-- Date fixed for 10 March 2026: the fifth day is a Sunday, and the 16th is still in time. -/
example : [16, 17].map (fun d =>
    justificationAccepted ⟨2026, 3, 10⟩ (some ⟨2026, 3, d⟩) true) = [true, false] := by
  decide +kernel

/-- Outcome of the hearing date. -/
inductive ExonerationStep
  | awaitingSession | contractCelebrated | newDateToBeFixed | rightLost
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 36-B n.os 5 and 6 (vigor 2007-01-01). A sequence of (attended, justification accepted) per fixed date; attending ends the matter, an accepted justified absence leads to a new date, any other absence loses the right. -/
def exonerationRun : List (Bool × Bool) → ExonerationStep
  | [] => .awaitingSession
  | (attended, justified) :: rest =>
    if attended then .contractCelebrated
    else if justified then (match rest with | [] => .newDateToBeFixed | _ => exonerationRun rest)
    else .rightLost

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 5 (vigor 2007-01-01). The new date must be fixed and notified within the three days of n.º 3, read as running from the justification. -/
def newDateNotificationTimely (justifiedOn notified : Date) : Bool := onTime justifiedOn notified 3

example : newDateNotificationTimely ⟨2026, 3, 5⟩ ⟨2026, 3, 9⟩ = true := by decide +kernel

/-- The statute sets no cap on postponements: any number of justified absences never costs the right. -/
theorem postponements_never_cost_the_right : ∀ n, exonerationRun (List.replicate n (false, true)) ≠ .rightLost
  | 0 => by decide
  | 1 => by decide
  | n + 2 => by
    have ih := postponements_never_cost_the_right (n + 1)
    simpa [exonerationRun, List.replicate] using ih

/-! ### Art. 50: notification of refusal and provisional dispatches -/

/-- Source: DL 403/1986 [anexo] art. 50 n.º 1 (vigor 2008-07-21). Dispatches of refusal or provisionality are notified within the two following days. -/
def dispatchNotificationTimely (dispatch notified : Date) : Bool := onTime dispatch notified 2

/-- Dispatch of 5 March 2026: the second day is a Saturday. -/
example : dispatchNotificationTimely ⟨2026, 3, 5⟩ ⟨2026, 3, 9⟩ = true := by decide +kernel

/-- Source: DL 403/1986 [anexo] art. 50 n.º 1 (vigor 2008-07-21). A request may be dispatched before an earlier-presented one only if the latter is under suprimento de deficiências (art. 52). -/
def mayDispatchBefore (presentedFirst presentedOther : Nat) (otherUnderSuprimento : Bool) : Bool :=
  decide (presentedFirst ≤ presentedOther) || otherUnderSuprimento

/-- Source: DL 403/1986 [anexo] art. 50 n.º 2 (vigor 2008-07-21). The qualification as provisional by nature must be notified in the same period, except for art. 64 n.º 1 a), c), n). -/
def provisionalByNatureMustBeNotified (art64n1Letter : Char) : Bool :=
  !(art64n1Letter == 'a' || art64n1Letter == 'c' || art64n1Letter == 'n')

/-! ### Art. 52: supply of deficiencies -/

/-- Facts about a deficiency in a registration by transcription. -/
structure Deficiency where
  fillableOfficiously : Bool
  needsNewRequest : Bool
  /-- Letter of art. 48 n.º 1 of the refusal ground, if the deficiency is one. -/
  refusalGroundLetter : Option Char
  omittedPublicBodyDocument : Bool
  publicBodyInfoUnobtainable : Bool

/-- Source: DL 403/1986 [anexo] art. 52 n.º 2 (vigor 2015-11-01). The communication-and-5-days route is open if not officiously fillable, no new request is needed and the ground is not art. 48 n.º 1 c) to e) or h). -/
def Deficiency.communicationRoute (d : Deficiency) : Bool :=
  !d.fillableOfficiously && !d.needsNewRequest &&
    !(match d.refusalGroundLetter with
      | some c => c == 'c' || c == 'd' || c == 'e' || c == 'h'
      | none => false)

/-- Result of the supply procedure. -/
inductive SupplyResult
  | suppliedOfficiously | suppliedByInterested | laidWithoutSupply | pending | provisionalOrRefused
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 52 n.os 1 to 3 and 7 (vigor 2015-11-01). Officious supply (n.º
1); else within five days of the communication, with payment (n.os 2 and 7); neither provisional nor
refused when public-body documents could not be obtained and the interested asked in time that the
service obtain them (n.º 3); pending until the five days end. -/
def supplyResult (d : Deficiency) (communicated today : Date) (supplied : Option Date)
    (askedToObtainInTime paid : Bool) : SupplyResult :=
  if d.fillableOfficiously then .suppliedOfficiously
  else if !d.communicationRoute then .provisionalOrRefused
  else if d.omittedPublicBodyDocument && d.publicBodyInfoUnobtainable && askedToObtainInTime
      && paid then .laidWithoutSupply
  else if actCounts communicated today 5 supplied && paid then .suppliedByInterested
  else if onTime communicated today 5 then .pending
  else .provisionalOrRefused

/-- Communicated on 10 March 2026: the last day is Monday the 16th, and nothing is lost before. -/
example :
    let d : Deficiency := ⟨false, false, none, false, false⟩
    supplyResult d ⟨2026, 3, 10⟩ ⟨2026, 3, 16⟩ (some ⟨2026, 3, 16⟩) false true =
      .suppliedByInterested ∧
    supplyResult d ⟨2026, 3, 10⟩ ⟨2026, 3, 16⟩ none false false = .pending ∧
    supplyResult d ⟨2026, 3, 10⟩ ⟨2026, 3, 17⟩ none false false = .provisionalOrRefused := by
  decide +kernel

/-- Source: DL 403/1986 [anexo] art. 52 n.º 5 (vigor 2015-11-01). A missing title (art. 48 n.º 1 b))
can be supplied if the fact predates the presentation: earlier date, or same date with an earlier
time stated in the title. Times are minutes after midnight. -/
def missingTitleSuppliable (factDate : Date) (factMinute : Option Nat) (presentationDate : Date)
    (presentationMinute : Nat) : Bool :=
  decide (factDate.toDays < presentationDate.toDays) ||
    (decide (factDate = presentationDate) &&
      (match factMinute with | some h => decide (h < presentationMinute) | none => false))

/-- Signed at 10:15 and presented at 10:45 of the same day. -/
example : missingTitleSuppliable ⟨2026, 3, 4⟩ (some 615) ⟨2026, 3, 4⟩ 645 = true := by decide

/-! ### Art. 54: term and order of registrations -/

/-- Source: DL 403/1986 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Registration by transcription within 10 days of presentation (counted from the diary annotation date, a reading). -/
def transcriptionOnTime (presented done : Date) : Bool := onTime presented done 10

/-- Presented on 4 March 2026: the tenth day is a Saturday. -/
example : transcriptionOnTime ⟨2026, 3, 4⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-- Source: DL 403/1986 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Urgent registration is due within one working day. -/
def urgentOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 1)

/-- Source: DL 403/1986 [anexo] art. 54 n.os 1 and 2 (vigor 1900-01-01). A registration may be done before an earlier annotated one if that is under suprimento, or if urgent and not dependent on it. -/
def mayRegisterBeforeEarlier (urgent dependsOnEarlier earlierUnderSuprimento : Bool) : Bool :=
  earlierUnderSuprimento || (urgent && !dependsOnEarlier)

/-- Source: DL 403/1986 [anexo] art. 54 n.º 3 (vigor 1900-01-01). The mention for a deposit registration is made the same day it is requested. -/
def depositMentionOnTime (requested made : Date) : Bool := decide (made = requested)

/-! ### Art. 65: special validity of provisional inscriptions -/

/-- How long a provisional inscription is valid. -/
inductive Validity
  | months (n : Nat)
  | noLapse
  | tiedToPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 65 n.os 1 to 5 (vigor 1900-01-01). Validity of a provisional inscription of art. 64 (number, letter): 1 year for n.º 1 a) to c); 5 years for n.º 1 e), n.º 2 c) and d) unless also provisional on another ground; none for n.º 1 n); that of the registration it depends on for n.º 2 b); otherwise 6 months (art. 18 n.º 3). -/
def provisionalValidity (num : Nat) (letter : Char) (otherGround : Option Validity) : Validity :=
  match num, letter with
  | 1, 'a' | 1, 'b' | 1, 'c' => .months 12
  | 1, 'e' | 2, 'c' | 2, 'd' => otherGround.getD (.months 60)
  | 1, 'n' => .noLapse
  | 2, 'b' => .tiedToPrincipal
  | _, _ => .months 6

/-- Source: DL 403/1986 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Expiry of a five-year inscription
after `renewals` renewals, each for an equal period and only on proof that the reason for
provisionality persists. -/
def fiveYearExpiry (start : Date) (renewals : Nat) : Date := addMonths start (60 * (renewals + 1))

/-- How an inscription relates to a provisional registration (n.º 4). -/
inductive Dependence
  | dependent | incompatible
  deriving DecidableEq, Repr

/-- What happens to the principal registration. -/
inductive PrincipalEvent
  | convertedToDefinitive | cancelledOrLapsed
  deriving DecidableEq, Repr

/-- Fate of the related inscription. -/
inductive Fate
  | convertedOfficiously | lapses | followsPrincipalTerm
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Conversion of the registration converts dependent inscriptions and lapses incompatible ones; cancellation or lapse of the provisional registration converts the incompatible inscription (the dependent one simply ends with the registration's term). -/
def fate : Dependence → PrincipalEvent → Fate
  | .dependent, .convertedToDefinitive => .convertedOfficiously
  | .incompatible, .convertedToDefinitive => .lapses
  | .incompatible, .cancelledOrLapsed => .convertedOfficiously
  | .dependent, .cancelledOrLapsed => .followsPrincipalTerm

/-- For an incompatible inscription the two possible events have opposite outcomes: it survives the principal registration's
death and perishes with its success. -/
theorem incompatible_inverts : fate .incompatible .convertedToDefinitive = .lapses ∧
    fate .incompatible .cancelledOrLapsed = .convertedOfficiously := by decide

/-- The art. 65 fixed terms (1 year, 5 years) all exceed the six-month default of art. 18 n.º 3. -/
theorem fixed_terms_exceed_default : ∀ (num : Nat) (c : Char) (n : Nat),
    provisionalValidity num c none = .months n → 6 ≤ n := by
  intro num c n h
  unfold provisionalValidity at h
  split at h <;> simp_all <;> omega

/-! ### Art. 71: publication -/

/-- Source: DL 403/1986 [anexo] art. 71 n.os 1 and 2 (vigor 1900-01-01). Publications under art. 70 n.º 4 are promoted within five days of the registration. -/
def publicationOnTime (registered published : Date) : Bool := onTime registered published 5

/-- Registered on 10 March 2026: the fifth day is a Sunday. -/
example : publicationOnTime ⟨2026, 3, 10⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-- Basis of a publication. -/
inductive PublicationBasis
  | electronicData | certificate
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Publication rests on electronic data, and on certificates only when that channel is unavailable. -/
def publicationBasis (electronicAvailable : Bool) : PublicationBasis :=
  if electronicAvailable then .electronicData else .certificate

/-- Who may sign the annotation of publication. -/
inductive Official
  | conservador | registryOfficial | other
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 71 n.º 5 (vigor 1900-01-01). The annotation of publications on the ficha is signed by the conservador or any registry official. -/
def mayAnnotatePublication : Official → Bool
  | .conservador | .registryOfficial => true
  | .other => false

/-! ### Art. 75: proof -/

/-- Source: DL 403/1986 [anexo] art. 75 n.os 1 and 2 (vigor 2012-10-01). Registration is proved by
certificate, valid for six months from issue. -/
def certificateValid (issued today : Date) : Bool :=
  decide (issued ≤ today) && decide (today ≤ addMonths issued 6)

/-- Source: DL 403/1986 [anexo] art. 75 n.º 6 (vigor 2012-10-01). The free online service lasts
three months per registration process. -/
def freeOnlineServiceActive (processStart today : Date) : Bool :=
  decide (processStart ≤ today) && decide (today ≤ addMonths processStart 3)

/-- Neither exists on the day before it starts. -/
example : certificateValid ⟨2026, 3, 4⟩ ⟨2026, 3, 3⟩ = false ∧
    freeOnlineServiceActive ⟨2026, 3, 4⟩ ⟨2026, 3, 3⟩ = false := by decide

/-! ### Art. 80: supply in case of seizure of shares registered to a third party -/

/-- What the cited holder does. -/
inductive HolderDeclaration
  | notTheirs | theirs | pending | silent
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The judge must order citation of the registered holder when a provisional registration of arrest, seizure or insolvency apprehension of shares concerns shares registered to someone other than the debtor. -/
def citationRequired (provisionalSeizureRegistration holderIsDebtor : Bool) : Bool :=
  provisionalSeizureRegistration && !holderIsDebtor

/-- The provisional registrations of art. 80 n.º 1: arresto, penhora, or seizure in insolvency. -/
inductive Apreensao
  | arresto | penhora | insolvencia
  deriving DecidableEq, Repr

/-- Whether the seizure belongs to a process that the law makes urgent. -/
def Apreensao.urgente (a : Apreensao) : Bool := a != .penhora

/-- Source: DL 403/1986 [anexo] art. 80 n.os 1, 3 and 4 (vigor 1900-01-01). The holder declares
within 10 days whether the shares are theirs; after them a late or absent declaration counts as
silence. -/
def effectiveDeclaration (a : Apreensao) (cited today : Date) (declared : Option (Bool × Date)) :
    HolderDeclaration :=
  let fim := fimProcessual a.urgente cited 10
  match declared.filter fun x => decide (x.2 ≤ fim) && decide (x.2 ≤ today) with
  | some (owns, _) => if owns then .theirs else .notTheirs
  | none => if today ≤ fim then .pending else .silent

/-- Cited on 4 March 2026, the holder may still declare on Monday the 16th. -/
example : let declaration := effectiveDeclaration .penhora ⟨2026, 3, 4⟩
    declaration ⟨2026, 3, 16⟩ (some (true, ⟨2026, 3, 16⟩)) = .theirs ∧
    declaration ⟨2026, 3, 16⟩ none = .pending ∧
    declaration ⟨2026, 3, 17⟩ none = .silent := by decide +kernel

/-- Cited on 10 July 2026: in an arresto or an insolvency the 10 days end on 20 July; in a penhora
they stop in the judicial holidays, and a declaration of 1 September still counts. -/
example : [Apreensao.arresto, .insolvencia, .penhora].map (fun a =>
      (effectiveDeclaration a ⟨2026, 7, 10⟩ ⟨2026, 7, 20⟩ none,
        effectiveDeclaration a ⟨2026, 7, 10⟩ ⟨2026, 7, 21⟩ none,
        effectiveDeclaration a ⟨2026, 7, 10⟩ ⟨2026, 9, 1⟩ (some (true, ⟨2026, 9, 1⟩)))) =
    [(.pending, .silent, .silent), (.pending, .silent, .silent),
      (.pending, .pending, .theirs)] := by
  decide +kernel

/-- Judge's consequence. -/
inductive JudgeAction
  | certificateForOfficiousConversion | referToOrdinaryMeansAndAnnotate | awaitDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 80 n.os 3 and 4 (vigor 1900-01-01). Denial or silence leads to a certificate for officious conversion; a claim of ownership sends the parties to ordinary means, with annotation. -/
def judgeAction : HolderDeclaration → JudgeAction
  | .notTheirs | .silent => .certificateForOfficiousConversion
  | .theirs => .referToOrdinaryMeansAndAnnotate
  | .pending => .awaitDeclaration

/-- Source: DL 403/1986 [anexo] art. 80 n.º 5 (vigor 1900-01-01). The provisional registration's term is extended until the registration of the declaratory action lapses or is cancelled (`none` = still running); never shortened below the original end. -/
def provisionalEnd (original : Date) (actionRegistered : Bool) (actionRegistrationEnd : Option Date) : Option Date :=
  if actionRegistered then (match actionRegistrationEnd with | some e => some (Date.maxDate original e) | none => none)
  else some original

/-- Source: DL 403/1986 [anexo] art. 80 n.º 6 (vigor 1900-01-01). If the action succeeds, conversion may be requested within eight days of res judicata. -/
def conversionRequestOnTime (resJudicata requested : Date) : Bool := onTime resJudicata requested 8

/-- Res judicata on 6 March 2026: the eighth day is a Saturday. -/
example : conversionRequestOnTime ⟨2026, 3, 6⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-- The extension of n.º 5 never ends the registration earlier than its original term. -/
theorem extension_never_shortens (o : Date) (e : Option Date) (r : Bool) :
    ∀ x, provisionalEnd o r e = some x → o ≤ x := by
  intro x h
  unfold provisionalEnd at h
  have hrefl : o ≤ o := Nat.le_refl _
  cases r
  · simp at h; subst h; exact hrefl
  · cases e with
    | none => simp at h
    | some e' =>
      simp at h
      subst h
      unfold Date.maxDate
      by_cases hc : o ≤ e'
      · rw [if_pos hc]; exact hc
      · rw [if_neg hc]; exact hrefl

/-! ### Art. 88: summary rejection -/

/-- Stage reached by a request in art. 88. -/
inductive LiminarStage
  | proceeds | rejected | impugned | repairedAndProceeds | forwardedAfterNotice
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 88 n.os 1, 3 and 4 (vigor 2008-07-21). A manifestly unfounded request is rejected by reasoned order; if challenged the conservador may repair it, otherwise the interested parties are notified for 10 days and the file is forwarded. -/
def liminarStage (manifestlyUnfounded challenged repaired : Bool) (noticeGiven : Date) (today : Date) : LiminarStage :=
  if !manifestlyUnfounded then .proceeds
  else if !challenged then .rejected
  else if repaired then .repairedAndProceeds
  else if onTime noticeGiven today 10 then .impugned
  else .forwardedAfterNotice

/-- Notice of 4 March 2026: on the 15th the 10 days, which end on Monday the 16th, still run. -/
example : liminarStage true true false ⟨2026, 3, 4⟩ ⟨2026, 3, 15⟩ = .impugned := by
  decide +kernel

/-! ### Art. 90: notification of interested parties -/

/-- Who is notified. -/
inductive Notifiee
  | interested | publicProsecutor
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 90 n.os 1 and 2 (vigor 2008-07-21). Non-applicant interested parties are notified, or the Ministério Público if they are unknown. -/
def notifiee (interestedKnown : Bool) : Notifiee := if interestedKnown then .interested else .publicProsecutor

/-- Source: DL 403/1986 [anexo] art. 90 n.º 1 (vigor 2008-07-21). The opposition must be lodged within 10 days with evidence and payment of the fees due. -/
def oppositionValid (notified lodged : Date) (evidenceAttached feesPaid : Bool) : Bool :=
  onTime notified lodged 10 && evidenceAttached && feesPaid

example : oppositionValid ⟨2026, 3, 4⟩ ⟨2026, 3, 16⟩ true true = true := by decide +kernel

/-- Means of notification. -/
inductive NotificationMeans
  | electronic | registeredLetter | publishedNotice
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 90 n.os 3 and 4 (vigor 2008-07-21). Electronic notification; otherwise registered letter with return receipt; if the letter comes back or the receipt is unsigned because of refusal, a notice is published (art. 167 n.º 1 CSC). -/
def notificationMeans (electronicPossible letterReturnedOrRefused : Bool) : NotificationMeans :=
  if electronicPossible then .electronic
  else if letterReturnedOrRefused then .publishedNotice
  else .registeredLetter

/-- Source: DL 403/1986 [anexo] art. 90 n.º 5 (vigor 2008-07-21). No fee is due for the notice publication. -/
def noticePublicationFee : Cents := 0

/-! ### Art. 91: evidence and decision -/

/-- Source: DL 403/1986 [anexo] art. 91 n.º 2 (vigor 2008-07-21). A party may present at most three witnesses (read per party). -/
def witnessesAllowed (n : Nat) : Bool := decide (n ≤ 3)

/-- Source: DL 403/1986 [anexo] art. 91 n.º 6 (vigor 2008-07-21). The decision on rectification is due within 10 days (here from the close of the evidence). -/
def rectificationDecisionOnTime (evidenceClosed decided : Date) : Bool := onTime evidenceClosed decided 10

/-- Source: DL 403/1986 [anexo] art. 91 n.º 1 (vigor 2008-07-21). Evidence starts once the opposition is received or its period elapsed. -/
def evidencePhaseMayStart (oppositionReceived : Bool) (notified today : Date) : Bool :=
  oppositionReceived || !onTime notified today 10

/-- Notified on 4 March 2026: the 10 days end on Monday the 16th, for the opposition and for the
decision counted from that day. -/
example : evidencePhaseMayStart false ⟨2026, 3, 4⟩ ⟨2026, 3, 15⟩ = false ∧
    rectificationDecisionOnTime ⟨2026, 3, 4⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-! ### Art. 93: judicial challenge -/

/-- Next step of the judicial challenge. -/
inductive ChallengeStep
  | waitingForReplies | toPublicProsecutor
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 93 n.os 1 and 2 (vigor 2007-01-01). Interested parties are notified for 10 days; with none to notify or once the 10 days have run, the file goes to the Ministério Público. -/
def challengeStep (anyoneToNotify : Bool) (notified today : Date) : ChallengeStep :=
  if !anyoneToNotify || decide (fimProcessual false notified 10 < today) then .toPublicProsecutor
  else .waitingForReplies

/-- Notified on 4 March 2026, the replies may come until the 16th. Notified on the 24th, the Easter
judicial holidays take the end to 13 April. -/
example : challengeStep true ⟨2026, 3, 4⟩ ⟨2026, 3, 15⟩ = .waitingForReplies ∧
    challengeStep true ⟨2026, 3, 24⟩ ⟨2026, 4, 13⟩ = .waitingForReplies ∧
    challengeStep true ⟨2026, 3, 24⟩ ⟨2026, 4, 14⟩ = .toPublicProsecutor := by decide +kernel

/-! ### Arts. 95 and 96: reconstitution (reforma) -/

/-- Source: DL 403/1986 [anexo] art. 95 n.º 1 (vigor 1900-01-01). The auto starting the process must state the circumstances, the documents affected and the period of the registrations. -/
def reformaAutoComplete (circumstances documentsSpecified periodStated : Bool) : Bool :=
  circumstances && documentsSpecified && periodStated

/-- Source: DL 403/1986 [anexo] art. 95 n.os 2 and 3 (vigor 1900-01-01). Interested parties have two months from the edital citation to bring their documents; after the period, with the citation held valid by final order, the Ministério Público communicates to the conservador. -/
def reformaCommunicationMayBePromoted (citation today : Date) (citationValidByFinalOrder : Bool) : Bool :=
  decide (fimNoRegisto citation 2 < today) && citationValidByFinalOrder

/-- Citation of 14 January 2026: the two months end on Monday, 16 March. -/
example : [15, 16, 17].map (fun d =>
    reformaCommunicationMayBePromoted ⟨2026, 1, 14⟩ ⟨2026, 3, d⟩ true) = [false, false, true] := by
  decide +kernel

/-- Kind of claim in art. 96. -/
inductive ClaimKind
  | omittedInscription | againstReformedRegistration
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 96 n.º 1 (vigor 1900-01-01). Claims against the reconstituted records may be made within 30 days of the second edital citation. -/
def claimOnTime (citation lodged : Date) : Bool := onTime citation lodged 30

/-- Citation of 12 February 2026: the thirtieth day is a Saturday. -/
example : claimOnTime ⟨2026, 2, 12⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-- Treatment of a claim. -/
inductive ClaimTreatment
  | inscribedProvisionalByNature | copiesAttachedAndPendencyAnnotated
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 96 n.os 2 and 3 (vigor 1900-01-01). A claim of omission is inscribed provisionally by nature; a challenge to the reformed record has copies attached and its pendency annotated. -/
def claimTreatment : ClaimKind → ClaimTreatment
  | .omittedInscription => .inscribedProvisionalByNature
  | .againstReformedRegistration => .copiesAttachedAndPendencyAnnotated

/-! ### Arts. 99, 100: claim (reclamação) -/

/-- Source: DL 403/1986 [anexo] art. 99 n.os 1 and 2 (vigor 1900-01-01). A claim is due 30 days from the end of the registration period; if the request was by post or the dispatch was issued outside the legal period, 30 days from notification of the dispatch. -/
def claimDeadlineDay (registrationPeriodEnd notified : Date) (byPost dispatchLate : Bool) : Nat :=
  roll calendario.opn
    ((if byPost || dispatchLate then notified.toDays else registrationPeriodEnd.toDays) + 30)

/-- Source: DL 403/1986 [anexo] art. 99 n.º 3 (vigor 1900-01-01). The claim must be written and reasoned, and filed in time. -/
def reclamationValid (registrationPeriodEnd notified lodged : Date) (byPost dispatchLate written reasoned : Bool) : Bool :=
  decide (lodged.toDays ≤ claimDeadlineDay registrationPeriodEnd notified byPost dispatchLate) && written && reasoned

/-- Registration period ended on 12 February 2026: the thirtieth day is a Saturday. -/
example : reclamationValid ⟨2026, 2, 12⟩ ⟨2026, 2, 12⟩ ⟨2026, 3, 16⟩ false false true true =
    true := by decide +kernel

/-- A late dispatch is notified after the registration period ended, so the n.º 2 deadline is never earlier than the n.º 1 deadline. -/
theorem late_dispatch_not_earlier (e n : Date) (b : Bool) (h : e.toDays ≤ n.toDays) :
    claimDeadlineDay e n b true ≥ claimDeadlineDay e n b false := by
  unfold claimDeadlineDay
  apply roll_mono
  cases b <;> simp
  all_goals omega

/-- A postal applicant who is notified early gets an earlier deadline than the general rule would
give: registration period ends on day 10 after presentation, notification on day 3, so the n.º 2
deadline is day 35 and n.º 1 would give day 42 (days 33 and 40 are Saturdays). -/
theorem postal_early_notification_shorter :
    ∃ e n : Date, claimDeadlineDay e n true false < claimDeadlineDay e n false false := by
  refine ⟨⟨2024, 1, 11⟩, ⟨2024, 1, 4⟩, ?_⟩
  decide +kernel

/-- Source: DL 403/1986 [anexo] art. 100 n.os 1 and 2 (vigor 1900-01-01). The conservador rules on
the claim within five days, repairing or maintaining the decision; the claimant is notified of the
ruling within 48 hours, which are two days. -/
def claimRulingOnTime (received ruled notified : Date) : Bool :=
  onTime received ruled 5 && onTime ruled notified 2

/-- Ruling of Thursday, 5 March 2026, notified on Monday the 9th; and a claim received on the 10th,
whose fifth day is a Sunday. -/
example : claimRulingOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, 5⟩ ⟨2026, 3, 9⟩ = true ∧
    claimRulingOnTime ⟨2026, 3, 10⟩ ⟨2026, 3, 16⟩ ⟨2026, 3, 16⟩ = true := by decide +kernel

/-! ### Arts. 101, 101-B: challenge of refusal -/

/-- Source: DL 403/1986 [anexo] art. 101 n.º 1 (vigor 2007-01-01). A refusal may be challenged by hierarchical appeal to the director-geral or judicially in the court of the conservatória's area. -/
def refusalChallengeRoutes : List String := ["recurso hierárquico", "impugnação judicial"]

/-- Source: DL 403/1986 [anexo] art. 101 n.º 2 (vigor 2007-01-01). Judicial impugnation within 30 days of the art. 50 notification. -/
def judicialImpugnationOnTime (notified lodged : Date) : Bool :=
  decide (lodged.toDays ≤ roll calendario.opn (notified.toDays + 30))

/-- The 30 days end on Saturday, 5 July 2025: the last day is Monday the 7th. -/
example : [⟨2025, 7, 7⟩, ⟨2025, 7, 8⟩].map (judicialImpugnationOnTime ⟨2025, 6, 5⟩) =
    [true, false] := by decide +kernel

/-- If the art. 50 notification is made on time, the judicial impugnation window closes, at the
latest, on the day to which the end of 30 days after the last day for that notification passes. -/
theorem impugnation_window_le_passed_end (dispatch notified lodged : Date)
    (h1 : dispatchNotificationTimely dispatch notified = true)
    (h2 : judicialImpugnationOnTime notified lodged = true) :
    lodged.toDays ≤ roll calendario.opn ((fimDiasNoRegisto dispatch 2).toDays + 30) := by
  unfold dispatchNotificationTimely onTime at h1
  unfold judicialImpugnationOnTime at h2
  simp only [decide_eq_true_eq] at h1 h2
  exact Nat.le_trans h2 (roll_mono _ (by omega))

/-- Source: DL 403/1986 [anexo] art. 101-B n.os 1 and 2 (vigor 2008-07-21). After a challenge the conservador sustains or repairs within 10 days and notifies, enclosing photocopies of the file's documents. -/
def sustainOrRepairOnTime (challenged ruled : Date) (copiesEnclosed : Bool) : Bool :=
  onTime challenged ruled 10 && copiesEnclosed

/-- Source: DL 403/1986 [anexo] art. 101-B n.º 3 (vigor 2008-07-21). If the decision is sustained, the file goes to the competent body within five days with certified copy of the qualification dispatch and the necessary documents. -/
def forwardingOnTime (sustained forwarded : Date) (certifiedDispatchCopy documentsIncluded : Bool) : Bool :=
  onTime sustained forwarded 5 && certifiedDispatchCopy && documentsIncluded

/-- Challenge of 4 March 2026 (ten days, a Saturday) and decision sustained on the 10th (five days,
a Sunday). -/
example : sustainOrRepairOnTime ⟨2026, 3, 4⟩ ⟨2026, 3, 16⟩ true = true ∧
    forwardingOnTime ⟨2026, 3, 10⟩ ⟨2026, 3, 16⟩ true true = true := by decide +kernel

end Law.Acts.DL_403_1986.P001
