import Law.Common

/-!
# Estatutos da AMT (DL 78/2014, anexo): attributions, regulations, staff, revenue, sanctions, appeals

## Articles formalized
DL 78/2014 [anexo] art. 5 (n.º 4 i) tacit port-regulation approval after 45 days; n.º 6 exclusion in the autonomous
regions), 6 (public consultation: minimum 30 working days), 8 (AMT information deadline at most 30 days),
14 (board exclusivity, two-year cooling-off, half-salary compensation and its exclusions, restitution),
23 (fiscal único: ROC/SROC, four-year non-renewable term, four-year wait), 24 (30-day opinion deadline),
28 (staff/directors: exclusivity, two-year cooling-off, restitution capped at three years, exclusions),
32 (revenue: port coefficient up to 2 %, 30 % shares, 40/60 split, despachos by end of May),
37 (interim measures: 90 days, hearing within 10 days or lapse), 38 (complaints decided within 90 days, extensions),
40 (coima frames), 42 (accessory sanctions: conditions, two-year maximum), 43 (appeals: suspensive effect, 30-day
remittance, opposition to decision by despacho, withdrawal needs AMT agreement).
Triaged: art. 34 and 41 (organisational).

## Modelling choices and readings
* Periods are nominal day counts (`Nat`) from the trigger the article names; the statute does not say how to count
  them (except art. 6, "dias úteis", which is a count of working days). Months are counts of whole months.
* Judgment criteria ("motivos de urgência devidamente fundamentados", "urgência imperiosa", "prejuízo considerável",
  "afetem gravemente", "prorrogação devidamente fundamentada", "sério risco") are `Bool` inputs.
* Art. 5 n.º 4 i): the opinion is binding, so a negative opinion issued within 45 days blocks approval; once 45 days
  have run without an opinion the port administration may approve. An opinion issued after day 45 is read as no
  longer blocking (the power to approve has already arisen). In the autonomous regions n.º 6 removes the opinion.
* Art. 14 n.º 2: the compensation is half of the monthly salary, truncated to the cent (the statute does not round).
  n.º 3 a) "Se e enquanto" is month by month; b) only when the member opts for the pension; c) only when the mandate
  ended by expiry of its term.
* Art. 14 n.º 4 and 28 n.º 2: the CPI update coefficient is a parameter applied by the caller; we compare the
  un-updated sums with a constant monthly pay. Art. 28 n.º 2 "até ao máximo de três anos" is read as at most 36
  months of remuneration.
* Art. 40: frames in cents; the negligence/attempt rules of the RGCO (n.º 3) are not encoded.

## Notes (not findings)
* Art. 14 n.º 2 binds every former board member for two years, but n.º 3 c) denies the compensation when the mandate
  ends otherwise than by expiry of its term (e.g. resignation or dismissal): such a member is bound without pay
  (`removido_sem_compensacao`). Art. 28 n.º 3, for directors, instead lifts the ban when cessation is at the AMT's
  initiative (`diretor_afastado_livre`). A policy difference, not an inconsistency.
* Art. 14 n.º 4 (board) has no ceiling on restitution, while art. 28 n.º 2 (directors) caps it at three years
  (`restituicao_conselho_maior`).
* Art. 23 n.º 1 says the term is "não sendo renovável, sem prejuízo do disposto no n.º 3"; n.º 3 permits a new
  appointment once four years have passed, which we encode. N.º 4 lets the fiscal único serve beyond four years until
  replaced; the term limit concerns appointment, not actual service.
* Art. 6 n.º 3 sets no floor for the shortened period in urgent cases (`urgencia_sem_minimo`).
* Art. 32 n.º 1 b) and c): the despachos must be issued by the end of May (n.º 2); no consequence of lateness is stated.
* Art. 40: the singular frame ends (3 740,98 €) below where the collective frame starts (5 000 €)
  (`molduras_disjuntas`).

## Findings
None.

## Left out
Art. 5 n.º 1–5 except n.º 4 i) and n.º 6 (attributions), art. 6 n.º 1, 2, 4–6 (procedure), art. 14 n.º 5–6,
art. 24 n.º 1 and 3 (list of competences and rights), art. 28 n.º 4–5, art. 32 n.º 3–8 (other revenue, coercive
collection), art. 38 n.º 1, 2, 4, 5, art. 40 n.º 3 (RGCO by reference), art. 43 n.º 1–3, 8–10 (jurisdiction).
-/

namespace Law.Acts.DL_78_2014.P007

open Law

/-! ## Art. 5 — port regulations (n.º 4 i) and autonomous regions (n.º 6) -/

