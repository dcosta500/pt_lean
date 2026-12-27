import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 26/2004 (Estatuto do Notariado) — batch 014: arts. 80, 81, 83, 84, 87, 90, 92, 95, 99, 103, 104, 106, 107,
# 108, 111, 113, 119, 120, 122, 129

## Articles formalized
The text of arts. 92, 95, 99, 103 and 104 is the one before their revocation. Lei 155/2015 art. 7 a)
revoked «os artigos 91.º a 105.º» of the Estatuto, in force since 2015-10-15, and the republication
in its anexo II prints arts. 103 and 104 as «(Revogado.)». The DB still prints the old text of these
articles and does not mark them as revoked; it only records art. 7 of Lei 155/2015 as amending them.
* art. 80: prescription periods of the disciplinary sanctions (2/2/3/5 years), counted from the day after the decision
  becomes final (`prescriptionDate`); `art80_mono` shows the period never decreases with the severity of the sanction.
* art. 81: what enters the cadastro (sanctions b)–e) of art. 70 n.º 1 and accessory sanctions; penal convictions) and
  the elimination of repreensão registada and multa five years after compliance (`inCadastro`).
* art. 83: who instructs and who decides: 15 working days for the Conselho do Notariado to claim
  instruction of a process opened by the Ordem (n.ºs 3–4) or after notice of new infractions
  (n.ºs 5–6), routing of the final report (n.ºs 8–9), and the Ordem-only processes (n.ºs 10–11)
  (`instructor`, `decider`).
* art. 84: choice between inquiry and disciplinary process, provisional suspension (conditions of n.º 6), the 1–5 / 2–8
  UC caução paid within 10 working days (n.º 7 a)), and the outcome on compliance or breach (n.ºs 8–9).
* art. 87 n.º 2: hearing period of at least 10 days.
* art. 90: rehabilitation after interdição definitiva: more than five years since the decision became irrecorrível and
  good conduct (an input).
* art. 92: six months to instruct and present for decision, extendable by up to 90 days for exceptional complexity;
  redistribution on breach.
* art. 95 n.º 3: inquiry instruction within 90 days; the instructor proposes disciplinary process iff there are
  sufficient indications.
* art. 99: answer period fixed between 10 and 20 days.
* art. 103: the day the sanction starts producing effects.
* art. 104: proceeds of multas; 30 days to pay, then enforcement by the Ministério Público.
* art. 106: two-year transition period.
* art. 107: the option of current notaries, the 30 working days, the presumption of integration in
  the DGRN once they have passed, the licence without pay up to five years, and the bar on
  re-applying after a return.
* art. 108: integration of the officials, transition with a notary's agreement, licence up to five years.
* art. 111 n.ºs 3–4: ajudantes not attending training within three years are barred from promotion competitions.
* art. 113: CGA regime of transitioning notaries: floor on the relevant remuneration, pension reference (average of the
  last three years, without holiday/Christmas subsidies, capped), matching contribution, effect of the SS option.
* art. 119, 120, 122: transformation in 90 working days (extendable at the notary's request), 60 to
  vacate public premises (unless agreed otherwise), 15 for taking office.

## Modelling choices and readings
* Dates use `Law.Date`; months and years use `Law.Prazos.addMonths` (CC-style end on the
  corresponding day or end of month). UC is a parameter (cents).
* Periods in days to do an act are working days (`Law.Prazos.fimDiasUteis`, CPA art. 87 c)): the
  Estatuto has no counting rule of its own, the disciplinary procedure takes the LTFP subsidiarily
  (art. 69 n.º 1), whose periods «contam-se nos termos do Código do Procedimento Administrativo»
  (Lei 35/2014 [decreto] art. 3), and the rest is administrative procedure. The other reading is
  consecutive days (`Law.Prazos.fimDoPrazo`, Código Civil art. 279 e)), with «15 dias» read as two
  weeks (art. 279 d)).
* The periods of the revoked arts. 92, 95 and 104, and the 15 days of the revoked art. 103, stay
  in consecutive days.
* Art. 84 n.º 7 a) says «10 dias úteis» itself and names no start: they are counted from the
  notification of the measures.
* Art. 81 n.º 4 and art. 111 n.º 3: a period in years includes its last day (Código Civil art.
  279 c)). On it the sanction is still in the cadastro and the ajudante may still attend. Only
  training attended within the three years counts: a later course does not lift the bar.
