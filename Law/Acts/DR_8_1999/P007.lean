import Law.Common
import Law.Prazos.Counting

/-!
# Registration of media bodies with the ERC (DR 8/1999): order and periods of registration, periodicity and
# suspension of publications, start of activity, coimas and revenue

## Articles formalized
DR 8/1999 [corpo] art. 4 (documents first, order of presentation, 20-day period, no tacit approval), 5-A (INPI's
two-business-day answer), 7 (invitation to cure in 10 business days, extension, refusal, renewal at any time),
8 (30 days to request the averbamento of later changes, ex officio exception), 15 (provisional inscription, 90-day
conversion, synopsis check, lapse), 21 (periodicity, suspension caps, gap before a new suspension), 27 (news agencies:
prior registration, six-month communication, cancellation), 29 (10 business days for documents requested by the ERC),
36-D (60 days to register an Internet-only programme service), 36-H and 36-L (prior registration of on-demand
audiovisual services and video-sharing platforms, three-month transitional period), 37 (coima frames and negligence),
39 (competences, 60/40 split of coima revenue).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Periods in plain days are nominal (`s + n`); "dias úteis" use `addC biz`
  from `Law.Prazos` with the business-day calendar `biz` as a parameter; periods in months use `addMonths` (CC 279
  c)). The batch has no counting rule of its own, so rolling an end that falls on a closed day is left out.
* Judgment facts ("desrespeitar, manifestamente, a sinopse", whether an operator is one of those of art. 5 n.º 2
  subject to prior appreciation by the ERC, whether the deficiencies were cured) are `Bool` inputs.
* Art. 4 n.º 4: the outcome of a request is the express decision if any; silence never yields approval, even after
  the 20-day period of n.º 3 has run (`silencio_nunca_defere`).
* Art. 7 n.º 2 sets no limit to the extension: it is a parameter (extra business days granted).
* Art. 15 n.º 4 does not say when the provisional inscription lapses; read as at the end of the 90-day period of
  n.º 2, since after that day conversion is no longer possible (`apos_90_dias_nunca_provisoria`).
* Art. 21: the category is the periodicity in the register (inductive `Periodicidade`). For a)–c) the cap is "por
  ano" (months of suspension in the calendar year, counting the requested one); for d)–e) the cap is per
  suspension. n.ºs 4–5: months between the last restart of the edition and the new request. A publication whose
  periodicity is longer than annual is not covered by n.º 2 (`superiorAnual`, no cap and no gap rule).
* Art. 36-H/36-L n.º 2: "três meses após a entrada em vigor do presente decreto regulamentar"; the date is not in
  the text of the batch and is a parameter `eif`. Read as a transitional period for entities already active on that
  date; any other entity must register before starting (n.º 1).
* Art. 37: an amount is in the frame when min ≤ amount ≤ max; under n.º 2 (negligence) both limits are halved,
  encoded as min ≤ 2·amount ≤ max to stay in whole cents (`emMoldura`).
* Art. 39 n.º 3: exact shares in units of 10⁻⁵ cent (`scaled`); the text does not say how to round.

## Notes (not findings)
* Art. 37 n.º 1 c) writes "36-º-L" for 36.º-L: typo, no effect.
* The coima frames are contiguous: the maximum of a) is the minimum of b) and the maximum of b) is the minimum of c)
  (`molduras_contiguas`). Under negligence, a tier-c breach (e.g. operating without registration) has a maximum half
  a cent below the maximum for an intentional breach of art. 21 n.ºs 1–2 (`negligencia_c_abaixo_dolo_b`).
* Art. 37 sanctions art. 21 n.ºs 1–3 but not n.ºs 4–5 (the gap before a new suspension), nor art. 7 or 29 n.º 2.
  A breach of n.ºs 4–5 may well be caught as a breach of the periodicity of n.º 1; recorded as a note.
* Art. 39 n.º 1 and n.º 3 name the Instituto da Comunicação Social while n.º 2 and the other articles name the ERC;
  the text of n.ºs 1 and 3 is reproduced as it stands in the DB, without inferring which body now holds those roles.
* Art. 21 n.º 2 e) allows a two-year suspension and n.º 5 then requires three years before the next request: for an
  annual publication at most one suspension in any five-year stretch starting with a suspension
  (`anual_ciclo_minimo`).

## Findings
None.