/-- Where the port lies. -/
inductive Regiao | continente | acores | madeira
  deriving DecidableEq, Repr

def Regiao.autonoma : Regiao → Bool
  | .continente => false
  | _ => true

/-- Source: DL 78/2014 [anexo] art. 5 n.º 6 (vigor 2026-10-01). The attributions of n.º 4 e), f) and i) (port tariff
regulations, tariff instructions, binding opinion on port regulations) do not apply in the Azores and Madeira. -/
def portAttributionApplies (r : Regiao) : Bool := !r.autonoma

/-- An opinion of the AMT on a port regulation: day issued (counted from submission) and whether favourable. -/
structure Parecer where
  dia : Nat
  favoravel : Bool

/-- Source: DL 78/2014 [anexo] art. 5 n.º 4 i) (vigor 2026-10-01). May the port administration approve its
exploitation/use regulation on day `t` after submission? Binding opinion; approval without it once 45 days have run
with no opinion; no opinion at all in the autonomous regions (n.º 6). -/
def mayApprovePortRegulation (r : Regiao) (p : Option Parecer) (t : Nat) : Bool :=
  if !portAttributionApplies r then true
  else match p with
    | some o => if o.dia ≤ 45 ∧ o.dia ≤ t then o.favoravel else 45 < t
    | none => 45 < t

/-- A negative opinion issued in time blocks approval forever (it is binding). -/
theorem parecer_negativo_bloqueia (d t : Nat) (h : d ≤ 45) (ht : d ≤ t) :
    mayApprovePortRegulation .continente (some ⟨d, false⟩) t = false := by
  simp [mayApprovePortRegulation, portAttributionApplies, Regiao.autonoma, h, ht]

/-- Silence: after day 45 the port may approve without the opinion, whatever later happens. -/
theorem silencio_permite (t : Nat) (h : 45 < t) :
    mayApprovePortRegulation .continente none t = true := by
  simp [mayApprovePortRegulation, portAttributionApplies, Regiao.autonoma, h]

/-! ## Art. 6 — public consultation on regulations -/

/-- Source: DL 78/2014 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The comment period on a draft regulation with external
effect is at least 30 working days, unless a shorter one is fixed for duly justified urgency. -/
def consultationPeriodLawful (urgenciaFundamentada : Bool) (diasUteis : Nat) : Bool :=
  urgenciaFundamentada || 30 ≤ diasUteis

/-- With justified urgency the text sets no floor: even a zero-day period passes. -/
theorem urgencia_sem_minimo : consultationPeriodLawful true 0 = true := rfl

/-! ## Art. 8 — duty to cooperate -/

/-- Source: DL 78/2014 [anexo] art. 8 (vigor 1900-01-01). The deadline the AMT sets for supplying requested information
and documents may not exceed 30 days. -/
def infoDeadlineLawful (prazo : Nat) : Bool := prazo ≤ 30

/-- Source: DL 78/2014 [anexo] art. 8 (vigor 1900-01-01). The regulated entity is in breach when it has not supplied
the information by the day the (lawful) deadline expires. -/
def cooperationBreached (prazo diaEntrega : Nat) (entregue : Bool) : Bool :=
  infoDeadlineLawful prazo && (!entregue || prazo < diaEntrega)

/-! ## Art. 14 — board members -/

/-- An activity a board member wants to keep during the mandate. -/
inductive Atividade
  | orgaoSoberaniaRegionalLocal
  | funcaoPublicaOuProfissional
  | docenciaInvestigacao (remunerada : Bool)
  | vinculoEntidadeRegulada (comoCliente : Bool)
  | vinculoEntidadeConflituante
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Exclusivity: is the activity compatible with the
board mandate? Only unpaid teaching/research, and relations with regulated entities as a client, are allowed. -/
def compatible : Atividade → Bool
  | .docenciaInvestigacao r => !r
  | .vinculoEntidadeRegulada c => c
  | _ => false

/-- Source: DL 78/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). For two years (24 months) after the mandate ends, a
former member may not enter into any relation with entities regulated by the AMT. -/
def boardCoolingBan (mesesDesdeCessacao : Nat) : Bool := mesesDesdeCessacao < 24

/-- How the mandate ended. -/
inductive Cessacao | decursoPrazo | outroMotivo
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 14 n.º 2 e n.º 3 (vigor 1900-01-01). Compensation due for month `m` after the
mandate: half the monthly salary during the 24-month ban, except (a) in a month with other paid activity, (b) if the
member is entitled to a pension and opts for it, (c) if the mandate ended for a reason other than expiry of its term. -/
def boardCompensation (salario : Cents) (m : Nat) (cess : Cessacao) (outraRemunerada : Bool)
    (optaPensao : Bool) : Cents :=
  if boardCoolingBan m && cess == .decursoPrazo && !outraRemunerada && !optaPensao then salario / 2 else 0