* Art. 107 n.ºs 2–3: an application filed in time counts at once; a late one does not change the
  presumption; while the 30 days run and none is filed, the option is undecided.
* Art. 120 n.º 1 does not say from when the 60 days run: they are counted from the licence.
* Art. 70 n.º 12: «reverte a favor do Estado, […] ou a favor do fundo de compensação […], nas
  proporções de 80 % e 20 %, respetivamente» is read as: fine of the Conselho → all to the State;
  fine of the Ordem → 80 % to the State, 20 % to the fund.
* Art. 80: the period is counted from `final + 1 day` and the sanction is prescribed on or after the date `n` years
  later. The end does not move from a Sunday or holiday, because it extinguishes the sanction; the
  other reading moves it (Código Civil art. 279 e)). The articles cited for the sanction list
  (art. 70 n.º 1) were read from the DB.
* Art. 83 n.º 4: silence within the 15 days counts as refusal. N.º 8 (sanctions only the Conselho may apply under art. 70
  n.º 3, i.e. d) and e)) and n.º 9 (a)–c) or archiving → the entity that opened the process).
* Art. 84 n.º 6 "abstratamente punível com sanção de advertência ou de repreensão registada" and "ausência de um grau
  de culpa elevado" are Bool inputs; the "prova bastante" judgment too.
* Art. 92 n.º 2 "até 90 dias" is read as one extension of at most 90 days added to the six months.
* Art. 104 n.º 2 "30 dias contadas da data da notificação": the 30th day after notification is the last day to pay.
* Art. 106, 107 n.º 2, 113 n.º 2: the entry-into-force date, the opening of the art. 123 competition and the art. 47 n.º 5
  EA ceiling are parameters (not read here).
* Art. 113 n.º 2: the pension reference is the average of the monthly remunerations of the last 36 months after removing
  holiday/Christmas subsidies, then capped; n.º 4: the contribution equals the quota, so the CGA receives twice the quota.

## Findings
* None. The two that were here compared revoked articles with the law in force (see the notes).

## Notes (not findings)
* Art. 81 n.º 4 in the DB ends with a stray «2 - No caso de concluir pelo arquivamento …» — a DB artefact, ignored.
* Art. 84 n.º 6 speaks of suspension within the «processo de inquérito», n.º 8 of continuing the «processo disciplinar
  suspenso»: drafting slip, the process is simply resumed.
* `art104_vs_art70_conselho` is not a finding: art. 104 n.º 1 («constituem receita do fundo de
  compensação») is revoked (see above), so today only art. 70 n.º 12 (vigor 2024-03-01) governs a
  multa applied by the Conselho, which «reverte a favor do Estado». The theorem compares the text
  before the revocation with the one in force.
* `art103_aviso_route_needs_art82n3` is not a finding: art. 103 points to art. 82 n.º 3, but Lei
  155/2015 art. 7 a) revoked both in the same act, so the reference was never left without object.
  Today art. 77 n.º 1 governs the start: «no dia seguinte àquele em que a decisão se torne
  definitiva» (not in this batch).
* Art. 99 refers to «artigos de acusação» and arts. 82 and 85 ff., whose procedural content (art. 82 n.ºs 2–3) is
  revoked; only the 10–20 day window is encoded.

## Left out
* Art. 81 n.º 2 (who manages the cadastro), art. 83 n.ºs 1, 2, 7 (competence and notification
  duties), art. 84 n.º 5 (liminary archiving), art. 87 n.º 1, art. 90 n.º 2 (publicity), art. 106
  n.º 2, art. 113 n.ºs 3, 5–7 (payment deadlines and cross-references to EA/EPS/DL 361/98 not
  expanded), art. 120 n.º 2.
* Art. 129 (organisational: a five-year mandate to review the Estatuto, with no consequence
  attached).
-/

namespace Law.Acts.DL_26_2004.P014

open Law
open Law.Prazos (fimDiasUteis)

/-! ## Sanctions (art. 70 n.º 1, read for the cross-references) -/

/-- Source: DL 26/2004 [decreto] art. 70 n.º 1 a)–e) (vigor 2024-03-01). The disciplinary sanctions, in increasing
severity. -/
inductive Sanction | advertencia | repreensao | multa | suspensao | interdicao
  deriving DecidableEq, Repr

/-- Severity rank (alínea order of art. 70 n.º 1). -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .repreensao => 1 | .multa => 2 | .suspensao => 3 | .interdicao => 4

