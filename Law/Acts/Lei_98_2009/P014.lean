import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 98/2009 (acidentes de trabalho e doenças profissionais), batch 014

All text from `data/dre.sqlite3`, act `Lei 98/2009 [corpo]`, vigor 1900-01-01 (original wording).

## Articles formalized
* Art. 166 (procedure of the employment service's binding opinion on compatible occupation): content of the
  opinion (n.ºs 1–2, judgment taken as inputs), who may name which representative (n.º 3), binding effect and
  the 30-day communication period (n.º 4).
* Art. 169 (destination of fines): 60 % State / 40 % FAT for accident-at-work fines; other fines go to the
  rule of CT art. 566 (n.º 2), kept as an opaque destination (CT art. 566 was not read).
* Art. 179 (caducidade and prescrição): one-year right of action from the formally communicated clinical
  discharge or from death (n.º 1); five-year prescription of fixed benefits from maturity (n.º 2), not running
  before personal knowledge of the fixing (n.º 3).

## Modelling choices and readings
* Periods in days: «Os prazos fixados para as normas relativas aos acidentes de trabalho contam-se
  nos termos previstos no Código de Processo Civil e os previstos para as doenças profissionais são
  contados nos termos do Código do Procedimento Administrativo» (art. 180). For an accident the days
  are continuous and stop in the judicial holidays (CPC art. 138); for an occupational disease they
  are working days (CPA art. 87). In both an end on a closed day moves (`fimPrazo`).
* Doubt on art. 166 n.º 4: the opinion is an act of a public service, not of a court, and it can
  be argued that the suspension in the judicial holidays does not fit it. The letter of art. 180
  makes no exception, and it is what is followed here.
* The one-year period of art. 179 n.º 1 is continuous in both codes (CPC art. 138 n.º 1, CPA art.
  87 d)). It is a period to sue, so an end on a closed day passes to the next working day: art. 180
  sends to CPC art. 138 n.º 2 for accidents and to CPA art. 87 f) for occupational diseases. The
  action is brought in court, so the end also passes from the judicial holidays (CC arts. 279 e)
  and 296). The other reading: these actions are urgent (DL 480/1999 art. 26 n.º 1 e)) and in urgent
  processes periods are not suspended in the judicial holidays (CPC art. 138 n.º 1), so these do not
  move the end. The year of art. 17 n.º 4 (batch 013) moves from closed days, not from the judicial
  holidays. Other reading: a caducidade extinguishes
  the right and ends on the corresponding day (CC art. 279 c)), even if it is a Sunday or a holiday.
  This supposes that art. 279 e) does not apply to a caducidade, although CC art. 296 extends art.
  279 to the periods set by law: the reason would be CC art. 331 n.º 1, by which only the act done
  «dentro do prazo legal» prevents the caducidade. That article does not say how the period is
  counted, so by itself it does not set aside art. 279 e).
* The five years of art. 179 n.º 2 are a prescription: they run to the anniversary
  (`benefitNamedDay`; from a 29 February, to 28 February), and an end on a Sunday or holiday passes
  to the next working day (CC arts. 279 e) and 296): the beneficiary claims by an act. The other
  reading: a prescription is a duration, and its end does not pass.
* Art. 179 n.º 1: if the event caused death the period runs from death (death takes precedence over a prior
  discharge); otherwise only a *formally communicated* discharge starts it; with neither, it has not started.
  An action on the last day is in time: the anniversary, or the first working day after it that is
  outside the judicial holidays.
* Art. 179 n.ºs 2–3: the prescription runs from the later of maturity and personal knowledge; without knowledge
  it never runs. "Pelo serviço com competências …" and "por decisão judicial" are a `Bool` input: benefits fixed
  otherwise are outside n.º 2.
* Art. 169: shares are returned exactly in hundredths of a cent (fine × 60, fine × 40), so no rounding rule is
  invented.