/-- A member whose mandate ended early is still banned for two years but receives nothing. -/
theorem removido_sem_compensacao (s : Cents) (m : Nat) (h : m < 24) (o p : Bool) :
    boardCoolingBan m = true ∧ boardCompensation s m .outroMotivo o p = 0 := by
  simp [boardCoolingBan, boardCompensation, h]

/-- Source: DL 78/2014 [anexo] art. 14 n.º 4 (vigor 1900-01-01). On breach of the ban, restitution of all net
remuneration earned while in office plus all net compensation received (amounts already CPI-updated by the caller). -/
def boardRestitution (remuneracoesLiquidas compensacoesLiquidas : Cents) : Cents :=
  remuneracoesLiquidas + compensacoesLiquidas

/-! ## Art. 28 — staff and directors -/

/-- Source: DL 78/2014 [anexo] art. 28 n.º 1 (vigor 2015-02-03). Staff and directors are under the exclusivity of
art. 14 n.º 1, with the necessary adaptations. -/
def staffCompatible (a : Atividade) : Bool := compatible a

/-- Why a director's functions ended. -/
inductive CessacaoDirecao
  | caducidadeTermo        -- expiry of a fixed-term contract
  | regressoOrigem         -- end of comissão de serviço with return to the original post
  | iniciativaAMT
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 28 n.º 2 e n.º 3 (vigor 2015-02-03). Two-year (24-month) ban on relations with
regulated entities after leaving a direction post, except on expiry of a fixed-term contract, return to the original
post at the end of a comissão de serviço, or cessation at the AMT's initiative. -/
def directorCoolingBan (c : CessacaoDirecao) (mesesDesdeCessacao : Nat) : Bool :=
  c == .outra && mesesDesdeCessacao < 24

/-- Source: DL 78/2014 [anexo] art. 28 n.º 2 (vigor 2015-02-03). On breach, restitution of the net remuneration
received, up to a maximum of three years (36 months); constant monthly pay `p` over `meses` months, before the CPI
update. -/
def directorRestitution (p : Cents) (meses : Nat) : Cents := p * min (meses : Int) 36

/-- A director removed by the AMT is free at once. -/
theorem diretor_afastado_livre (m : Nat) : directorCoolingBan .iniciativaAMT m = false := rfl

/-- Same monthly pay, same time in office: the board member's restitution is never smaller than a director's, and is
strictly larger beyond three years (no cap in art. 14 n.º 4). -/
theorem restituicao_conselho_maior (p comp : Cents) (meses : Nat) (hp : 0 ≤ p) (hc : 0 ≤ comp) :
    directorRestitution p meses ≤ boardRestitution (p * meses) comp ∧
    (0 < p → 36 < meses → directorRestitution p meses < boardRestitution (p * meses) comp) := by
  unfold directorRestitution boardRestitution
  unfold Cents at *
  constructor
  · have h1 : min (meses : Int) 36 ≤ (meses : Int) := by omega
    have := Int.mul_le_mul_of_nonneg_left h1 hp
    omega
  · intro hp' hm
    have h1 : min (meses : Int) 36 < (meses : Int) := by omega
    have := Int.mul_lt_mul_of_pos_left h1 hp'
    omega

/-! ## Art. 23 — fiscal único -/

/-- Kind of auditor. -/
inductive Auditor | roc | sroc | outro
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 23 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). May this auditor be appointed fiscal
único? Must be an ROC/SROC; chosen from CMVM-registered auditors unless that is not adequate (then from the OROC list);
not within four years (48 months) of the end of a previous mandate in any AMT organ. -/
def fiscalEligible (a : Auditor) (registadoCMVM inscritoOROC cmvmNaoAdequado : Bool)
    (mesesDesdeMandatoAnterior : Option Nat) : Bool :=
  (a == .roc || a == .sroc) &&
  (registadoCMVM || (cmvmNaoAdequado && inscritoOROC)) &&
  (match mesesDesdeMandatoAnterior with
   | none => true
   | some m => 48 ≤ m)

/-- Source: DL 78/2014 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The mandate lasts four years (48 months). -/
def fiscalMandatoMeses : Nat := 48