/-- Source: DL 26/2004 [decreto] art. 70 n.º 3 (vigor 2024-03-01). Sanctions d) and e) are reserved to the Conselho do
Notariado (save art. 83 n.º 10). -/
def onlyConselho (s : Sanction) : Bool := decide (3 ≤ s.rank)

/-! ## Art. 80 — prescription -/

/-- Source: DL 26/2004 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Prescription period, in years, of each sanction. -/
def prescriptionYears : Sanction → Nat
  | .advertencia | .repreensao => 2
  | .multa => 2
  | .suspensao => 3
  | .interdicao => 5

/-- Source: DL 26/2004 [decreto] art. 80 n.º 2 (vigor 1900-01-01). The period runs from the day after the decision
becomes final; the sanction is prescribed from this date on. -/
def prescriptionDate (s : Sanction) (final : Date) : Date :=
  Law.Prazos.addMonths (final.addDays 1) (12 * prescriptionYears s)

/-- Source: DL 26/2004 [decreto] art. 80 (vigor 1900-01-01). Whether the sanction is prescribed on
`today`; the end does not move from a Sunday or holiday. -/
def prescribed (s : Sanction) (final today : Date) : Bool := decide (prescriptionDate s final ≤ today)

/-- A more severe sanction never prescribes sooner. -/
theorem art80_mono (a b : Sanction) (h : a.rank ≤ b.rank) : prescriptionYears a ≤ prescriptionYears b := by
  cases a <;> cases b <;> simp_all [Sanction.rank, prescriptionYears]

/-! ## Art. 81 — cadastro -/

/-- Source: DL 26/2004 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Sanctions of art. 70 n.º 1 b)–e) enter the
cadastro (advertência does not). -/
def entersCadastro (s : Sanction) : Bool := decide (1 ≤ s.rank)

/-- Source: DL 26/2004 [decreto] art. 81 n.º 4 (vigor 1900-01-01). Repreensão registada and multa
are eliminated once five years from compliance have passed, the last day included; `complied` is
the date of compliance (none if not yet complied). -/
def inCadastro (s : Sanction) (complied : Option Date) (today : Date) : Bool :=
  entersCadastro s &&
    match s, complied with
    | .repreensao, some c | .multa, some c => decide (today ≤ Law.Prazos.addMonths c 60)
    | _, _ => true

example : [10, 11].map (fun d => inCadastro .multa (some ⟨2021, 3, 10⟩) ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Suspension and interdiction are never eliminated from the cadastro under art. 81. -/
theorem art81_severe_permanent (s : Sanction) (h : 3 ≤ s.rank) (c : Option Date) (t : Date) :
    inCadastro s c t = true := by
  cases s <;> simp_all [Sanction.rank, inCadastro, entersCadastro] <;> cases c <;> rfl

/-! ## Art. 83 — instruction and decision -/

inductive Entity | conselho | ordem
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 83 n.ºs 3–4, 6 (vigor 2024-03-01). The Conselho's request
counts only if made within 15 working days of the notification. -/
def timelyClaim (claimed : Bool) (notified claimDay : Date) : Bool :=
  claimed && decide (claimDay ≤ fimDiasUteis notified 15)

example : [23, 24].map (fun d => timelyClaim true ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Who appoints the instructor: a process opened by the Ordem goes to the Conselho if claimed in
time (n.º 3, or n.º 6 after notice of new infractions), otherwise the Ordem appoints (n.º 4);
Ordem-only duties stay with the Ordem (n.º 10). Without a claim the answer `ordem` holds only once
the 15 days are over, or the Conselho has declined (n.º 4).
Source: DL 26/2004 [decreto] art. 83 n.ºs 3–6, 10 (vigor 2024-03-01). -/
def instructor (opener : Entity) (ordemOnly initialClaim laterClaim : Bool) : Entity :=
  if ordemOnly then .ordem
  else match opener with
    | .conselho => .conselho
    | .ordem => if initialClaim || laterClaim then .conselho else .ordem

/-- Source: DL 26/2004 [decreto] art. 83 n.ºs 8–11 (vigor 2024-03-01). Who decides, from the final report's proposal
(`none` = archiving): d)/e) go to the Conselho (n.º 8), a)–c) or archiving to the opener (n.º 9); in Ordem-only
processes the Ordem decides everything, d) and e) included (n.ºs 10–11). -/
def decider (opener : Entity) (ordemOnly : Bool) (proposal : Option Sanction) : Entity :=
  if ordemOnly then .ordem
  else match proposal with
    | some s => if onlyConselho s then .conselho else opener
    | none => opener