## Findings
* Art. 166 n.º 4 anchors the 30-day period to «a declaração referida no artigo 147.º», which does
  not deal with the matter. Art. 147 (read from the DB: Capítulo III, Secção VIII, Subsecção II,
  "Instrução do requerimento de pensão bonificada") concerns the beneficiary's declaration of
  cessation of the activity, filed to obtain the bonus on an occupational-disease pension. The
  procedure of art. 166 follows the employer's declaration of impossibility of art. 161 n.º 1
  (Capítulo IV). The finding is the wrong reference. The theorems show only what the letter would
  give: no deadline when no art. 147 declaration exists, as in every accident-at-work case
  (`literal_no_deadline_without_art147`), and, when one exists, a deadline that may expire before
  the employer's declaration (`literal_can_expire_before_procedure`); counted from art. 161 the
  deadline can be another (`art166_readings_differ`).

## Left out
Art. 166 n.ºs 1–2 beyond their outputs (who is heard, entities to be indicated): procedure without a decidable
condition. Art. 169 n.º 2: the content of CT art. 566 (not part of this act).
-/

namespace Law.Acts.Lei_98_2009.P014

open Law
open Law.Prazos (addMonths calendario ccEnd cpaEnd cpcEnd pt roll roll_ge)

/-! ## Art. 180 -/

/-- The two situations art. 180 tells apart to count periods. -/
inductive Situacao
  | acidente
  | doencaProfissional
  deriving DecidableEq, Repr

/-- Last day of a period of `n` days that starts with an event on `inicio`: by the CPC for accidents
at work (suspended in the judicial holidays), by the CPA for occupational diseases (working days).

Source: Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01);
Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def fimPrazo (s : Situacao) (inicio n : Nat) : Nat :=
  match s with
  | .acidente => cpcEnd pt false inicio n
  | .doencaProfissional => cpaEnd pt false inicio n

/-! ## Art. 166 -/

/-- Output of the opinion: n.º 1 (compatible occupation possible) and n.º 2 (employer can secure the
reintegration process, e.g. training). Both are judgments of the service, taken as inputs. -/
structure Parecer166 where
  canOccupy : Bool
  canReintegrate : Bool
  deriving Repr, DecidableEq

/-- Parties of the procedure. -/
inductive Party | employer | worker
  deriving Repr, DecidableEq

/-- Kind of association a representative comes from. -/
inductive Assoc | patronal | sindical
  deriving Repr, DecidableEq

/-- Source: Lei 98/2009 [corpo] art. 166 n.º 3 (vigor 1900-01-01). Each party may name a representative of an
association of the sector, "consoante os casos": the employer a patronal one, the worker a union one. -/
def representativeAllowed (p : Party) (a : Assoc) (sameSector : Bool) : Bool :=
  sameSector && match p, a with
    | .employer, .patronal => true
    | .worker, .sindical => true
    | _, _ => false

/-- Source: Lei 98/2009 [corpo] art. 166 n.º 4 (vigor 1900-01-01). The opinion of n.º 1 is binding: the
employer's occupation duty follows the opinion, not the employer's own declaration (cf. art. 161 n.ºs 2–3). -/
def employerMustOccupy (p : Parecer166) : Bool := p.canOccupy

/-- Literal reading: the opinion must be communicated within 30 days after "a declaração referida
no artigo 147.º"; `art147Decl` is the day of that declaration (`none`: there is none). Returns
`none` when no deadline runs.

Source: Lei 98/2009 [corpo] art. 166 n.º 4 (vigor 1900-01-01);
Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01). -/
def deadlineLiteral (s : Situacao) (art147Decl : Option Nat) : Option Nat :=
  art147Decl.map (fimPrazo s · 30)

/-- Corrected reading: the 30 days run from the employer's declaration of impossibility (art. 161
n.º 1), which opens the procedure.

Source: Lei 98/2009 [corpo] art. 166 n.º 4 (vigor 1900-01-01);
Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01). -/
def deadlineCorrected (s : Situacao) (art161Decl : Nat) : Nat := fimPrazo s art161Decl 30