/-- Source: DL 78/2014 [anexo] art. 23 n.º 4 (vigor 1900-01-01). The fiscal único stays in office after the term
until actually replaced or a despacho ends the functions. -/
def fiscalInOffice (mesesDesdeInicio : Nat) (substituido despachoCessacao : Bool) : Bool :=
  mesesDesdeInicio < fiscalMandatoMeses || !(substituido || despachoCessacao)

/-- No immediate reappointment: right after a mandate the same auditor is ineligible. -/
theorem sem_renovacao_imediata (a : Auditor) (r i n : Bool) (m : Nat) (h : m < 48) :
    fiscalEligible a r i n (some m) = false := by
  have : ¬ 48 ≤ m := by omega
  simp [fiscalEligible, this]

/-! ## Art. 24 — opinions of the fiscal único -/

/-- Source: DL 78/2014 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Last day for an opinion: 30 days after receipt of the
documents, save imperative urgency (then a deadline fixed case by case, a parameter). -/
def opinionDeadline (rececao : Nat) (urgenciaImperiosa : Bool) (prazoUrgente : Nat) : Nat :=
  if urgenciaImperiosa then rececao + prazoUrgente else rececao + 30

/-! ## Art. 32 — revenue -/

/-- Source: DL 78/2014 [anexo] art. 32 n.º 1 c) (vigor 2023-01-08). Port regulation fee: a coefficient of at most 2 %
(2000 milli-percent) on the port's exploitation revenue; returns `none` if the fixed coefficient exceeds the cap.
Result in units of 10⁻⁵ cent. -/
def portRegulationFee (receitaExploracao : Cents) (coef : Rate) : Option Int :=
  if 0 ≤ coef ∧ coef ≤ 2000 then some (scaled receitaExploracao coef) else none

/-- Source: DL 78/2014 [anexo] art. 32 n.º 1 d) e e) (vigor 2023-01-08). AMT's share of the IMT revenue from vehicle
inspection centres and from private driving-exam entities: 30 % (units of 10⁻⁵ cent). -/
def imtShare (receita : Cents) : Int := scaled receita 30000

/-- Source: DL 78/2014 [anexo] art. 32 n.º 1 g) (vigor 2023-01-08). Contractual pecuniary sanctions under concession
contracts: 40 % to the AMT and 60 % to the State (units of 10⁻⁵ cent). -/
def concessionSanctionSplit (produto : Cents) : Int × Int := (scaled produto 40000, scaled produto 60000)

/-- Source: DL 78/2014 [anexo] art. 32 n.º 2 (vigor 2023-01-08). The annual despachos fixing the rail and port fees
(n.º 1 b) and c)) are timely if issued by the end of May of the year. -/
def despachoTimely (ano : Nat) (d : Date) : Bool := d.y < ano || (d.y == ano && d.m ≤ 5)

/-- The 40/60 split distributes exactly the whole product. -/
theorem split_exaustivo (x : Cents) :
    (concessionSanctionSplit x).1 + (concessionSanctionSplit x).2 = scaled x 100000 := by
  simp only [concessionSanctionSplit, scaled]; rw [← Int.mul_add]; omega

/-! ## Art. 37 — interim measures -/

/-- Source: DL 78/2014 [anexo] art. 37 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Is an interim measure in force on day
`t` after it was decreed? It requires a risk of serious and irreparable (or hard to repair) harm; it lasts until
revoked and at most 90 days unless extended with reasons (to `fimProrrogado`); it must be preceded by a hearing,
except when that would seriously endanger it, in which case the addressees must be heard within 10 days or it lapses. -/
def interimInForce (prejuizoGrave : Bool) (t : Nat) (revogada : Bool) (fimProrrogado : Option Nat)
    (audienciaPrevia serioRisco : Bool) (diaAudicao : Option Nat) : Bool :=
  let duracao := match fimProrrogado with | some f => max f 90 | none => 90
  let audicaoOk :=
    audienciaPrevia ||
    (serioRisco && match diaAudicao with
      | some h => h ≤ 10
      | none => t ≤ 10)
  prejuizoGrave && !revogada && t ≤ duracao && audicaoOk

/-- Without prior hearing and without hearing within 10 days, the measure has lapsed by day 11. -/
theorem caducidade_sem_audicao (t : Nat) (h : 10 < t) (r : Bool) (f : Option Nat) :
    interimInForce true t r f false true none = false := by
  have : ¬ t ≤ 10 := by omega
  simp [interimInForce, this]

/-! ## Art. 38 — complaints and conciliation -/

