import Law.Common
import Law.Prazos.Counting

/-!
# Lei 125/2015 (Estatuto da Ordem dos Engenheiros Técnicos, anexo II), batch 014 — application of disciplinary
sanctions, disciplinary process, revision, rehabilitation, fees and annual report

## Articles formalized
* [anexo2] 81 (graduation: attenuating a)–d), aggravating a)–f), five-year recidivism, accumulation, damage above
  half the alçada of the Relação), 82 (accessory sanctions a)–e), inelegibility ≤ 10 years, cumulation, destination
  of c) and d)), 84 (suspension of sanctions below expulsion for one to five years; cessation on a new final
  condemnation), 85 (suspension > two years or expulsion: public hearing and two thirds of the members of the
  conselho profissional e deontológico), 88 (fine paid within 30 days of the start of its effects; non-payment
  suspends the inscription until payment), 90 (prescription of sanctions: 2 / 4 / 5 years from the day after the
  decision becomes definitive; accessory sanctions and effects follow), 91 (cadastro: b)–e) and accessories; b) and
  c) erased five years after being served), 93 (inquiry vs disciplinary process, conversion, liminar archiving,
  provisional suspension of the process, payment of 1–5 IAS / 5–50 IAS within 10 working days, outcome),
  95 (preventive suspension: hearing, two thirds of the members in office, only on indications of d)/e), ≤ three
  months save art. 30 n.º 2, discounted in full), 100 (defence in 20 days, ≤ 5 witnesses per fact and ≤ 20 in total),
  101 (written pleadings in 20 days), 102 (d) and e) need two thirds of the votes of the members in office),
  106 (who may ask for revision), 107 (answer within one month), 108 (25-day visto per member; absolute majority of
  the members), 109 (rehabilitation after expulsion: more than five years after the decision became final and good
  conduct), 113 (annual fee: set by the general assembly by absolute majority, paid within 30 days of notice),
  119 (annual report by 31 March).
* Read from the DB for context and encoded locally: art. 80 n.º 1 (the five sanctions, fine of 1–10 IAS or 10–100
  IAS for legal persons, suspension of three months to 10 years) and art. 30 n.º 2 (organ holders under preventive
  suspension or appealing are suspended from office until a final decision).

## Modelling choices and readings
* Durations are whole months, except the practice of art. 81 n.º 2 a) (below); dates use `Law.Date`.
  "cinco anos" after a date is the same calendar day five years
  later (`plusYears`); "um mês" is `Prazos.addMonths 1`; "N dias" is `Date.addDays N` (the statute does not say how
  to count; art. 79 sends procedure to the LTFP, not read here, so a working-day count may apply instead);
  "10 dias úteis" is `Prazos.addC` over a working-day predicate (a parameter) on `Date.toDays` numbers. The IAS and
  the alçada of the Relação are parameters.
* Every judgment fact (grau de culpa, boa conduta, "interesse legítimo", "manifestamente inviável", ...) is a
  `Bool` input.
* Majorities: "dois terços dos membros" counts against the full membership (`members`); "dois terços dos votos dos
  membros em efetividade de funções" against the members in office (`inOffice`); "maioria absoluta dos membros" is
  more than half of the membership.
* art. 81 n.º 2 a) «por um período superior a cinco anos, seguidos ou interpolados» is five years
  and one day: the input has the whole months of practice without sanction and the days beyond
  them, and the caller adds up the periods.
* art. 81 n.º 3 d) "antes de ter sido punida a anterior" is read as before the earlier decision
  became definitive, under which recidivism and accumulation are disjoint
  (`recidivism_accumulation_disjoint`).
* art. 93 n.º 7: the measures a)–c) are read as a menu from which the organ picks (at least one).
* art. 95 n.º 4 "descontada por inteiro": served suspension = imposed months minus preventive months, floored at 0.
* art. 119 n.º 1: the report of each year is due by 31 March of the year it is presented (`year` an input).

## Findings
None.

## Notes (not findings)
* `art85_implies_art102`: for suspensions > 24 months and expulsion both art. 85 n.º 2 (2/3 of the members) and
  art. 102 n.º 2 (2/3 of the votes of the members in office) apply; the first is never weaker, so they combine
  without conflict. Suspensions of 3–24 months need only art. 102 (`short_suspension_only_art102`).