/-- Outside Ordem-only cases, a d)/e) proposal is always decided by the Conselho, consistently with art. 70 n.º 3. -/
theorem art83_severe_conselho (o : Entity) (s : Sanction) (h : onlyConselho s = true) :
    decider o false (some s) = .conselho := by
  simp [decider, h]

/-! ## Art. 84 — forms of process, provisional suspension -/

inductive Form | inquerito | disciplinar
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 84 n.ºs 2–4 (vigor 1900-01-01). Disciplinary process when there are indications
that an identified member committed concrete facts; inquiry otherwise. -/
def form (offenderIdentified factsConcrete : Bool) : Form :=
  if offenderIdentified && factsConcrete then .disciplinar else .inquerito

/-- Source: DL 26/2004 [decreto] art. 84 n.º 6 (vigor 1900-01-01). Provisional suspension is available on sufficient
proof of an infraction punishable with advertência or repreensão registada, no prior suspension for the same type of
infraction and no high degree of guilt. -/
def suspensionAvailable (sufficientProof : Bool) (abstractSanction : Sanction) (priorSameType highGuilt : Bool) :
    Bool :=
  sufficientProof && decide (abstractSanction.rank ≤ 1) && !priorSameType && !highGuilt

/-- Source: DL 26/2004 [decreto] art. 84 n.º 7 a) (vigor 1900-01-01). The caução: 1 to 5 UC for natural persons, 2 to
8 UC for legal persons (`uc` in cents). -/
def cauçãoValid (legalPerson : Bool) (uc amount : Cents) : Bool :=
  if legalPerson then decide (2 * uc ≤ amount ∧ amount ≤ 8 * uc)
  else decide (uc ≤ amount ∧ amount ≤ 5 * uc)

/-- Source: DL 26/2004 [decreto] art. 84 n.º 7 a) (vigor 1900-01-01). Payment within 10 working
days of the notification of the measures. -/
def paidInTime (notified paid : Date) : Bool := decide (paid ≤ fimDiasUteis notified 10)