/-- Source: DL 78/2014 [anexo] art. 38 n.º 3 (vigor 1900-01-01). Maximum days from receipt to decide: 90, plus an
equal 90 when complementary information is needed, or a longer extension agreed with the complainant. -/
def complaintDeadline (precisaInformacao : Bool) (prorrogacaoAcordada : Option Nat) : Nat :=
  let infoExt := if precisaInformacao then 90 else 0
  match prorrogacaoAcordada with
  | some n => 90 + max infoExt n
  | none => 90 + infoExt

/-- Without the complainant's agreement the deadline never exceeds 180 days. -/
theorem prazo_queixa_max (b : Bool) : complaintDeadline b none ≤ 180 := by
  cases b <;> decide

/-! ## Art. 40 — coimas -/

inductive Pessoa | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Coima frame (cents) for every infraction in a) to j):
1 000,00 € to 3 740,98 € for a natural person, 5 000,00 € to 44 891,81 € for a legal person. -/
def moldura : Pessoa → Cents × Cents
  | .singular => (100000, 374098)
  | .coletiva => (500000, 4489181)

/-- Source: DL 78/2014 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Is the coima within the frame? -/
def coimaLawful (p : Pessoa) (c : Cents) : Bool := (moldura p).1 ≤ c && c ≤ (moldura p).2

/-- Source: DL 78/2014 [anexo] art. 40 n.º 2 (vigor 1900-01-01). For an omission of a duty or order, paying the coima
does not release the offender from the duty if it can still be performed. -/
def dutySurvives (omissao aindaPossivel : Bool) : Bool := omissao && aindaPossivel

/-- The two frames do not overlap: no amount is lawful for both kinds of person. -/
theorem molduras_disjuntas (c : Cents) :
    ¬ (coimaLawful .singular c = true ∧ coimaLawful .coletiva c = true) := by
  intro ⟨h1, h2⟩
  unfold coimaLawful moldura at h1 h2
  unfold Cents at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  omega

/-! ## Art. 42 — accessory sanctions -/

/-- Accessory sanctions of RGCO art. 21 n.º 1 that art. 42 n.º 1 allows (by letter). -/
inductive AlineaRGCO21 | b | c | f | g | outra
  deriving DecidableEq, Repr

/-- Source: DL 78/2014 [anexo] art. 42 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). May this accessory sanction be imposed
together with a coima for an art. 40 n.º 1 infraction? Only letters b), c), f), g) of RGCO art. 21 n.º 1; only for
infractions seriously affecting users' rights or repeated serious non-compliance with operating requirements; at most
two years (24 months). -/
def accessoryLawful (alinea : AlineaRGCO21) (coimaArt40 afetaGravementeUtentes incumprimentoReiterado : Bool)
    (meses : Nat) : Bool :=
  alinea != .outra && coimaArt40 && (afetaGravementeUtentes || incumprimentoReiterado) && meses ≤ 24

/-! ## Art. 43 — judicial review -/

/-- Source: DL 78/2014 [anexo] art. 43 n.º 4 (vigor 1900-01-01). The appeal has suspensive effect only if the decision
applies a coima or other sanction, the appellant requests it when filing, execution would cause considerable harm, a
caução is offered, and it is actually provided within the period the court fixes. Otherwise devolutive only. -/
def suspensiveEffect (aplicaSancao requeridoNaInterposicao prejuizoConsideravel oferecaCaucao
    caucaoPrestadaNoPrazo : Bool) : Bool :=
  aplicaSancao && requeridoNaInterposicao && prejuizoConsideravel && oferecaCaucao && caucaoPrestadaNoPrazo

/-- Source: DL 78/2014 [anexo] art. 43 n.º 5 (vigor 1900-01-01). After an appeal against a final conviction, the AMT
sends the file to the Ministério Público within 30 days, not extendable. -/
def remessaTimely (diasDesdeInterposicao : Nat) : Bool := diasDesdeInterposicao ≤ 30

/-- Source: DL 78/2014 [anexo] art. 43 n.º 6 (vigor 1900-01-01). The court may decide by despacho, without a hearing,
only if none of the AMT, the Ministério Público or the defendant objects. -/
def mayDecideByDespacho (opoeAMT opoeMP opoeArguido : Bool) : Bool := !(opoeAMT || opoeMP || opoeArguido)

/-- Source: DL 78/2014 [anexo] art. 43 n.º 7 (vigor 1900-01-01). The Ministério Público may withdraw the accusation only
with the AMT's agreement. -/
def withdrawalEffective (mpDesiste amtConcorda : Bool) : Bool := mpDesiste && amtConcorda

end Law.Acts.DL_78_2014.P007
