import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Portaria 229/2016 (PDR 2020, regadio: aproveitamentos hidroagrícolas), batch 007

## Articles formalized
* Chapter II (aproveitamentos hidroagrícolas): art. 4 (beneficiários: ≥ 10 owners, ≥ 100 ha contiguous, exception
  with prior favourable opinion of the ANR, mandatory partnership for Groups II and III), art. 6 (eligibility of
  operations, n.ºs 1-5), art. 9 (obligations, 5-year retention, 50 % effective water saving, studies-only subset,
  extension of the start deadline), art. 10 (non-repayable grant, up to 100 % / 70 %).
* Chapter III: art. 18 (obligations, 50 % effective water saving), art. 19 (up to 100 %).
* Chapter IV: art. 22 (analysis: 20 / 45 / 60 working days, non-approval for missing documents, CIC homologation
  above 25 M€), art. 23 (30 working days for the termo de aceitação, caducidade), art. 24 (6 / 36 months to start /
  finish), art. 25 (payment claims: advance ≤ 50 % with 100 % guarantee, advance against invoice regularised in 45
  working days else repaid in 30, last instalment ≥ 5 % for private beneficiaries, last claim within 90 days),
  art. 29 (reductions and exclusions, n.ºs 3-5 and 7).
* Nothing is triaged.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`); percentages are compared exactly by cross-multiplication.
  Areas are in square metres (100 ha = 1 000 000 m²).
* Judgment and acts of authorities ("parecer favorável", "devidamente justificados", "motivo justificado",
  "autorização") are `Bool` inputs. Working-day counts (arts. 22, 23, 25 n.ºs 6-7) are naturals counted by the
  caller from the stated trigger; art. 23 states no trigger (read: the notification of the decision).
* Month periods (art. 9 c), h), art. 24) use `Law.Prazos.addMonths` (CC 279 c)); five years = 60 months. Art. 9
  counts from the "data de aceitação da concessão do apoio", art. 24 from the "submissão autenticada do termo de
  aceitação"; by art. 23 n.º 1 acceptance is that submission, so both are the same date here.
* Art. 25 n.º 9: "90 dias" (not "úteis") are calendar days from the conclusion.
* The last days of arts. 9 n.º 1 m), 24 and 25 n.ºs 9-10, dates fixed by extension included, pass
  from a Sunday or holiday to the next working day (CC 279 e), `Law.Prazos.passaFim`). Other
  reading: periods of the administrative procedure, where a Saturday also moves the end (CPA art.
  87.º f)); not encoded. The retention of art. 9 c), h) and the five years of art. 9 n.º 2 do not
  pass. The calendar has the national holidays; the regional and municipal ones are not in it.
* Art. 6 n.º 4 disapplies "o disposto no número anterior", i.e. the whole of n.º 3, including the
  environmental-impact test of n.º 3 b), although n.º 3 a) alone carries "sem prejuízo do disposto no n.º 4"
  (`n4_dispensa_teste_impacto`). The impact assessment and licensing regimes still apply through n.º 1 b); kept
  as a note. Art. 6 n.º 5 substitutes only n.º 3 a): reading R1 (default, `elegivel6`) keeps n.º 3 b); reading R2
  (n.º 5 as a self-standing route) drops it; they differ exactly on operations with significant negative impact
  (`n5_leituras_diferem`).
* Art. 6 n.º 1 d): water meters "sem prejuízo" of art. 9 n.º 1 k) are satisfied when the meters are part of the
  investment, even if installed only by physical conclusion.
* Art. 9 n.º 3 (studies-only) lists a), c) to g) and i): l) and m), added later, are not among them, so the
  revocation ground of art. 29 n.º 7 cannot reach a studies-only operation (`estudos_sem_revogacao29n7`); k) is
  also excluded, consistently with art. 6 n.º 2 a) "quando aplicáveis".
* Art. 10 n.º 2 70 % case and art. 4 n.º 2: an exclusive initiative of the art. 4 n.º 1 a) persons is admissible only
  for works outside Groups II and III (`apoio70_fora_grupos_II_III`).

## Findings
* `art18_sem_base` (depends on the reading): art. 18 n.º 2 imposes a 50 % effective saving on
  Chapter III investments "que originem um aumento líquido de área regada", measured «relativamente
  à poupança potencial de água referida na alínea a) do n.º 5 do artigo 6.º». That potential saving
  exists only for operations that went through art. 6 n.º 5 a) (applied by art. 15 n.º 2). If the
  duty binds every investment with a net increase, one that met art. 6 n.º 3 a) or n.º 4 has the
  duty and no potential saving to measure it against. If the reference to art. 6 n.º 5 a) limits the
  duty to the operations that used it, the baseline always exists and the defect disappears; art. 9
  n.º 2 (Chapter II) says so expressly, with "operações previstas na alínea a) do n.º 5 do artigo
  6.º". `cumpreReducao18` encodes the first reading.

## Left out
Art. 9 n.º 1 / 18 n.º 1 obligations are flags (their content is judgment or other law); art. 22 n.ºs 1, 5, 6, 8
(procedure, CPA hearing, homologation by the minister) beyond flags; art. 24 n.º 1 and art. 25 n.ºs 1-3 (forms and
means of proof) beyond the payment-means test; art. 29 n.ºs 1, 2 (EU regulations and annex III, not in this batch)
and n.º 6 (recovery under other acts).
-/

namespace Law.Acts.Portaria_229_2016.P007

open Law
open Law.Prazos (passaFim)

/-- `a ≤ r % of b`, exact (r in milli-percent). -/
def leqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≤ b * r)

/-! ## Art. 4: beneficiaries -/

inductive Beneficiario
  /-- n.º 1 a): farmers / owners of rustic plots, associated -/
  | agricultoresAssociados
  /-- n.º 1 b): central public administration -/
  | adminCentral
  /-- n.º 1 b): local public administration -/
  | adminLocal
  /-- n.º 1 c): other entities designing / building / operating hydro-agricultural schemes -/
  | outraEntidade
  deriving DecidableEq, Repr

/-- Groups of hydro-agricultural works (art. 4 n.º 2 names Groups II and III). -/
inductive Grupo | I | II | III | IV
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2016 [decreto] art. 4 n.º 1 a), n.º 3 (vigor 1900-01-01). The associated owners of
n.º 1 a) qualify when they are ≥ 10, with ≥ 100 ha (1 000 000 m²) of contiguous area in the zone, associated in a
legal form aimed at managing the infrastructure; failing the number or area, exceptionally with a prior favourable
opinion of the Autoridade Nacional do Regadio on economic sustainability. -/
def associadosElegiveis (numero : Nat) (areaContiguaM2 : Nat) (formaJuridicaGestao parecerANR : Bool) : Bool :=
  formaJuridicaGestao && ((decide (10 ≤ numero) && decide (1000000 ≤ areaContiguaM2)) || parecerANR)

/-- Source: Portaria 229/2016 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The n.º 1 a) persons must apply in
partnership with central public administration for works of Groups II and III. -/
def candidaturaAdmissivel4 (grupo : Grupo) (temAgricultores parceriaAdminCentral : Bool) : Bool :=
  !temAgricultores || !(grupo == .II || grupo == .III) || parceriaAdminCentral

/-- Below the thresholds, eligibility turns entirely on the ANR opinion. -/
theorem art4_excecao_so_com_parecer (n a : Nat) (h : n < 10 ∨ a < 1000000) (p : Bool) :
    associadosElegiveis n a true p = p := by
  cases p <;> simp [associadosElegiveis] <;> omega

/-! ## Art. 6: eligibility of operations -/

/-- Quantitative state of the water body (n.º 3 a)). `none` = not classified. -/
inductive Estado | inferiorBom | bomOuSuperior
  deriving DecidableEq, Repr

structure Operacao6 where
  /-- n.º 1 a): investment plan approved by the ANR (or the minister, for DGADR applications) -/
  planoAprovado : Bool
  /-- n.º 1 b): legal requirements, incl. water-use licensing -/
  licenciamento : Bool
  /-- n.º 1 c): PGRH notified to the Commission for the whole area -/
  pgrh : Bool
  /-- n.º 1 d): water meters part of the investment (may be installed by conclusion, art. 9 n.º 1 k)) -/
  contadores : Bool
  /-- n.º 3 a): quantitative state of the affected water body -/
  estado : Option Estado
  /-- n.º 3 b): significant negative environmental impact -/
  impactoNegativoSignificativo : Bool
  /-- n.º 4: decrease of irrigable area in the 5 years before plan approval, and net increase from the operation -/
  diminuicaoAreaM2 : Nat
  aumentoLiquidoAreaM2 : Nat
  /-- n.º 5 a): investment in an existing scheme related to the new area, with ex-ante potential saving (m-%) -/
  investimentoExistente : Bool
  poupancaPotencial : Option Rate
  /-- n.º 5 b): new area supplied by an existing reservoir, approval date, and conditions i)-iii) -/
  albufeiraExistente : Bool
  dataAprovacaoAlbufeira : Date
  identificadaPGRH : Bool
  limitesEmVigor2013 : Bool
  semExcederLimites2013 : Bool

/-- Source: Portaria 229/2016 [decreto] art. 6 n.º 1 a)-d) (vigor 1900-01-01). Base conditions of n.º 1. -/
def base6 (o : Operacao6) : Bool := o.planoAprovado && o.licenciamento && o.pgrh && o.contadores

/-- Source: Portaria 229/2016 [decreto] art. 6 n.º 4 (vigor 1900-01-01). N.º 3 does not apply when the decrease of
irrigable area in the 5 previous years is ≥ the net increase from the operation. -/
def n4Dispensa (o : Operacao6) : Bool := decide (o.aumentoLiquidoAreaM2 ≤ o.diminuicaoAreaM2)

/-- Source: Portaria 229/2016 [decreto] art. 6 n.º 3 a) (vigor 1900-01-01). State not classified below «Bom». -/
def n3a (o : Operacao6) : Bool := o.estado == some .bomOuSuperior

/-- Source: Portaria 229/2016 [decreto] art. 6 n.º 5 a), b) i)-iii) (vigor 1900-01-01). Alternative routes when n.º 3
a) fails or the state is not classified: a) investment in an existing scheme with ≥ 5 % ex-ante potential saving;
b) new area from a reservoir approved before 31 Oct 2013 with i)-iii). -/
def n5 (o : Operacao6) : Bool :=
  (o.investimentoExistente && (match o.poupancaPotencial with | some p => decide (5000 ≤ p) | none => false)) ||
  (o.albufeiraExistente && decide (o.dataAprovacaoAlbufeira < ⟨2013, 10, 31⟩) &&
    o.identificadaPGRH && o.limitesEmVigor2013 && o.semExcederLimites2013)

/-- Source: Portaria 229/2016 [decreto] art. 6 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). Reading R1: n.º 5 replaces only
n.º 3 a); n.º 3 b) still applies; n.º 4 disapplies the whole n.º 3. -/
def elegivel6 (o : Operacao6) : Bool :=
  base6 o && (n4Dispensa o || ((n3a o || n5 o) && !o.impactoNegativoSignificativo))

/-- Reading R2 of n.º 5: a self-standing route ("a operação é elegível desde que"), without n.º 3 b). -/
def elegivel6R2 (o : Operacao6) : Bool :=
  base6 o && (n4Dispensa o || (n3a o && !o.impactoNegativoSignificativo) || n5 o)

/-- Source: Portaria 229/2016 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Studies-only operations: n.º 1 conditions
when applicable, and a prior favourable ANR opinion when applicable. -/
def elegivelEstudos (condicoesAplicaveisN1 parecerANRAplicavel parecerANR : Bool) : Bool :=
  condicoesAplicaveisN1 && (!parecerANRAplicavel || parecerANR)

/-- N.º 4 (literal): an operation with significant negative impact is eligible when the area is compensated. -/
theorem n4_dispensa_teste_impacto (o : Operacao6) (hb : base6 o = true) (h4 : n4Dispensa o = true) :
    elegivel6 o = true := by
  simp [elegivel6, hb, h4]

/-- The two readings of n.º 5 differ exactly on operations relying on n.º 5 with significant negative impact. -/
theorem n5_leituras_diferem (o : Operacao6) :
    elegivel6 o ≠ elegivel6R2 o ↔
      (base6 o = true ∧ n4Dispensa o = false ∧ n5 o = true ∧ o.impactoNegativoSignificativo = true) := by
  unfold elegivel6 elegivel6R2
  cases base6 o <;> cases n4Dispensa o <;> cases n3a o <;> cases n5 o <;>
    cases o.impactoNegativoSignificativo <;> simp

/-! ## Arts. 9 and 18: obligations -/

/-- The obligations of art. 9 n.º 1 a)-m) (art. 18 n.º 1 has a)-k)). -/
inductive Obrigacao | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2016 [decreto] art. 9 n.º 1, n.º 3 (vigor 2018-11-27). All of a)-m) apply; a studies-only
application (art. 6 n.º 2) is bound only by a), c) to g) and i). -/
def aplicavel9 (soEstudos : Bool) : Obrigacao → Bool
  | .a | .c | .d | .e | .f | .g | .i => true
  | _ => !soEstudos

/-- Source: Portaria 229/2016 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Chapter III: a)-k) apply. -/
def aplicavel18 : Obrigacao → Bool
  | .l | .m => false
  | _ => true

/-- Source: Portaria 229/2016 [decreto] art. 9 n.º 1 c), h) (vigor 2018-11-27); same in art. 18 n.º 1 c), h)
(vigor 1900-01-01). End of the period to keep the activity and not lease/sell the co-financed assets: five years
from acceptance, or the conclusion of the operation if later. -/
def fimRetencao (aceitacao conclusao : Date) : Date :=
  let cinco := Law.Prazos.addMonths aceitacao 60
  if cinco < conclusao then conclusao else cinco

/-- Source: Portaria 229/2016 [decreto] art. 9 n.º 1 h) (vigor 2018-11-27); art. 18 n.º 1 h) (vigor 1900-01-01).
Breach: lease or sale of co-financed assets on date `t` within the retention period without prior authorisation. -/
def violacaoH (aceitacao conclusao t : Date) (locadoOuAlienado autorizacao : Bool) : Bool :=
  locadoOuAlienado && !autorizacao && decide (t ≤ fimRetencao aceitacao conclusao)

/-- Source: Portaria 229/2016 [decreto] art. 9 n.º 1 m), n.º 4 (vigor 2018-11-27). Start of execution proved by a
payment claim (not an advance) within the deadline (art. 24 n.º 2), possibly extended by the gestor. -/
def inicioComprovado (pedidoPagamentoNaoAdiantamento : Option Date) (prazo : Date)
    (prorrogado : Option Date) : Bool :=
  match pedidoPagamentoNaoAdiantamento with
  | none => false
  | some d => decide (d ≤ passaFim (prorrogado.getD prazo))

/-- Source: Portaria 229/2016 [decreto] art. 9 n.º 2 (vigor 2018-11-27). For art. 6 n.º 5 a) operations, the
effective reduction of consumption, verified within 5 years of physical conclusion, must be ≥ 50 % of the ex-ante
potential saving (both in milli-percent of consumption). -/
def cumpreReducao9 (poupancaPotencial reducaoEfetiva : Rate) (anosDesdeConclusao : Nat) : Bool :=
  decide (anosDesdeConclusao ≤ 5) && decide (poupancaPotencial ≤ 2 * reducaoEfetiva)

/-- Source: Portaria 229/2016 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Chapter III, read as
binding any investment with a net increase of irrigated area, against the potential saving of art. 6
n.º 5 a), which exists only if that route was used (`none` otherwise). Returns `none` when the duty
applies with no baseline. -/
def cumpreReducao18 (aumentoLiquido : Bool) (poupancaPotencial : Option Rate) (reducaoEfetiva : Rate)
    (anosDesdeConclusao : Nat) : Option Bool :=
  if !aumentoLiquido then some true
  else poupancaPotencial.map (fun p => cumpreReducao9 p reducaoEfetiva anosDesdeConclusao)

/-- Days in a month are at most 31. -/
theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- 48 months after any date fall strictly before 60 months after it. -/
theorem addMonths_48_lt_60 (t : Date) :
    Law.Prazos.addMonths t 48 < Law.Prazos.addMonths t 60 := by
  show (Law.Prazos.addMonths t 48).key < (Law.Prazos.addMonths t 60).key
  simp only [Law.Prazos.addMonths, Date.key]
  have h1 := Nat.min_le_right t.d
    (Date.daysInMonth (t.y + (t.m - 1 + 48) / 12) ((t.m - 1 + 48) % 12 + 1))
  have h2 := dim_le (t.y + (t.m - 1 + 48) / 12) ((t.m - 1 + 48) % 12 + 1)
  omega

/-- Art. 9 c)/h) with art. 24 n.º 2: without an extension of the 36-month execution period, the "se
esta ultrapassar os cinco anos" branch is unreachable: retention ends 60 months after acceptance.
The bound of 48 months leaves room for the end of the 36 to pass from a Sunday or holiday. -/
theorem retencao_sem_prorrogacao (aceitacao conclusao : Date)
    (h : conclusao ≤ Law.Prazos.addMonths aceitacao 48) :
    fimRetencao aceitacao conclusao = Law.Prazos.addMonths aceitacao 60 := by
  have h2 : (Law.Prazos.addMonths aceitacao 48).key < (Law.Prazos.addMonths aceitacao 60).key :=
    addMonths_48_lt_60 aceitacao
  have h1 : conclusao.key ≤ (Law.Prazos.addMonths aceitacao 48).key := h
  unfold fimRetencao
  have hn : ¬ (Law.Prazos.addMonths aceitacao 60 < conclusao) := by
    show ¬ ((Law.Prazos.addMonths aceitacao 60).key < conclusao.key)
    omega
  simp [hn]

/-- Art. 9 n.º 2 with art. 6 n.º 5 a): the effective reduction must be at least 2,5 % of consumption. -/
theorem reducao_efetiva_min (p r : Rate) (n : Nat) (hp : 5000 ≤ p) (h : cumpreReducao9 p r n = true) :
    2500 ≤ r := by
  simp [cumpreReducao9] at h; unfold Rate at *; omega

/-- FINDING (art. 18 n.º 2; depends on the reading): if the duty binds every net-increase operation,
one that did not use art. 6 n.º 5 a) has the duty but no baseline, while under art. 9 n.º 2 the same
operation would have no duty. If the duty only binds the operations that used that route, there is
no such case. -/
theorem art18_sem_base (r : Rate) (n : Nat) : cumpreReducao18 true none r n = none := rfl

/-- Studies-only operations are not bound by k) (meters) nor by m), so the revocation ground of art. 29 n.º 7 never
applies to them. -/
theorem estudos_sem_contadores : aplicavel9 true .k = false ∧ aplicavel9 true .m = false := ⟨rfl, rfl⟩

/-! ## Arts. 10 and 19: form and level of support -/

/-- Source: Portaria 229/2016 [decreto] art. 10 n.ºs 1, 2 (vigor 2020-03-12). Non-repayable grant up to 100 % of
eligible investment, or up to 70 % for projects of exclusive initiative of the art. 4 n.º 1 a) persons. -/
def taxaMax10 (iniciativaExclusivaAgricultores : Bool) : Rate :=
  if iniciativaExclusivaAgricultores then 70000 else 100000

/-- Source: Portaria 229/2016 [decreto] art. 10 n.º 2 (vigor 2020-03-12). -/
def apoioAdmissivel10 (apoio investimentoElegivel : Cents) (iniciativaExclusivaAgricultores : Bool) : Bool :=
  decide (0 ≤ apoio) && leqPct apoio investimentoElegivel (taxaMax10 iniciativaExclusivaAgricultores)

/-- Source: Portaria 229/2016 [decreto] art. 19 n.ºs 1, 2 (vigor 1900-01-01). Chapter III: non-repayable grant up
to 100 % of eligible investment. -/
def apoioAdmissivel19 (apoio investimentoElegivel : Cents) : Bool :=
  decide (0 ≤ apoio) && leqPct apoio investimentoElegivel 100000

/-- Art. 10 n.º 2 with art. 4 n.º 2: an exclusive initiative of the n.º 1 a) persons (no central-administration
partner) is admissible only outside Groups II and III, so the 70 % cap only arises there. -/
theorem apoio70_fora_grupos_II_III (g : Grupo) (h : candidaturaAdmissivel4 g true false = true) :
    g ≠ .II ∧ g ≠ .III := by
  cases g <;> simp_all [candidaturaAdmissivel4] <;> decide

/-! ## Art. 22: analysis and decision -/

/-- Source: Portaria 229/2016 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Missing requested documents or no reply
is a ground for non-approval. -/
def fundamentoNaoAprovacao (documentosSolicitados entregues : Bool) : Bool := documentosSolicitados && !entregues

/-- Source: Portaria 229/2016 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Specialised opinions within 20 working
days of the request. -/
def parecerEspecializadoNoPrazo (diasUteis : Nat) : Bool := decide (diasUteis ≤ 20)

/-- Source: Portaria 229/2016 [decreto] art. 22 n.º 4 (vigor 1900-01-01). The management authority's opinion within
45 working days from the closing date for applications. -/
def parecerAGNoPrazo (diasUteisDesdeDataLimite : Nat) : Bool := decide (diasUteisDesdeDataLimite ≤ 45)

/-- Source: Portaria 229/2016 [decreto] art. 22 n.º 7 (vigor 1900-01-01). Decision by the gestor within 60 working
days from the closing date, after hearing the comissão de gestão. -/
def decisaoNoPrazo (diasUteisDesdeDataLimite : Nat) : Bool := decide (diasUteisDesdeDataLimite ≤ 60)

/-- Source: Portaria 229/2016 [decreto] art. 22 n.º 9 (vigor 1900-01-01). Approval drafts for operations with total
eligible cost above 25 M€ need CIC Portugal 2020 homologation. -/
def homologacaoCIC (custoTotalElegivel : Cents) : Bool := decide (2500000000 < custoTotalElegivel)

/-! ## Arts. 23 and 24: acceptance and execution -/

/-- Source: Portaria 229/2016 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The approval lapses if the termo de
aceitação is not submitted within 30 working days, unless a justified reason not attributable to the beneficiary is
accepted by the management authority. -/
def caducaAprovacao (submissao : Option Nat) (motivoJustificadoAceite : Bool) : Bool :=
  !motivoJustificadoAceite && (match submissao with | none => true | some k => decide (30 < k))

/-- Source: Portaria 229/2016 [decreto] art. 24 n.ºs 2, 3 (vigor 2018-07-12). Latest start and
conclusion: 6 and 36 months from the authenticated submission of the termo de aceitação, unless
extended by the gestor. -/
def prazoInicio (aceitacao : Date) (prorrogacao : Option Date) : Date :=
  passaFim (prorrogacao.getD (Law.Prazos.addMonths aceitacao 6))
def prazoConclusao (aceitacao : Date) (prorrogacao : Option Date) : Date :=
  passaFim (prorrogacao.getD (Law.Prazos.addMonths aceitacao 36))

/-- Six months from 1 June 2026 end on the holiday of 1 December. -/
example : prazoInicio ⟨2026, 6, 1⟩ none = ⟨2026, 12, 2⟩ := by decide +kernel

/-! ## Art. 25: payment claims -/

/-- Source: Portaria 229/2016 [decreto] art. 25 n.º 3 (vigor 2025-05-27). Only expenses paid by bank transfer, direct
debit or cheque, proved by bank statement. -/
inductive Meio | transferencia | debitoEmConta | cheque | numerario | outro
  deriving DecidableEq, Repr
def despesaAceite (m : Meio) (extratoBancario : Bool) : Bool :=
  extratoBancario && (m == .transferencia || m == .debitoEmConta || m == .cheque)

/-- Source: Portaria 229/2016 [decreto] art. 25 n.º 4 (vigor 2025-05-27). Advance on the investment: at most 50 % of
the approved public expenditure, against a guarantee of 100 % of the advance in favour of IFAP. -/
def adiantamentoAdmissivel (adiantamento despesaPublicaAprovada garantia : Cents) : Bool :=
  decide (0 ≤ adiantamento) && leqPct adiantamento despesaPublicaAprovada 50000 && decide (adiantamento ≤ garantia)

/-- Outcome of an advance against invoice (art. 25 n.ºs 5-7). -/
inductive EstadoAdiantamento | regularizado | reposto | incumprimento
  deriving DecidableEq, Repr

/-- Source: Portaria 229/2016 [decreto] art. 25 n.ºs 6, 7 (vigor 2025-05-27). Regularised by proof of full payment
within 45 working days of receipt; otherwise repaid within 30 working days (counted from the end of the 45), with
default interest from the payment date. `regularizacao` / `reposicao` are working-day counts, `none` = never. -/
def adiantamentoFatura (regularizacao reposicao : Option Nat) : EstadoAdiantamento :=
  if (regularizacao.map (fun k => decide (k ≤ 45))).getD false = true then .regularizado
  else match reposicao with
    | some r => if r ≤ 30 then .reposto else .incumprimento
    | none => .incumprimento

/-- Source: Portaria 229/2016 [decreto] art. 25 n.º 7 (vigor 2025-05-27). Default interest runs whenever the advance
was not regularised in time, from the payment date. -/
def vencemJuros (e : EstadoAdiantamento) : Bool := e != .regularizado

/-- Source: Portaria 229/2016 [decreto] art. 25 n.º 8 (vigor 2025-05-27). For private beneficiaries the last
instalment is at least 5 % of the total eligible expenditure. -/
def ultimaPrestacaoValida (privado : Bool) (ultima despesaTotalElegivel : Cents) : Bool :=
  !privado || decide (despesaTotalElegivel * 5000 ≤ ultima * 100000)

/-- Source: Portaria 229/2016 [decreto] art. 25 n.ºs 9, 10 (vigor 2025-05-27). The last claim within
90 days of the conclusion, under penalty of rejection, unless IFAP authorised an extension (new
limit in days). -/
def ultimoPedidoIndeferido (conclusao submissao : Date) (prorrogacao : Option Nat) : Bool :=
  decide (passaFim (conclusao.addDays (prorrogacao.getD 90)) < submissao)

/-- The 90th day after 2 September 2026 is the holiday of 1 December. -/
example : ultimoPedidoIndeferido ⟨2026, 9, 2⟩ ⟨2026, 12, 2⟩ none = false ∧
    ultimoPedidoIndeferido ⟨2026, 9, 2⟩ ⟨2026, 12, 3⟩ none = true := by
  decide +kernel

/-! ## Art. 29: reductions and exclusions -/

/-- Source: Portaria 229/2016 [decreto] art. 29 n.ºs 3, 4 (vigor 2018-11-27). Breach of eligibility criteria may
ground the return of all support; omitted or false information on selection criteria entails exclusion or annulment
and the return of all support. Returns (may require full return, full return required). -/
def devolucaoTotal (incumpreElegibilidade falsasInformacoes : Bool) : Bool × Bool :=
  (incumpreElegibilidade || falsasInformacoes, falsasInformacoes)

/-- Source: Portaria 229/2016 [decreto] art. 29 n.º 5 (vigor 2018-11-27). Breach at the last payment claim of a
mandatory selection criterion reduces payments made or due by 25 % (incl. loss of the related increase). Exact amount
in 10^-5 cent. -/
def pagamentoAposReducao (pagamentos : Cents) (incumpreCriterioObrigatorio : Bool) : Int :=
  if incumpreCriterioObrigatorio then scaled pagamentos 75000 else scaled pagamentos 100000

/-- Source: Portaria 229/2016 [decreto] art. 29 n.º 7 (vigor 2018-11-27). Not proving the start of execution under
art. 9 n.º 1 m) (or the extension of n.º 4) may ground revocation; only where m) applies. -/
def fundamentoRevogacao (soEstudos : Bool) (comprovado : Bool) : Bool :=
  aplicavel9 soEstudos .m && !comprovado

theorem estudos_sem_revogacao29n7 (c : Bool) : fundamentoRevogacao true c = false := rfl

end Law.Acts.Portaria_229_2016.P007