example : [16, 17].map (fun d => paidInTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

inductive SuspOutcome | archivedWithRefund | resumed
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 84 n.ºs 8–9 (vigor 1900-01-01). Compliance with all measures → archiving and
refund of the sums paid; any breach → the process continues. -/
def suspOutcome (complied : Bool) : SuspOutcome := if complied then .archivedWithRefund else .resumed

/-! ## Art. 87, 90, 92, 95, 99 — procedural periods (92, 95, 99 revoked, see the header) -/

/-- Source: DL 26/2004 [decreto] art. 87 n.º 2 (vigor 1900-01-01). The hearing period fixed for the arguido after new
diligências must be at least 10 days. -/
def hearingPeriodValid (days : Nat) : Bool := decide (10 ≤ days)

/-- Source: DL 26/2004 [decreto] art. 90 n.º 1 (vigor 2024-03-01). Rehabilitation after interdição definitiva: more
than five years since the decision became irrecorrível, and good conduct shown. -/
def rehabilitationAdmissible (s : Sanction) (irrecorrivel request : Date) (goodConduct : Bool) : Bool :=
  decide (s = .interdicao) && decide (Law.Prazos.addMonths irrecorrivel 60 < request) && goodConduct

/-- Source: DL 26/2004 [decreto] art. 92 n.ºs 1–2 (vigor 1900-01-01). Deadline to instruct and present the process:
six months from notification of the instructor, plus an extension of at most 90 days for exceptional complexity. -/
def decisionDeadline (notified : Date) (extension : Nat) : Date :=
  (Law.Prazos.addMonths notified 6).addDays (min extension 90)

/-- Source: DL 26/2004 [decreto] art. 92 n.º 3 (vigor 1900-01-01). Missing the deadline triggers redistribution to
another instructor. -/
def redistribute (notified presented : Date) (extension : Nat) : Bool :=
  decide (decisionDeadline notified extension < presented)

/-- Source: DL 26/2004 [decreto] art. 95 n.º 3 (vigor 1900-01-01). Inquiry instruction within 90 days; the opinion
proposes the disciplinary process iff there are sufficient indications. -/
def inquiryDeadline (start : Date) : Date := start.addDays 90

/-- Source: DL 26/2004 [decreto] art. 95 n.º 3 (vigor 1900-01-01). The instructor's proposal. -/
def inquiryProposal (sufficientIndications : Bool) : Form :=
  if sufficientIndications then .disciplinar else .inquerito

/-- Source: DL 26/2004 [decreto] art. 99 (vigor 1900-01-01). In revision, the answer period is between 10 and 20 days. -/
def revisionAnswerValid (days : Nat) : Bool := decide (10 ≤ days ∧ days ≤ 20)

/-! ## Art. 103 — start of effects (revoked since 2015-10-15, see the header) -/

/-- Source: DL 26/2004 [decreto] art. 82 n.º 3 (vigor 1900-01-01). The provision art. 103 refers to is «(Revogado.)»:
no aviso can be published under it. -/
def art82n3InForce : Bool := false

/-- Source: DL 26/2004 [decreto] art. 103 (vigor 1900-01-01). Effects start the day after notification or, if the
arguido cannot be notified, 15 days after publication of the aviso of art. 82 n.º 3 (only if that provision is in
force). -/
def effectStart (notified : Option Date) (avisoPublished : Option Date) : Option Date :=
  match notified with
  | some n => some (n.addDays 1)
  | none => if art82n3InForce then avisoPublished.map (·.addDays 15) else none

/-- Without art. 82 n.º 3, the route of the aviso in art. 103 gives no date. Not a finding: both
were revoked by the same act (see the header). -/
theorem art103_aviso_route_needs_art82n3 (a : Option Date) : effectStart none a = none := rfl

/-! ## Art. 104 — multas (revoked since 2015-10-15, see the header) -/

inductive Recipient | fundoCompensacao | estado
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 104 n.º 1 (vigor 1900-01-01). All multas are revenue of the fundo de compensação. -/
def art104Recipient (_applier : Entity) : Recipient := .fundoCompensacao

/-- Source: DL 26/2004 [decreto] art. 70 n.º 12 (vigor 2024-03-01). A multa applied by the Conselho
do Notariado reverts to the State; one applied by the Ordem is split, so it has no single
recipient (`none`). -/
def art70Recipient : Entity → Option Recipient
  | .conselho => some .estado
  | .ordem => none

/-- For a multa applied by the Conselho, art. 104 n.º 1 before its revocation and art. 70 n.º 12
name different recipients. Not a finding: only art. 70 n.º 12 is in force (see the header). -/
theorem art104_vs_art70_conselho : art70Recipient .conselho ≠ some (art104Recipient .conselho) := by decide

/-- Source: DL 26/2004 [decreto] art. 104 n.º 2 (vigor 1900-01-01). Unpaid 30 days after notification → enforcement
by the Ministério Público. -/
def enforcementDue (notified today : Date) (paid : Bool) : Bool :=
  !paid && decide (notified.addDays 30 < today)

/-! ## Transitional regime (arts. 106–122) -/

/-- Source: DL 26/2004 [decreto] art. 106 n.º 1 (vigor 1900-01-01). End of the two-year transition, from the entry into
force (a parameter). -/
def transitionEnd (entry : Date) : Date := Law.Prazos.addMonths entry 24

inductive NotaryOption | novoRegime | dgrn | porDecidir
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 107 n.ºs 2–3 (vigor 1900-01-01). The option as it stands on
`today`: the new regime once the application is filed within 30 working days of the opening of the
art. 123 competition; the DGRN is presumed only after those days; before that, undecided. -/
def notaryOption (opening : Date) (filed : Option Date) (today : Date) : NotaryOption :=
  let limite := fimDiasUteis opening 30
  if filed.any (fun f => decide (f ≤ today) && decide (f ≤ limite)) then .novoRegime
  else if limite < today then .dgrn
  else .porDecidir

/-- A competition opened on 2 March 2026 takes applications until 14 April. -/
example : [⟨2026, 3, 2⟩, ⟨2026, 4, 14⟩, ⟨2026, 4, 15⟩].map (notaryOption ⟨2026, 3, 2⟩ none) =
    [.porDecidir, .porDecidir, .dgrn] := by
  decide +kernel

example : notaryOption ⟨2026, 3, 2⟩ (some ⟨2026, 4, 14⟩) ⟨2026, 4, 14⟩ = .novoRegime ∧
    notaryOption ⟨2026, 3, 2⟩ (some ⟨2026, 4, 15⟩) ⟨2026, 4, 20⟩ = .dgrn ∧
    notaryOption ⟨2026, 3, 2⟩ (some ⟨2026, 4, 14⟩) ⟨2026, 4, 10⟩ = .porDecidir := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 107 n.º 4 and art. 108 n.º 2 (vigor 1900-01-01). Licence without pay of at most
five years from the start of functions. -/
def licenceValid (start finish : Date) : Bool := decide (finish ≤ Law.Prazos.addMonths start 60)

/-- Source: DL 26/2004 [decreto] art. 107 n.º 6 (vigor 1900-01-01). A notary who requested return under n.º 5 may not
apply again to a licence competition. -/
def mayApplyAgain (returnedUnderN5 : Bool) : Bool := !returnedUnderN5

/-- Source: DL 26/2004 [decreto] art. 108 n.ºs 1–3 (vigor 1900-01-01). Officials are integrated in the DGRN unless they
transition with a notary's agreement; the licence then also needs ministerial authorisation. -/
def officialTransitions (notaryAgreement : Bool) : Bool := notaryAgreement

/-- Source: DL 26/2004 [decreto] art. 108 n.ºs 2–3 (vigor 1900-01-01). Officials' licence: requires notary agreement,
ministerial authorisation, and at most five years. -/
def officialLicenceOk (notaryAgreement ministerAuth : Bool) (start finish : Date) : Bool :=
  notaryAgreement && ministerAuth && licenceValid start finish

/-- Source: DL 26/2004 [decreto] art. 111 n.ºs 3–4 (vigor 1900-01-01). An ajudante (assigned, or
returning from the art. 108 n.º 2 licence) is barred from promotion competitions once three years
from the assignment have passed with no DGRN training attended within them
(`attendedTraining`). -/
def promotionBarred (assigned today : Date) (attendedTraining : Bool) : Bool :=
  !attendedTraining && decide (Law.Prazos.addMonths assigned 36 < today)

example : [10, 11].map (fun d => promotionBarred ⟨2023, 3, 10⟩ ⟨2026, 3, d⟩ false) =
    [false, true] := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 113 n.º 2 (vigor 1900-01-01). Relevant remuneration for CGA quotas: never below
the monthly average of the year before the transition. -/
def relevantRemuneration (actual priorYearMonthlyAvg : Cents) : Cents := max actual priorYearMonthlyAvg

/-- Source: DL 26/2004 [decreto] art. 113 n.º 2 (vigor 1900-01-01). Pension reference: average monthly remuneration
subject to quotas over the last three years (36 months), without holiday/Christmas subsidies, capped by the art. 47
n.º 5 EA limit (a parameter). -/
def pensionReference (last36MonthsTotal subsidies cap : Cents) : Cents :=
  min ((last36MonthsTotal - subsidies) / 36) cap

/-- Source: DL 26/2004 [decreto] art. 113 n.ºs 1, 4 (vigor 1900-01-01). Total paid to the CGA per month: quota plus an
equal contribution, unless the notary opted for the self-employed SS regime (CGA enrolment eliminated). -/
def cgaMonthly (optedSS : Bool) (quota : Cents) : Cents := if optedSS then 0 else 2 * quota

/-- The quota base never falls below the pre-transition average. -/
theorem art113_floor (a p : Cents) : p ≤ relevantRemuneration a p := by
  unfold relevantRemuneration Cents at *; omega

/-- Source: DL 26/2004 [decreto] art. 119 n.ºs 1–2 (vigor 1900-01-01). Transformation within 90
working days of the licence, exceptionally extended (by `extension` working days) only at the
notary's request. -/
def transformationDeadline (licence : Date) (requested : Bool) (extension : Nat) : Date :=
  fimDiasUteis licence (90 + if requested then extension else 0)

/-- Source: DL 26/2004 [decreto] art. 120 n.º 1 (vigor 1900-01-01). Public premises must be vacated
within 60 working days of the licence, unless agreed otherwise (`none` = no deadline). -/
def vacateDeadline (licence : Date) (agreementOtherwise : Bool) : Option Date :=
  if agreementOtherwise then none else some (fimDiasUteis licence 60)

/-- Source: DL 26/2004 [decreto] art. 122 (vigor 1900-01-01). Taking office at most 15 working days
after the transformation is concluded. -/
def takeOfficeDeadline (concluded : Date) : Date := fimDiasUteis concluded 15

/-- The three periods, each from 2 March 2026. -/
example : transformationDeadline ⟨2026, 3, 2⟩ false 0 = ⟨2026, 7, 10⟩ ∧
    vacateDeadline ⟨2026, 3, 2⟩ false = some ⟨2026, 5, 27⟩ ∧
    takeOfficeDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

end Law.Acts.DL_26_2004.P014