* `organ_holder_preventive_uncapped`: art. 95 n.º 3 caps preventive suspension at three months "salvo no caso
  previsto no n.º 2 do artigo 30.º"; read literally, for a holder of an organ of the Order no cap remains.
  Art. 30 n.º 2 itself speaks of suspension from office until a final decision, so this is plausibly intended.
* `preventive_can_absorb_minimum_suspension`: a three-month preventive suspension, discounted in full, leaves
  nothing to serve of a minimum three-month suspension.
* `sanction_suspension_outlasts_prescription`: a suspended sanction (art. 84, up to 5 years) may be revoked after
  its prescription term (art. 90, 2 years for a)/b), 4 for c)) has run; whether art. 90 runs during the suspension is
  not said (art. 79 refers subsidiarily to the LTFP, not read), so not a finding.
* `payment_within_fine_frame`: the provisional-suspension payment of art. 93 n.º 7 a) never exceeds the maximum fine
  of art. 80 n.º 1 c); for legal persons its floor (5 IAS) is below the fine floor (10 IAS). It is refunded on
  compliance (n.º 9).
* art. 93 n.º 8 speaks of "continuação do processo disciplinar suspenso" although the provisional suspension arises
  in the inquiry (n.º 6): read as the continuation of the suspended proceedings. art. 82 n.º 4 attaches the
  third-party exception ("quantias, documentos ou objetos pertencentes a terceiro") to c)/d), whose wording fits
  b): encoded as written.
* art. 91: advertência never enters the cadastro; suspension and expulsion are never erased (`cadastro_erasure`).

## Left out
art. 81 n.º 1 and art. 82 n.º 3 (criteria to weigh, open-textured); art. 91 n.ºs 2–3 (management and communication
of the cadastro); art. 100 n.ºs 2–4 (content of the defence), art. 102 n.º 1 and art. 108 n.º 2 (procedure);
art. 109 n.º 2–3 (application of the revision regime, publicity); art. 119 n.ºs 2–3 (duties to inform on request);
art. 113 n.º 1 (duty to pay, encoded only through n.ºs 2–3).
-/

namespace Law.Acts.Lei_125_2015.P014

open Law

/-! ## Art. 80 (context) — the sanctions -/

/-- Source: Lei 125/2015 [anexo2] art. 80 n.º 1 (vigor 1900-01-01). The five disciplinary sanctions a)–e); the fine
carries its amount (cents), the suspension its duration (months). -/
inductive Sanction
  | advertencia | repreensao | multa (amount : Cents) | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

namespace Sanction

def rank : Sanction → Nat
  | advertencia => 0 | repreensao => 1 | multa _ => 2 | suspensao _ => 3 | expulsao => 4

/-- Source: Lei 125/2015 [anexo2] art. 80 n.º 1 c)–d) (vigor 1900-01-01). Fine between 1 and 10 IAS (10 and 100 IAS
for legal persons); suspension between three months and 10 years. -/
def valid (ias : Cents) (coletiva : Bool) : Sanction → Bool
  | multa c => if coletiva then decide (10 * ias ≤ c) && decide (c ≤ 100 * ias)
               else decide (ias ≤ c) && decide (c ≤ 10 * ias)
  | suspensao m => decide (3 ≤ m) && decide (m ≤ 120)
  | _ => true

end Sanction

open Sanction

/-! ## Art. 81 — graduation -/