/-- Declaration on 6 July 2026: the opinion is due by 21 September for an accident (the days stop
from 16 July to 31 August) and by 17 August for an occupational disease. In continuous days
without suspension it would be 5 August. -/
theorem deadlineCorrected_example :
    deadlineCorrected .acidente (Date.toDays ⟨2026, 7, 6⟩) = Date.toDays ⟨2026, 9, 21⟩ ∧
      deadlineCorrected .doencaProfissional (Date.toDays ⟨2026, 7, 6⟩) =
        Date.toDays ⟨2026, 8, 17⟩ := by
  decide +kernel

/-- On time under a deadline (`none` = no deadline, never late). -/
def onTime (deadline : Option Nat) (communicated : Nat) : Bool :=
  match deadline with
  | none => true
  | some d => decide (communicated ≤ d)

/-- Literal reading: without an art. 147 declaration the opinion can never be late. -/
theorem literal_no_deadline_without_art147 (s : Situacao) (c : Nat) :
    onTime (deadlineLiteral s none) c = true := rfl

/-- Literal reading: an earlier art. 147 declaration can make the opinion late even if it is
communicated on the very day of the employer's art. 161 declaration that opens the procedure (here 2
March and 1 June 2026). -/
theorem literal_can_expire_before_procedure (s : Situacao) :
    ∃ d147 d161 : Nat, onTime (deadlineLiteral s (some d147)) d161 = false ∧
      onTime (some (deadlineCorrected s d161)) d161 = true :=
  ⟨Date.toDays ⟨2026, 3, 2⟩, Date.toDays ⟨2026, 6, 1⟩, by cases s <;> decide +kernel⟩

/-- The two readings can give different deadlines: declarations on 2 March (art. 147) and 6 July
2026 (art. 161). -/
theorem art166_readings_differ (s : Situacao) :
    deadlineLiteral s (some (Date.toDays ⟨2026, 3, 2⟩)) ≠
      some (deadlineCorrected s (Date.toDays ⟨2026, 7, 6⟩)) := by
  cases s <;> decide +kernel

/-! ## Art. 169 -/

/-- Kind of fine. -/
inductive FineKind | accidentRules | other
  deriving Repr, DecidableEq

/-- Destination of a fine's proceeds, in hundredths of a cent. -/
structure FineSplit where
  state : Int
  fat : Int
  /-- Proceeds left to CT art. 566 (art. 169 n.º 2). -/
  ct566 : Int
  deriving Repr, DecidableEq

/-- Source: Lei 98/2009 [corpo] art. 169 n.ºs 1–2 (vigor 1900-01-01). Fines for breach of the accident-at-work
rules: 60 % to the State, 40 % to the Fundo de Acidentes de Trabalho; other fines follow CT art. 566. -/
def fineSplit (k : FineKind) (fine : Cents) : FineSplit :=
  match k with
  | .accidentRules => ⟨fine * 60, fine * 40, 0⟩
  | .other => ⟨0, 0, fine * 100⟩

/-- The whole fine is always allocated, nothing more. -/
theorem fineSplit_total (k : FineKind) (f : Cents) :
    (fineSplit k f).state + (fineSplit k f).fat + (fineSplit k f).ct566 = f * 100 := by
  cases k <;> simp [fineSplit] <;> omega

/-! ## Art. 179 -/

/-- Start of the one-year period of art. 179 n.º 1, if any. -/
def caducidadeStart (death : Option Date) (discharge : Option Date) (formallyCommunicated : Bool) :
    Option Date :=
  match death with
  | some d => some d
  | none => if formallyCommunicated then discharge else none

/-- Last day to sue for the benefits: one year after `inicio`, passed from a closed day or the
judicial holidays to the next working day. Both codes to which art. 180 sends move a closed end.