## Left out
Art. 5-A n.ºs 3–4 (electronic means, iAP data sharing: organisational), art. 39 n.ºs 1–2 (competence), art. 28
(cancellation, outside the batch, only referred to by art. 27), art. 13 (outside the batch, only its tier in art. 37).
-/

namespace Law.Acts.DR_8_1999.P007

open Law Law.Prazos

/-! ## Art. 4 — order and period of registration -/

/-- A presentation entry in the *livro diário*: day and running number.
Source: DR 8/1999 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Inscriptions follow the date and order of presentation. -/
structure Apresentacao where
  dia : Nat
  ordem : Nat
  deriving DecidableEq, Repr

/-- Source: DR 8/1999 [corpo] art. 4 n.º 2 (vigor 1900-01-01). `a` is inscribed before `b`: earlier date, or same
date and earlier order number. -/
def precede (a b : Apresentacao) : Prop := a.dia < b.dia ∨ (a.dia = b.dia ∧ a.ordem < b.ordem)

instance (a b : Apresentacao) : Decidable (precede a b) := by unfold precede; infer_instance

/-- Source: DR 8/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). A registration act may be drawn up only once the
documents on which it is based have been presented. -/
def podeLavrar (documentosApresentados : Bool) : Bool := documentosApresentados

/-- Source: DR 8/1999 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Last day to register: 20 days after the presentation
of all the documents needed (day `docsCompletos`). -/
def prazoRegisto (docsCompletos : Nat) : Nat := docsCompletos + 20

/-- Source: DR 8/1999 [corpo] art. 4 n.ºs 3–4 (vigor 1900-01-01). Whether the request counts as granted on day
`hoje`: only an express decision grants; there is no tacit approval, whatever the elapsed time. -/
def deferido (decisaoExpressa : Option Bool) (_docsCompletos _hoje : Nat) : Bool := decisaoExpressa.getD false

theorem precede_total (a b : Apresentacao) : a = b ∨ precede a b ∨ precede b a := by
  cases a; cases b; simp [precede]; omega

theorem precede_irrefl (a : Apresentacao) : ¬ precede a a := by unfold precede; omega

theorem silencio_nunca_defere (s h : Nat) (_ : prazoRegisto s < h) : deferido none s h = false := rfl

/-! ## Art. 5-A — INPI's answer -/

/-- Source: DR 8/1999 [corpo] art. 5-A n.º 2 (vigor 2022-01-01). Last day for the INPI to answer the ERC: two
business days counted from receipt of the request (`biz` = business-day calendar). -/
def prazoINPI (biz : Nat → Bool) (rececao : Nat) : Nat := addC biz rececao 2

/-! ## Art. 7 — invitation to cure -/

/-- Source: DR 8/1999 [corpo] art. 7 n.ºs 1–2 (vigor 2022-01-01). Last day to cure a deficient request: 10 business
days from the invitation, plus any extension granted at the interested party's request (no limit in the text). -/
def prazoAperfeicoamento (biz : Nat → Bool) (convite prorrogacao : Nat) : Nat :=
  addC biz convite (10 + prorrogacao)

/-- Outcome of a deficient request. -/
inductive Desfecho | prossegue | recusado
  deriving DecidableEq, Repr

/-- Source: DR 8/1999 [corpo] art. 7 n.º 1 (vigor 2022-01-01). The request proceeds if the deficiency is cured by the
deadline; otherwise the registration is refused. -/
def desfecho (biz : Nat → Bool) (convite prorrogacao : Nat) (suprimento : Option Nat) : Desfecho :=
  match suprimento with
  | some d => if d ≤ prazoAperfeicoamento biz convite prorrogacao then .prossegue else .recusado
  | none => .recusado

/-- Source: DR 8/1999 [corpo] art. 7 n.º 3 (vigor 2022-01-01). A request refused under n.º 1 may be renewed at any
time, provided the deficiencies are cured. -/
def podeRenovar (recusadoN1 deficienciasSupridas : Bool) (_dia : Nat) : Bool := recusadoN1 && deficienciasSupridas

theorem extensao_so_alarga (biz : Nat → Bool) (c p : Nat) :
    prazoAperfeicoamento biz c 0 ≤ prazoAperfeicoamento biz c p :=
  addC_mono_k biz c (by omega)

/-- A refusal for not curing in time never closes the door: renewal is open on any later day once cured. -/
theorem recusa_renovavel (biz : Nat → Bool) (c p : Nat) (s : Option Nat) (d : Nat)
    (_ : desfecho biz c p s = .recusado) : podeRenovar true true d = true := rfl