/-- Same calendar day `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: Lei 125/2015 [anexo2] art. 81 n.º 2 (vigor 1900-01-01). Attenuating circumstances: more than five years
of effective practice, consecutive or not, without any sanction; confession; cooperation in finding
the truth; reparation of the damage. Returns how many apply.

`daysPracticeNoSanction`: days beyond the whole months. -/
def attenuating (monthsPracticeNoSanction daysPracticeNoSanction : Nat)
    (confession cooperation reparation : Bool) : Nat :=
  [decide (60 < monthsPracticeNoSanction) ||
     (monthsPracticeNoSanction == 60 && decide (0 < daysPracticeNoSanction)),
   confession, cooperation, reparation].countP id

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuating 60 20 false false false = 1 ∧ attenuating 60 0 false false false = 0 := by
  decide

/-- Source: Lei 125/2015 [anexo2] art. 81 n.º 3 c) (vigor 1900-01-01). Recidivism: an infraction committed before
five years have passed after the day the condemnation for an earlier infraction became definitive. -/
def recidivism (priorDefinitive : Option Date) (newInfraction : Date) : Bool :=
  match priorDefinitive with
  | some d => decide (d < newInfraction) && decide (newInfraction < plusYears d 5)
  | none => false

/-- Source: Lei 125/2015 [anexo2] art. 81 n.º 3 d) (vigor 1900-01-01). Accumulation: two or more infractions at the
same moment, or another committed before the earlier one was punished (`earlierPunished` = date the earlier decision
became definitive, if any). -/
def accumulation (sameMoment : Bool) (earlierInfraction : Option Date) (earlierPunished : Option Date)
    (newInfraction : Date) : Bool :=
  sameMoment ||
  (match earlierInfraction with
   | some e => decide (e < newInfraction) &&
       (match earlierPunished with | some p => decide (newInfraction < p) | none => true)
   | none => false)

/-- Source: Lei 125/2015 [anexo2] art. 81 n.º 3 f) (vigor 1900-01-01). Damage of considerable value: exceeding half
the alçada of the courts of appeal (a parameter). -/
def considerableDamage (alcadaRelacao damage : Cents) : Bool := decide (alcadaRelacao < 2 * damage)

/-- Source: Lei 125/2015 [anexo2] art. 81 n.º 3 (vigor 1900-01-01). Aggravating circumstances a)–f): premeditation,
collusion, recidivism, accumulation, infraction while serving a sanction or during its suspension, considerable
damage. Returns how many apply. -/
def aggravating (premeditation collusion : Bool) (priorDefinitive : Option Date) (sameMoment : Bool)
    (earlierInfraction earlierPunished : Option Date) (newInfraction : Date) (duringSanction : Bool)
    (alcadaRelacao damage : Cents) : Nat :=
  [premeditation, collusion, recidivism priorDefinitive newInfraction,
   accumulation sameMoment earlierInfraction earlierPunished newInfraction, duringSanction,
   considerableDamage alcadaRelacao damage].countP id

/-- Under the reading "punida" = decision definitive, a later infraction is never both a recidivism and (by the
second branch) an accumulation with respect to the same earlier condemnation. -/
theorem recidivism_accumulation_disjoint (e d t : Date) :
    !(recidivism (some d) t && accumulation false (some e) (some d) t) = true := by
  show !(decide (d.key < t.key) && decide (t.key < (plusYears d 5).key) &&
      (false || (decide (e.key < t.key) && decide (t.key < d.key)))) = true
  by_cases h1 : d.key < t.key
  · have h2 : ¬ t.key < d.key := by omega
    simp [h2]
  · simp [h1]

/-- Attenuating a) and aggravating c) can hold together: the clean practice is counted "seguidos ou interpolados". -/
theorem clean_practice_and_recidivism_coexist :
    attenuating 61 0 false false false = 1 ∧
    recidivism (some ⟨2020, 1, 1⟩) ⟨2022, 1, 1⟩ = true := by decide

/-! ## Art. 82 — accessory sanctions -/

/-- Source: Lei 125/2015 [anexo2] art. 82 n.º 1 (vigor 1900-01-01). Accessory sanctions a)–e). -/
inductive Accessory
  | formacao | restituicao | perdaHonorarios | perdaBeneficio | inelegibilidade (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 82 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions are applied cumulatively
with a main sanction of art. 80, may be cumulated among themselves, and inelegibility lasts at most 10 years
(120 months). -/
def accessoriesOk (main : Option Sanction) (acc : List Accessory) : Bool :=
  (acc.isEmpty || main.isSome) &&
  acc.all (fun a => match a with | .inelegibilidade m => decide (m ≤ 120) | _ => true)

inductive Destination | ordem | codigoPenal110
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 82 n.º 4 (vigor 1900-01-01). The losses c) and d) go to the Order, save for
sums, documents or objects of a third party, to which art. 110 of the Código Penal applies with adaptations. -/
def accessoryDestination (thirdPartyProperty : Bool) : Accessory → Option Destination
  | .perdaHonorarios | .perdaBeneficio => some (if thirdPartyProperty then .codigoPenal110 else .ordem)
  | _ => none

/-! ## Art. 84 — suspension of sanctions -/

/-- Source: Lei 125/2015 [anexo2] art. 84 n.º 1 (vigor 1900-01-01). Sanctions lower than expulsion may be suspended
for one to five years (12–60 months), on the organ's assessment of culpa, conduct and circumstances. -/
def sanctionSuspensionOk (warranted : Bool) (s : Sanction) (months : Nat) : Bool :=
  warranted && decide (s.rank < expulsao.rank) && decide (12 ≤ months) && decide (months ≤ 60)

/-- Source: Lei 125/2015 [anexo2] art. 84 n.º 2 (vigor 1900-01-01). The suspension ends when a final condemnation
is given against the member in a new disciplinary process (months on one timeline). -/
def sanctionSuspended (start months now : Nat) (newCondemnation : Option Nat) : Bool :=
  decide (start ≤ now) && decide (now < start + months) &&
  (match newCondemnation with | some c => decide (now < c) | none => true)

/-! ## Art. 85 and art. 102 — public hearing and qualified majorities -/

/-- Source: Lei 125/2015 [anexo2] art. 85 n.ºs 1–2 (vigor 1900-01-01). A suspension of more than two years or
expulsion requires a public hearing and two thirds of the members of the conselho profissional e deontológico. -/
def art85Applies : Sanction → Bool
  | .suspensao m => decide (24 < m)
  | .expulsao => true
  | _ => false

def art85Ok (s : Sanction) (publicHearing : Bool) (members yes : Nat) : Bool :=
  !art85Applies s || (publicHearing && decide (2 * members ≤ 3 * yes))

/-- Source: Lei 125/2015 [anexo2] art. 102 n.º 2 (vigor 1900-01-01). Suspension and expulsion (art. 80 n.º 1 d)–e))
require two thirds of the votes of the members in office of the conselho profissional e deontológico. -/
def art102Ok (s : Sanction) (inOffice yes : Nat) : Bool :=
  decide (s.rank < 3) || decide (2 * inOffice ≤ 3 * yes)

/-- Both majority rules together. -/
def decisionOk (s : Sanction) (publicHearing : Bool) (members inOffice yes : Nat) : Bool :=
  art85Ok s publicHearing members yes && art102Ok s inOffice yes

/-- Where art. 85 applies it is never weaker than art. 102 (members in office ≤ members). -/
theorem art85_implies_art102 (s : Sanction) (ph : Bool) (members inOffice yes : Nat) (hm : inOffice ≤ members)
    (ha : art85Applies s = true) (h : art85Ok s ph members yes = true) : art102Ok s inOffice yes = true := by
  simp [art85Ok, ha] at h
  simp [art102Ok]; right; omega

/-- Suspensions of 3–24 months need only art. 102 (no public hearing). -/
theorem short_suspension_only_art102 (m members inOffice yes : Nat) (hm : m ≤ 24) :
    decisionOk (.suspensao m) false members inOffice yes = art102Ok (.suspensao m) inOffice yes := by
  have : decide (24 < m) = false := by simp; omega
  simp [decisionOk, art85Ok, art85Applies, this]

/-! ## Art. 88 — payment of the fine -/

/-- Source: Lei 125/2015 [anexo2] art. 88 n.º 1 (vigor 1900-01-01). The fine is paid within 30 days from the start
of the effects of the sanction. -/
def finePaidInTime (effectsStart paid : Date) : Bool := decide (paid ≤ effectsStart.addDays 30)

/-- Source: Lei 125/2015 [anexo2] art. 88 n.ºs 2–3 (vigor 1900-01-01). A member who has not paid within the term has
the inscription suspended by decision of the competent disciplinary organ (communicated to him); it is lifted only
after the debt is paid. -/
def inscriptionSuspended (effectsStart : Date) (paid : Option Date) (suspensionDecided : Bool) (today : Date) :
    Bool :=
  let late := match paid with | some p => !finePaidInTime effectsStart p | none => true
  let stillUnpaid := match paid with | some p => decide (today < p) | none => true
  late && suspensionDecided && stillUnpaid

theorem suspension_needs_unpaid (e p t : Date) (dec : Bool) (h : p ≤ t) :
    inscriptionSuspended e (some p) dec t = false := by
  have h' : ¬ t.key < p.key := by have : p.key ≤ t.key := h; omega
  show (_ && _ && decide (t.key < p.key)) = false
  simp [h']

/-! ## Art. 90 — prescription of sanctions -/

/-- Source: Lei 125/2015 [anexo2] art. 90 n.º 1 (vigor 1900-01-01). Prescription terms in months: two years for
advertência and repreensão registada, four for the fine, five for suspension and expulsion. -/
def prescriptionMonths : Sanction → Nat
  | .advertencia | .repreensao => 24
  | .multa _ => 48
  | .suspensao _ | .expulsao => 60

/-- Source: Lei 125/2015 [anexo2] art. 90 n.ºs 2–3 (vigor 1900-01-01). The term runs from the day after the decision
becomes definitive (month numbers on one timeline); the prescription of the sanction carries the unexecuted
accessory sanctions and the effects not yet produced. -/
def sanctionPrescribed (s : Sanction) (definitive now : Nat) : Bool := decide (definitive + prescriptionMonths s < now)

def accessoryPrescribed (main : Sanction) (executed : Bool) (definitive now : Nat) : Bool :=
  !executed && sanctionPrescribed main definitive now

theorem prescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    prescriptionMonths s ≤ prescriptionMonths t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, prescriptionMonths]

/-- Note: a sanction may stay suspended (art. 84, up to 60 months) beyond its prescription term (24 months for a)/b),
48 for c)). -/
theorem sanction_suspension_outlasts_prescription :
    sanctionSuspensionOk true .repreensao 60 = true ∧ prescriptionMonths .repreensao < 60 ∧
    sanctionSuspensionOk true (.multa 1) 60 = true ∧ prescriptionMonths (.multa 1) < 60 := by decide

/-! ## Art. 91 — cadastro -/

/-- Source: Lei 125/2015 [anexo2] art. 91 n.ºs 1 and 4 (vigor 1900-01-01). Sanctions b)–e) and their accessory
sanctions are registered; b) and c) are erased five years after being served. -/
def inCadastro (s : Sanction) (served : Option Date) (today : Date) : Bool :=
  s != .advertencia &&
  !(match served with
    | some d => decide (s.rank ≤ 2) && decide (plusYears d 5 ≤ today)
    | none => false)

def accessoryInCadastro (main : Sanction) : Bool := main != .advertencia

theorem cadastro_erasure (s : Sanction) :
    inCadastro s (some ⟨2020, 1, 1⟩) ⟨2030, 1, 1⟩ = true ↔ 3 ≤ s.rank := by
  cases s <;> simp [inCadastro, Sanction.rank] <;> decide

/-! ## Art. 93 — forms of process and provisional suspension -/

inductive ProcForm | inquerito | disciplinar | arquivamentoLiminar
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 93 n.ºs 1–5 (vigor 1900-01-01). Manifestly unviable or unfounded
participations are archived (with the effects of art. 77 n.º 4); indications that an identified member committed
concrete facts give a disciplinary process; otherwise an inquiry, converted as soon as infractor and facts are
established. -/
def procForm (manifestlyUnfounded infractorIdentified factsConcrete : Bool) : ProcForm :=
  if manifestlyUnfounded then .arquivamentoLiminar
  else if infractorIdentified && factsConcrete then .disciplinar
  else .inquerito

/-- Source: Lei 125/2015 [anexo2] art. 93 n.º 6 (vigor 1900-01-01). Provisional suspension of the process: enough
proof (in the inquiry) of an infraction punishable with advertência or repreensão registada, no earlier provisional
suspension for the same type of infraction, and no high degree of culpa. -/
def provisionalSuspensionAllowed (punishableWith : Sanction) (inInquiry sufficientProof priorPSPSameType highCulpa :
    Bool) : Bool :=
  inInquiry && sufficientProof && decide (punishableWith.rank ≤ 1) && !priorPSPSameType && !highCulpa

/-- Source: Lei 125/2015 [anexo2] art. 93 n.º 7 a) (vigor 1900-01-01). Payment between 1 and 5 IAS (5 and 50 IAS for
legal persons) within 10 working days of the order (day numbers; `util` a parameter). -/
def paymentOk (coletiva : Bool) (ias amount : Cents) (util : Nat → Bool) (ordered paid : Nat) : Bool :=
  let (lo, hi) := if coletiva then ((5 : Int), (50 : Int)) else (1, 5)
  decide (lo * ias ≤ amount) && decide (amount ≤ hi * ias) && decide (paid ≤ Prazos.addC util ordered 10)

/-- Source: Lei 125/2015 [anexo2] art. 93 n.º 7 (vigor 1900-01-01). The measures a)–c): payment, restructuring plan,
supplementary training; the organ imposes at least one. -/
structure Measures where
  payment : Bool
  restructuring : Bool
  training : Bool

def measuresOk (m : Measures) : Bool := m.payment || m.restructuring || m.training

inductive PSPOutcome | archivedWithRefund | processContinues
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 93 n.ºs 8–9 (vigor 1900-01-01). Compliance archives the process and the sums
of n.º 7 a) are returned; non-compliance continues the suspended process. -/
def pspOutcome (complied : Bool) : PSPOutcome := if complied then .archivedWithRefund else .processContinues

/-- The payment never exceeds the maximum fine of art. 80 n.º 1 c), for natural and legal persons. -/
theorem payment_within_fine_frame (coletiva : Bool) (ias amount : Cents) (util : Nat → Bool) (o p : Nat)
    (h : paymentOk coletiva ias amount util o p = true) :
    amount ≤ (if coletiva then 100 * ias else 10 * ias) := by
  cases coletiva <;> simp [paymentOk] at h <;> simp <;> unfold Cents at * <;> omega

/-! ## Art. 95 — preventive suspension -/

/-- Source: Lei 125/2015 [anexo2] art. 95 n.ºs 1–3 (vigor 1900-01-01), with art. 30 n.º 2. After hearing the accused
(or his non-appearance when notified), by two thirds of the members in office of the conselho profissional e
deontológico, only on indications of an infraction punishable with suspension or expulsion, for at most three months
save for holders of an organ of the Order (art. 30 n.º 2: suspended until a final decision). -/
def preventiveSuspensionOk (heardOrAbsentAfterNotice : Bool) (inOffice yes : Nat) (indicated : Sanction)
    (organHolder : Bool) (months : Nat) : Bool :=
  heardOrAbsentAfterNotice && decide (2 * inOffice ≤ 3 * yes) && decide (3 ≤ indicated.rank) &&
  (organHolder || decide (months ≤ 3))

/-- Source: Lei 125/2015 [anexo2] art. 95 n.º 4 (vigor 1900-01-01). The preventive suspension is always discounted in
full from the suspension imposed. -/
def servedSuspension (imposedMonths preventiveMonths : Nat) : Nat := imposedMonths - preventiveMonths

/-- Note: for organ holders the three-month cap does not bind. -/
theorem organ_holder_preventive_uncapped (k : Nat) :
    preventiveSuspensionOk true 3 2 .expulsao true k = true := by
  simp [preventiveSuspensionOk, Sanction.rank]

/-- Note: a full three-month preventive suspension exhausts a minimum (three-month) suspension. -/
theorem preventive_can_absorb_minimum_suspension :
    preventiveSuspensionOk true 3 2 (.suspensao 3) false 3 = true ∧
    (Sanction.suspensao 3).valid 0 false = true ∧ servedSuspension 3 3 = 0 := by decide

/-! ## Arts. 100–101 — defence and pleadings -/

/-- Source: Lei 125/2015 [anexo2] art. 100 n.º 1 (vigor 1900-01-01). The defence is presented within 20 days. -/
def defenceInTime (notified filed : Date) : Bool := decide (filed ≤ notified.addDays 20)

/-- Source: Lei 125/2015 [anexo2] art. 100 n.º 5 (vigor 1900-01-01). At most five witnesses per fact and 20 in
total (`perFact` lists the witnesses offered for each fact). -/
def witnessesOk (perFact : List Nat) : Bool :=
  perFact.all (· ≤ 5) && decide (perFact.foldr (· + ·) 0 ≤ 20)

/-- Most witnesses that can be offered for `n` distinct facts (one witness per fact per slot). -/
def maxWitnesses (n : Nat) : Nat := min (5 * n) 20

theorem witnesses_total_cap_binds_from_four_facts (n : Nat) : maxWitnesses n = 20 ↔ 4 ≤ n := by
  unfold maxWitnesses; omega

/-- Source: Lei 125/2015 [anexo2] art. 101 (vigor 1900-01-01). After the diligences, the interested party and the
accused are notified to plead in writing within 20 days. -/
def pleadingInTime (notified filed : Date) : Bool := decide (filed ≤ notified.addDays 20)

/-! ## Arts. 106–108 — revision -/

inductive Applicant
  | interessado | condenado | conjuge | descendente | adotado | ascendente | adotante
  | colateral (degree : Nat) | afim (degree : Nat) | herdeiro | mandatarioExpresso
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 106 (vigor 1900-01-01). The interested party or the condemned; once these have
died, spouses, descendants, adoptees, ascendants, adopters, relatives or in-laws up to the 4th degree of the collateral
line, or heirs showing a legitimate interest; or whoever received express charge from the condemned. -/
def mayRequestRevision (principalsDeceased legitimateInterest : Bool) : Applicant → Bool
  | .interessado | .condenado | .mandatarioExpresso => true
  | .conjuge | .descendente | .adotado | .ascendente | .adotante => principalsDeceased
  | .colateral d | .afim d => principalsDeceased && decide (d ≤ 4)
  | .herdeiro => principalsDeceased && legitimateInterest

/-- Source: Lei 125/2015 [anexo2] art. 107 n.º 1 (vigor 1900-01-01). The condemned or the interested party answers the
revision request within one month of notification. -/
def revisionAnswerInTime (notified answered : Date) : Bool := decide (answered ≤ Prazos.addMonths notified 1)

/-- Source: Lei 125/2015 [anexo2] art. 108 n.ºs 1 and 3 (vigor 1900-01-01). Each member of the council has the file
for 25 days (visto); revision is granted by an absolute majority of the members of the council. -/
def vistoInTime (received returned : Date) : Bool := decide (returned ≤ received.addDays 25)

def revisionGranted (members yes : Nat) : Bool := decide (members < 2 * yes)

/-! ## Art. 109 — rehabilitation -/

/-- Source: Lei 125/2015 [anexo2] art. 109 n.º 1 (vigor 1900-01-01). After expulsion, rehabilitation on a reasoned
request if more than five years have passed since the decision became final and the applicant has shown good conduct
(both cumulative). -/
def rehabilitationAdmissible (expelled : Bool) (finalDecision request : Date) (goodConduct : Bool) : Bool :=
  expelled && decide (plusYears finalDecision 5 < request) && goodConduct

/-! ## Art. 113 — annual fee -/

/-- Source: Lei 125/2015 [anexo2] art. 113 n.ºs 2–3 (vigor 1900-01-01). The annual fee is fixed by the general
assembly by absolute majority on a proposal of the conselho diretivo backed by a supporting study; members pay within
30 days of notification. -/
def feeFixedValidly (proposalByConselhoDiretivo supportingStudy : Bool) (base yes : Nat) : Bool :=
  proposalByConselhoDiretivo && supportingStudy && decide (base < 2 * yes)

def feePaidInTime (notified paid : Date) : Bool := decide (paid ≤ notified.addDays 30)

/-! ## Art. 119 — annual report -/

/-- Source: Lei 125/2015 [anexo2] art. 119 n.º 1 (vigor 1900-01-01). The annual report on the performance of the
Order's attributions is presented to the Assembleia da República and to the Government by 31 March. -/
def reportInTime (year : Nat) (toParliament toGovernment : Date) : Bool :=
  decide (toParliament ≤ ⟨year, 3, 31⟩) && decide (toGovernment ≤ ⟨year, 3, 31⟩)

end Law.Acts.Lei_125_2015.P014