Source: Lei 98/2009 [corpo] arts. 179 n.º 1 and 180 (vigor 1900-01-01);
Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). -/
def fimDoAnoParaAcao (inicio : Date) : Nat :=
  roll (fun n => calendario.opn n && !calendario.fer n) (addMonths inicio 12).toDays

/-- Whether the right of action to the benefits has lapsed on `actionDate`.

Source: Lei 98/2009 [corpo] art. 179 n.º 1 (vigor 1900-01-01), «caduca no prazo de um ano a contar
da data da alta clínica formalmente comunicada ao sinistrado ou, se do evento resultar a morte, a
contar desta». -/
def actionLapsed (death discharge : Option Date) (formallyCommunicated : Bool)
    (actionDate : Date) : Bool :=
  match caducidadeStart death discharge formallyCommunicated with
  | none => false
  | some s => decide (fimDoAnoParaAcao s < actionDate.toDays)

/-- Discharge communicated on 10 January 2025: the year ends on a Saturday, and an action of Monday,
12 January 2026, is still in time. -/
theorem acao_no_dia_util_seguinte :
    actionLapsed none (some ⟨2025, 1, 10⟩) true ⟨2026, 1, 12⟩ = false ∧
    actionLapsed none (some ⟨2025, 1, 10⟩) true ⟨2026, 1, 13⟩ = true := by
  decide +kernel

/-- Discharge on 1 August 2025: the year ends in the judicial holidays, and the last day to sue is
1 September 2026. -/
example : actionLapsed none (some ⟨2025, 8, 1⟩) true ⟨2026, 9, 1⟩ = false ∧
    actionLapsed none (some ⟨2025, 8, 1⟩) true ⟨2026, 9, 2⟩ = true := by
  decide +kernel

/-- The nominal last day of the prescription, before it passes from a Sunday or holiday: five years
after the later of maturity and personal knowledge.

Source: Lei 98/2009 [corpo] art. 179 n.ºs 2–3 (vigor 1900-01-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def benefitNamedDay (maturity knowledge : Date) : Date :=
  addMonths (if maturity ≤ knowledge then knowledge else maturity) 60

/-- Benefits fixed by a court decision or by the occupational-risk service prescribe five years
after maturity, the period not running before the beneficiary has personal knowledge of the fixing.
The end passes from a Sunday or holiday to the next working day. `true` = prescribed at `t`.

Source: Lei 98/2009 [corpo] art. 179 n.ºs 2–3 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). -/
def benefitPrescribed (fixedByCourtOrService : Bool) (maturity : Date) (knowledge : Option Date) (t : Date) :
    Bool :=
  fixedByCourtOrService &&
    match knowledge with
    | none => false
    | some k => decide (ccEnd calendario (benefitNamedDay maturity k).toDays 0 < t.toDays)

/-- Known on 9 March 2020: the five years end on Sunday, 9 March 2025, so Monday is still in
time. -/
example : [10, 11].map (fun d =>
    benefitPrescribed true ⟨2020, 1, 1⟩ (some ⟨2020, 3, 9⟩) ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-- An uncommunicated discharge never starts the period (absent death). -/
theorem uncommunicated_discharge_no_lapse (dis : Option Date) (t : Date) :
    actionLapsed none dis false t = false := rfl

/-- Without personal knowledge the benefit never prescribes. -/
theorem no_knowledge_no_prescription (b : Bool) (m t : Date) : benefitPrescribed b m none t = false := by
  cases b <;> rfl

/-- Nothing prescribes up to the nominal last day, five years after the later of maturity and
knowledge. -/
theorem not_prescribed_by_named_day (m k t : Date)
    (h : t.toDays ≤ (benefitNamedDay m k).toDays) :
    benefitPrescribed true m (some k) t = false := by
  simp only [benefitPrescribed, Bool.true_and, decide_eq_false_iff_not]
  exact Nat.not_lt.2 (Nat.le_trans h (roll_ge _ _))

end Law.Acts.Lei_98_2009.P014