/-! ## Art. 8 — later changes -/

/-- Source: DR 8/1999 [corpo] art. 8 (vigor 2009-02-01). Last day to request the averbamento of a change: 30 days
from the day it occurred; `none` when the change concerns an operator or programme service of art. 5 n.º 2 subject
to prior appreciation by the ERC (the ERC records it ex officio, no duty on the operator). -/
def prazoAverbamento (verificacao : Nat) (apreciacaoPreviaERC : Bool) : Option Nat :=
  if apreciacaoPreviaERC then none else some (verificacao + 30)

/-- Source: DR 8/1999 [corpo] art. 8 (vigor 2009-02-01). Breach of art. 8: the duty applies and the request was not
made by the deadline (as of day `hoje`). -/
def violaArt8 (verificacao : Nat) (apreciacaoPreviaERC : Bool) (pedido : Option Nat) (hoje : Nat) : Bool :=
  match prazoAverbamento verificacao apreciacaoPreviaERC with
  | none => false
  | some p => match pedido with
    | some d => decide (p < d)
    | none => decide (p < hoje)

theorem oficioso_nunca_viola (v : Nat) (p : Option Nat) (h : Nat) : violaArt8 v true p h = false := rfl

/-! ## Art. 15 — provisional and definitive inscriptions -/

inductive Estado | provisoria | definitiva | caducada
  deriving DecidableEq, Repr

/-- Source: DR 8/1999 [corpo] art. 15 n.ºs 1–4 (vigor 1900-01-01). State on day `hoje` of a publication's
inscription: provisional from the start; definitive once the first published copy is presented within 90 days of
the notification of the approval, unless it manifestly disregards the synopsis of art. 18 n.º 1 a); otherwise it
lapses when the 90 days end. -/
def estado (notificacao : Nat) (exemplar : Option Nat) (desrespeitaSinopse : Bool) (hoje : Nat) : Estado :=
  let limite := notificacao + 90
  match exemplar with
  | some d =>
    if d ≤ limite ∧ d ≤ hoje ∧ desrespeitaSinopse = false then .definitiva
    else if limite < hoje then .caducada else .provisoria
  | none => if limite < hoje then .caducada else .provisoria

theorem apos_90_dias_nunca_provisoria (n : Nat) (e : Option Nat) (s : Bool) (h : Nat) (hh : n + 90 < h) :
    estado n e s h ≠ .provisoria := by
  unfold estado; cases e <;> simp only [] <;> (try split) <;> simp_all <;> omega

/-- A copy that manifestly disregards the synopsis never converts the inscription, whenever presented. -/
theorem sinopse_impede_definitiva (n : Nat) (e : Option Nat) (h : Nat) : estado n e true h ≠ .definitiva := by
  unfold estado; cases e <;> simp only [] <;> (try split) <;> simp_all <;> (try split) <;> simp

/-! ## Art. 21 — periodicity and suspension -/

/-- Periodicity in the register (art. 21 n.º 2 a)–e)); `superiorAnual` is outside n.º 2. -/
inductive Periodicidade | diaria | ateMensal | ateTrimestral | ateSemestral | ateAnual | superiorAnual
  deriving DecidableEq, Repr

/-- Source: DR 8/1999 [corpo] art. 21 n.º 2 (vigor 2022-01-01). Maximum suspension in months: a) 2, b) 4, c) 6 per
year; d) 12, e) 24; `none` outside n.º 2. -/
def tetoSuspensao : Periodicidade → Option Nat
  | .diaria => some 2 | .ateMensal => some 4 | .ateTrimestral => some 6
  | .ateSemestral => some 12 | .ateAnual => some 24 | .superiorAnual => none

/-- Source: DR 8/1999 [corpo] art. 21 n.º 2 (vigor 2022-01-01). Whether the cap is per calendar year (a)–c)). -/
def tetoPorAno : Periodicidade → Bool
  | .diaria | .ateMensal | .ateTrimestral => true
  | _ => false

/-- Source: DR 8/1999 [corpo] art. 21 n.ºs 4–5 (vigor 2022-01-01). Minimum months between the restart of the
edition and a new suspension request: one year for a)–c), three years for d)–e). -/
def intervaloMinimo : Periodicidade → Option Nat
  | .diaria | .ateMensal | .ateTrimestral => some 12
  | .ateSemestral | .ateAnual => some 36
  | .superiorAnual => none

/-- A suspension request. `jaSuspensoNoAno`: months already suspended in the calendar year (used for a)–c));
`desdeReinicio`: months since the last restart, `none` if never suspended before. -/
structure PedidoSuspensao where
  p : Periodicidade
  meses : Nat
  jaSuspensoNoAno : Nat
  desdeReinicio : Option Nat

/-- Source: DR 8/1999 [corpo] art. 21 n.ºs 2, 4, 5 (vigor 2022-01-01). The request respects the cap of n.º 2 and the
gap of n.ºs 4–5. -/
def suspensaoPermitida (r : PedidoSuspensao) : Bool :=
  let tetoOk := match tetoSuspensao r.p with
    | none => true
    | some t => decide ((if tetoPorAno r.p then r.jaSuspensoNoAno + r.meses else r.meses) ≤ t)
  let gapOk := match intervaloMinimo r.p, r.desdeReinicio with
    | some g, some k => decide (g ≤ k)
    | _, _ => true
  tetoOk && gapOk

/-- Source: DR 8/1999 [corpo] art. 21 n.º 3 (vigor 2022-01-01). Suspension and restart must be communicated to the
ERC (and recorded); breach when either was not communicated. -/
def violaArt21n3 (suspensaoComunicada reinicioComunicado : Bool) : Bool :=
  !suspensaoComunicada || !reinicioComunicado

/-- Rank along n.º 2 (longer periodicity = higher rank). -/
def rank : Periodicidade → Nat
  | .diaria => 0 | .ateMensal => 1 | .ateTrimestral => 2 | .ateSemestral => 3 | .ateAnual => 4 | .superiorAnual => 5

/-- The caps grow with the periodicity across n.º 2 a)–e). -/
theorem teto_monotono (p q : Periodicidade) (t u : Nat) (hp : tetoSuspensao p = some t)
    (hq : tetoSuspensao q = some u) (h : rank p ≤ rank q) : t ≤ u := by
  cases p <;> cases q <;> simp [tetoSuspensao, rank] at * <;> omega

/-- For an annual publication a suspension (≤ 24 months) plus the 36-month gap gives a cycle of at least 5 years. -/
theorem anual_ciclo_minimo (m : Nat) (h : suspensaoPermitida ⟨.ateAnual, m, 0, none⟩ = true) :
    m ≤ 24 ∧ intervaloMinimo .ateAnual = some 36 := by
  simp [suspensaoPermitida, tetoSuspensao, tetoPorAno] at h; exact ⟨h, rfl⟩

/-- Periodicity longer than annual: n.º 2 sets no cap, so any suspension length passes. -/
theorem superior_anual_sem_teto (m j : Nat) (k : Option Nat) :
    suspensaoPermitida ⟨.superiorAnual, m, j, k⟩ = true := by
  cases k <;> rfl

/-! ## Art. 27 — news agencies -/

/-- Source: DR 8/1999 [corpo] art. 27 (vigor 2009-02-01). Last day to communicate the start of activity: six months
after the inscription. -/
def prazoComunicacaoInicio (inscricao : Date) : Date := addMonths inscricao 6

/-- Source: DR 8/1999 [corpo] art. 27 (vigor 2009-02-01). A news agency may start activity only after registering. -/
def inicioLicito (registo : Option Date) (inicio : Date) : Bool :=
  match registo with
  | some r => decide (r ≤ inicio)
  | none => false

/-- Source: DR 8/1999 [corpo] art. 27 (vigor 2009-02-01). Ground for cancellation (under art. 28) on day `hoje`: the
start was not communicated by the six-month deadline. -/
def fundamentoCancelamento (inscricao : Date) (comunicacao : Option Date) (hoje : Date) : Bool :=
  let p := prazoComunicacaoInicio inscricao
  match comunicacao with
  | some c => decide (p < c)
  | none => decide (p < hoje)

/-- Six months from 31 August end on the last day of February (CC 279 c)). -/
theorem prazo27_fim_fevereiro : prazoComunicacaoInicio ⟨2025, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 29 — radio operators -/

/-- Source: DR 8/1999 [corpo] art. 29 n.º 2 (vigor 2009-02-01). Last day for a radio operator to deliver the
documents requested (once) by the ERC: 10 business days from the request. -/
def prazoDocumentosRadio (biz : Nat → Bool) (pedido : Nat) : Nat := addC biz pedido 10

/-! ## Art. 36-D, 36-H, 36-L — Internet services, on-demand services, video-sharing platforms -/

/-- Source: DR 8/1999 [corpo] art. 36-D (vigor 2022-01-01). Last day to register an Internet-only radio or television
programme service: 60 days after the start of emission. -/
def prazoRegistoInternet (inicioEmissao : Nat) : Nat := inicioEmissao + 60

/-- Source: DR 8/1999 [corpo] art. 36-H n.ºs 1–2 (vigor 2022-01-01). Compliance of an on-demand audiovisual
service: registration before starting, or, for an entity already active at the entry into force `eif`, within three
months of it. -/
def conforme36H (eif inicio : Date) (registo : Option Date) : Bool :=
  match registo with
  | none => false
  | some r => if inicio < eif then decide (r ≤ addMonths eif 3) else decide (r ≤ inicio)

/-- Source: DR 8/1999 [corpo] art. 36-L n.ºs 1–2 (vigor 2022-01-01). Same rule for video-sharing platform providers. -/
def conforme36L (eif inicio : Date) (registo : Option Date) : Bool := conforme36H eif inicio registo

theorem novo_operador_regista_antes (eif i r : Date) (h : ¬ i < eif) :
    conforme36H eif i (some r) = decide (r ≤ i) := by simp [conforme36H, h]

/-! ## Art. 37 — coimas -/

/-- Breaches listed in art. 37 n.º 1. -/
inductive Infracao
  | art8 | art21n3 | art21n1 | art21n2 | art13 | art27 | art36D | art36Hn1 | art36Hn2 | art36Ln1 | art36Ln2
  deriving DecidableEq, Repr

/-- Source: DR 8/1999 [corpo] art. 37 n.º 1 a)–c) (vigor 2022-01-01). Frame (min, max) in cents: a) 249,39–498,79 €
(art. 8, 21 n.º 3); b) 498,79–2493,99 € (21 n.ºs 1–2); c) 2493,99–4987,97 € (13, 27, 36-D, 36-H n.ºs 1–2,
36-L n.ºs 1–2). -/
def moldura : Infracao → Cents × Cents
  | .art8 | .art21n3 => (24939, 49879)
  | .art21n1 | .art21n2 => (49879, 249399)
  | _ => (249399, 498797)

/-- Source: DR 8/1999 [corpo] art. 37 n.ºs 1–2 (vigor 2022-01-01). `coima` is within the frame; under negligence the
minimum and maximum are halved (encoded as min ≤ 2·coima ≤ max). -/
def emMoldura (i : Infracao) (negligente : Bool) (coima : Cents) : Bool :=
  let (lo, hi) := moldura i
  let x := if negligente then 2 * coima else coima
  decide (lo ≤ x ∧ x ≤ hi)

theorem molduras_contiguas :
    (moldura .art8).2 = (moldura .art21n1).1 ∧ (moldura .art21n1).2 = (moldura .art27).1 := by decide

/-- Negligent tier c (e.g. starting activity without registration) caps strictly below intentional tier b
(breach of the periodicity): 2·coima ≤ 498797 forces coima ≤ 249398 < 249399. -/
theorem negligencia_c_abaixo_dolo_b (c : Cents) (h : emMoldura .art27 true c = true) :
    c < (moldura .art21n1).2 := by
  simp only [emMoldura, moldura, Cents] at h ⊢; simp at h; omega

/-- Every intentional amount in a lower tier is at most every amount in a higher tier. -/
theorem escalonamento (x y : Cents) (hx : emMoldura .art8 false x = true) (hy : emMoldura .art21n1 false y = true) :
    x ≤ y := by
  simp only [emMoldura, moldura, Cents] at hx hy; simp at hx hy; exact Int.le_trans hx.2 hy.1

/-! ## Art. 39 — revenue -/

/-- Source: DR 8/1999 [corpo] art. 39 n.º 3 (vigor 2009-02-01). Shares of coima revenue (units of 10⁻⁵ cent): 60 %
to the State, 40 % to the Instituto da Comunicação Social. -/
def receitaEstado (c : Cents) : Int := scaled c 60000
def receitaICS (c : Cents) : Int := scaled c 40000

theorem receita_integral (c : Cents) : receitaEstado c + receitaICS c = scaled c 100000 := by
  unfold receitaEstado receitaICS scaled; omega

end Law.Acts.DR_8_1999.P007
