import Law.Common

/-!
# DL 270/2001 — Quarries (regime jurídico da pesquisa e exploração de massas minerais), batch 013

## Articles formalized (all [decreto])
* art. 2    — f) competent entity for the PARP (ICNB in classified areas, CCDR otherwise); v) excavation depth.
* art. 9    — prior location opinion: requirement, AIA exception, issuer, 30-day tacit approval, 2-year lapse.
* art. 10   — research licence: applicant standing, 1-year term, single equal extension asked 30 days ahead,
  no sale of extracted substances, exclusive standing of the research-licence holder (n.º 6).
* art. 10-A — quarry classes 1–4.
* art. 13   — minimum contract terms (1-year research periods; 4-year exploitation periods).
* art. 16   — denúncia: 12 / 6 months' notice; owner barred until the end of the 4th renewal.
* art. 17   — explorer's resolution window (research phase + first six years of exploitation).
* art. 18   — causes of cessation of the contract a)–h) and continued access (n.º 2).
* art. 21   — research-licence procedure: 30-day opinions, 20-day decision, tacit approval, 30-day conditions,
  halved art. 29 n.º 1 period.
* art. 23   — extension request: 30 days' notice, 10-day clarifications, tacit approval, 8-day notice.
* art. 28   — exploitation-licence procedure: 80-day decision, suspensions, DRE and CM stage chains.
* art. 29   — award: 20-day acceptance, caução term ≤ 6 months, 180-day triennial programme, deemed refusal,
  limited refusal grounds for requests under a research licence.
* art. 31   — inspections: optional at 180 days, mandatory 3-yearly for classes 1–3, class 4 exemption,
  15-day convocation, 30-day communication.
* art. 34   — change of a CM licence beyond the class 3/4 limits; mere prior communication (≤ 30 %).
* art. 35   — integrated project: ≥ 50 % of explorers sign; mere prior communication thresholds.
* art. 36   — fusion of quarries: same thresholds as art. 35 n.º 5.
* art. 40   — revocation grounds and the binding opinion / request of the plan entities.
* art. 42   — technical director: qualification, load limit (3 class-1 / 9 class-2), full-time technician,
  classes 3/4 relaxation.
* art. 44   — open-pit rules: top-down benches, 2 m strip; prior DRE authorisations.
* art. 48   — cultural finds: 48-hour communication and recipients.
* art. 50   — abandonment (2-year interruption), 30-day justification, who bears recovery.
* art. 52   — caução: methods a)/b)/c), class 4 and missing-information rule, 90-day replenishment, 3-year
  term above 250 000 €.
* art. 53   — release of the caução: inspection within 45 days, 20-day convocation, partial release.
* art. 60   — accessory sanctions: 2-year cap for c)/e), closure for unlicensed activity, publicity.

## Modelling choices and readings
* Periods in days are day numbers (`Nat`, e.g. `Date.toDays`); calendar vs working days is not stated in the
  articles read, so the counting regime is left to the caller. "Anos"/"meses" periods are counted on calendar
  dates (`plusYears`) or in months (`Nat`). A 29 February start is not normalised (`plusYears` keeps the day).
* Units: areas in m² (25 ha = 250 000 m²), depths in cm (10 m = 1 000 cm), production in t/ano, explosives in
  kg/ano, money in cents (`Cents`).
* "Com 30 dias de antecedência" (arts. 10 n.º 4, 23 n.º 1) read as "at least 30 days before".
* Art. 10-A: n.ºs 2 and 3 overlap for an underground or mixed quarry with ≥ 25 ha (`classe_overlap_1_2`);
  we resolve by the highest impact (class 1), consistent with n.º 1. Class 4 is the specific case of class 3.
* Art. 13/16: the exploitation-phase periods end at months 48·(k+1) after the exploitation licence (k = 0 the
  initial period, k = 1… renewals). `owner_first_denuncia` : the owner's first possible denúncia ends the
  contract 20 years after the licence, notice due by month 228.
* Art. 21 n.º 6 halves "o prazo previsto no n.º 1 do artigo 29.º": read as the 20-day acceptance period
  (`acceptDaysHalved = 10`); the 6-month cap on the caução term is not halved under this reading.
* Art. 28 n.º 7 c) / 8 c) run during the 40-day period of b), so they add no time to the chain.
  `dre_chain_exhausts_decision_period`: the DRE chain 20 + 40 + 20 consumes the whole 80-day period of n.º 3
  with no slack; the CM chain uses 70 (`cm_chain_slack`).
* Art. 35 n.º 5 / 36 n.º 4: "Quando … não se verifique ampliação superior a 30 % …, ou uma área final de
  ampliação superior a 25 ha" — read as "neither" (`comunicacaoPrevia`, the usual sense of a negated "ou");
  the alternative "not both" reading differs (`readings_35_differ`). "Área final de ampliação" is an input
  (`finalAreaM2`). Note only: ordinary reading of Portuguese negation.
* Art. 40 n.º 1 a): "num período de 12 meses" read as a window [a, a + 1 year).
* Art. 42 n.º 6: "mais de 70 m de profundidade ou extracção de 75 000 t" — "mais de" read as governing both.
* Art. 52: formulas in exact `Nat` arithmetic; division only where the statute divides, rounding not stated
  (floor). Methods a)/b) are written as Ctrec·(remaining share) — algebraically equal to the statute's
  `Ctrec − (Ctrec : Atl) × (Avg + Arec)` and `Ctrec − (Ctrec : Vtex) × (Vtex − Vex)` when the shares are ≤ 1.
* Judgment inputs ("motivo justificado", "adequado", gravity, "interesse público") are `Bool` inputs.

## Notes (not findings)
* Art. 42 appears in the DB with two n.º 3 and two n.º 4 (an older and a newer wording, one with "solidariamente");
  DB artefact, not formalized beyond n.ºs 1, 2, 4 (explosives training), 5–7.
* Art. 40 n.º 1 d) cites "n.os 5 e 6 do artigo 52.º" for "não reponha ou reforce a caução"; in the art. 52 text
  read here reinforcement is in n.º 6 and replenishment in n.º 7 (n.º 5 holds the formulas). Read as a stale
  reference; both grounds are modelled.
* Art. 10 n.º 6 vs art. 18 n.º 1 c): if n.º 6 is read as requiring a research licence *in force* at the time of
  the request, the one-year window of 18 c) after the licence ends contains no legitimate request by its former
  holder (`window_18c_empty_literal`); read as a priority rule only while the licence is in force, no conflict.
* Art. 29 n.º 5 ("só pode ser indeferido no caso de não ser aprovado o plano de pedreira") vs art. 30
  (read in this session: refusal "em qualquer momento" on grounds b)–h), and a) expressly excludes requests
  made under the applicant's research licence): taken as lex specialis for requests under a research licence;
  `refusal_29_vs_30` shows the two sets of grounds differ.
* Art. 52 c) charges for untouched licensed area too (Atl − Arec includes Avg), unlike a)
  (`metodoC_vs_A_at_start`); a design choice of the law.

## Findings
* Art. 18 n.º 1 a) and b): depends on the reading. By a) the contract ends «Quando a licença de
  pesquisa não for requerida no prazo de um ano»; by b), «Quando, na falta de apresentação do
  pedido de licença de pesquisa, não seja igualmente requerida a licença de exploração no prazo de
  dois anos». If a) applies to every contract, those «só de exploração» (art. 2 e)) included, then
  whenever b) applies a) already applied a year earlier: b) adds nothing, and the two years for
  direct exploitation become one (`cessa_b_implies_a_literal`,
  `direct_exploitation_contract_killed_literal`). If a) is only for contracts that provide for
  research, b) keeps its two years and there is no conflict
  (`direct_exploitation_contract_survives_B`); art. 2 e) and art. 13 a), «quando prevista»,
  support this.

## Left out
Art. 2 definitions other than f) and v) (descriptive); art. 9 n.ºs 4, 7, art. 21 n.ºs 1–2, 7–8,
art. 28 n.ºs 1–2, 12, art. 35 n.ºs 1–3, 6–10, art. 36 n.ºs 1–3, art. 50 n.ºs 6–7 (procedure
without decidable content); art. 60 n.º 5 (sends to Lei 50/2006 arts. 29–39, not read here).
-/

namespace Law.Acts.DL_270_2001.P013
open Law

/-- Same month and day `n` years later (calendar-date year counting). -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Art. 2 — definitions used in the batch -/

inductive Entidade | ICNB | CCDR | CM | DRE | DGEG | patrimonio
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 2 f) (vigor 2007-10-13). Entity competent to approve the PARP: ICNB when the
quarry is in a classified area, the CCDR otherwise. -/
def entidadePARP (areaClassificada : Bool) : Entidade :=
  if areaClassificada then .ICNB else .CCDR

/-- Source: DL 270/2001 [decreto] art. 2 v) (vigor 2007-10-13). Excavation depth (cm): highest original elevation minus
lowest elevation foreseen in the plano de lavra, in the extraction area. -/
def profundidade (maiorCotaOriginal menorCotaPrevista : Int) : Int :=
  maiorCotaOriginal - menorCotaPrevista

/-! ## Art. 9 — prior location opinion -/

/-- Location of the requested area relevant to art. 9. -/
structure Local9 where
  areaCativa : Bool
  areaReserva : Bool
  espacoIndustriaExtractivaPDM : Bool
  areaClassificada : Bool

def Local9.especial (l : Local9) : Bool :=
  l.areaCativa || l.areaReserva || l.espacoIndustriaExtractivaPDM

/-- Source: DL 270/2001 [decreto] art. 9 n.º 2 (vigor 2007-10-13). Issuer of the location opinion: the municipality when
the area lies in a captive or reserve area or in PDM extractive-industry space; else the PARP entity. -/
def emissorParecer (l : Local9) : Entidade :=
  if l.especial then .CM else entidadePARP l.areaClassificada

/-- Source: DL 270/2001 [decreto] art. 9 n.º 5 (vigor 2007-10-13). Silence for 30 days after the request is a
favourable opinion only when the area is captive, reserve or PDM extractive space. -/
def parecerTacito (l : Local9) (diaPedido hoje : Nat) (respondido : Bool) : Bool :=
  !respondido && l.especial && diaPedido + 30 < hoje

/-- Tacit approval only ever arises when the municipality is the issuer; silence of the ICNB/CCDR never counts. -/
theorem tacito_only_cm (l : Local9) (p h : Nat) (r : Bool) (ht : parecerTacito l p h r = true) :
    emissorParecer l = .CM := by
  unfold parecerTacito at ht; unfold emissorParecer
  cases hs : l.especial <;> simp_all

/-- Source: DL 270/2001 [decreto] art. 9 n.º 1, n.º 3 (vigor 2007-10-13). A licence may be granted only with a
favourable location opinion, except AIA projects with a favourable (or conditionally favourable) DIA. -/
def localizacaoOk (parecerFavoravel sujeitoAIA diaFavoravel : Bool) : Bool :=
  parecerFavoravel || (sujeitoAIA && diaFavoravel)

/-- Source: DL 270/2001 [decreto] art. 9 n.º 6 (vigor 2007-10-13). The location certificate is in effect at `hoje`
unless the licence was refused, or two years elapsed from issue without the licence being requested. -/
def certidaoEficaz (emissao hoje : Date) (pedidoLicenca : Option Date) (indeferido : Bool) : Bool :=
  !indeferido &&
    (match pedidoLicenca with
     | some p => decide (p < plusYears emissao 2) || decide (hoje < plusYears emissao 2)
     | none => decide (hoje < plusYears emissao 2))

/-! ## Art. 10 — research and exploitation licences -/

/-- Source: DL 270/2001 [decreto] art. 10 n.º 1 (vigor 2007-10-13). Standing to request a licence: owner of the land or
party to a contract with the owner. -/
def legitimidadePedido (proprietario temContrato : Bool) : Bool := proprietario || temContrato

/-- Source: DL 270/2001 [decreto] art. 10 n.º 4 (vigor 2007-10-13). End of the research licence: one year from grant,
two if the single extension (equal period) was granted. -/
def fimLicencaPesquisa (atribuicao : Date) (prorrogada : Bool) : Date :=
  plusYears atribuicao (if prorrogada then 2 else 1)

/-- Source: DL 270/2001 [decreto] art. 10 n.º 4 (vigor 2007-10-13); art. 23 n.º 1 (vigor 2007-10-13). The extension
request must be made at least 30 days before the term (days as day numbers); only one extension. -/
def prorrogacaoAdmissivel (diaPedido diaTermo prorrogacoesAnteriores : Nat) : Bool :=
  diaPedido + 30 ≤ diaTermo && prorrogacoesAnteriores == 0

/-- Source: DL 270/2001 [decreto] art. 10 n.º 5 (vigor 2007-10-13). A research licence does not allow sale of the
extracted substances (tests, analyses and market tests within the research are allowed). -/
def vendaPermitidaPesquisa (_venda : Bool) : Bool := false

/-- Source: DL 270/2001 [decreto] art. 10 n.º 6 (vigor 2007-10-13). Literal reading: standing to request an exploitation
licence over the area of a research licence requires being its holder with the licence in force. -/
def legitimidadeExploracaoLiteral (titular : Bool) (diaPedido diaFimPesquisa : Nat) : Bool :=
  titular && diaPedido < diaFimPesquisa

/-- Under the literal reading of art. 10 n.º 6, no request by the former holder in the year after the research
licence ends (the art. 18 n.º 1 c) window) is legitimate. -/
theorem window_18c_empty_literal (fim d : Nat) (h : fim ≤ d) :
    legitimidadeExploracaoLiteral true d fim = false := by
  unfold legitimidadeExploracaoLiteral; simp; omega

/-! ## Art. 10-A — quarry classes -/

inductive Tipo | ceuAberto | subterranea | mista
  deriving DecidableEq, Repr

structure Pedreira where
  tipo : Tipo
  areaM2 : Nat
  profundidadeCm : Nat
  producaoTAno : Nat
  trabalhadores : Nat
  explosivosKgAno : Nat
  calcadaOuLaje : Bool

/-- Source: DL 270/2001 [decreto] art. 10-A n.º 4 (vigor 2007-10-13). Exceeds any of the class 3 limits:
5 ha, 10 m depth, 150 000 t/ano, 15 workers. -/
def excedeLimites (p : Pedreira) : Bool :=
  p.areaM2 > 50000 || p.profundidadeCm > 1000 || p.producaoTAno > 150000 || p.trabalhadores > 15

/-- Source: DL 270/2001 [decreto] art. 10-A n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2007-10-13). Class 1–4
(decreasing impact): ≥ 25 ha → 1; underground/mixed, or open pit exceeding a limit or using > 2 000 kg/ano of
explosives → 2; otherwise class 3, or 4 for calçada/laje quarries. -/
def classe (p : Pedreira) : Nat :=
  if p.areaM2 ≥ 250000 then 1
  else if p.tipo ≠ .ceuAberto then 2
  else if excedeLimites p || p.explosivosKgAno > 2000 then 2
  else if p.calcadaOuLaje then 4 else 3

/-- Literal n.º 2 and n.º 3 predicates. -/
def literalClasse1 (p : Pedreira) : Bool := p.areaM2 ≥ 250000
def literalClasse2 (p : Pedreira) : Bool :=
  p.tipo != .ceuAberto ||
    (p.tipo == .ceuAberto && p.areaM2 < 250000 && (excedeLimites p || p.explosivosKgAno > 2000))

/-- n.ºs 2 and 3 overlap: an underground quarry of 25 ha is literally both class 1 and class 2. -/
theorem classe_overlap_1_2 :
    let p : Pedreira := ⟨.subterranea, 250000, 0, 0, 0, 0, false⟩
    literalClasse1 p = true ∧ literalClasse2 p = true ∧ classe p = 1 := by decide

/-- A larger area (all else equal) never yields a lower-impact class, except the class 3 → 4 label which depends
only on calçada/laje: impact rank (1 highest) is non-increasing in area when calçada/laje is false. -/
theorem classe_mono_area (p : Pedreira) (a : Nat) (h : p.areaM2 ≤ a) (hc : p.calcadaOuLaje = false) :
    classe { p with areaM2 := a } ≤ classe p := by
  unfold classe excedeLimites
  simp only [hc]
  repeat' split
  all_goals simp_all <;> omega

/-! ## Arts. 13, 16, 17 — contract term, denúncia, resolution (months from the licence) -/

/-- Source: DL 270/2001 [decreto] art. 13 a), b) (vigor 2007-10-13). End (in months from the licence of the phase) of
the `k`-th contract period: 12-month periods in the research phase, 48-month periods in the exploitation phase. -/
def fimPeriodo (fasePesquisa : Bool) (k : Nat) : Nat :=
  (if fasePesquisa then 12 else 48) * (k + 1)

/-- Source: DL 270/2001 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Minimum written notice of denúncia, in months:
12 in the exploitation phase, half (6) in the research phase. -/
def avisoDenunciaMeses (fasePesquisa : Bool) : Nat := if fasePesquisa then 6 else 12

/-- Source: DL 270/2001 [decreto] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). May a party denounce the contract for the end
of period `k`, giving notice at month `aviso`? The owner may not in the research phase, nor at the end of the
initial exploitation period or its first three renewals. -/
def denunciaValida (proprietario fasePesquisa : Bool) (k aviso : Nat) : Bool :=
  !(proprietario && (fasePesquisa || k ≤ 3)) &&
    aviso + avisoDenunciaMeses fasePesquisa ≤ fimPeriodo fasePesquisa k

/-- The owner can first end the contract 20 years (240 months) after the exploitation licence, with notice by
month 228; no earlier period end is open to the owner. -/
theorem owner_first_denuncia :
    denunciaValida true false 4 228 = true ∧ fimPeriodo false 4 = 240 ∧
    ∀ k aviso, denunciaValida true false k aviso = true → 240 ≤ fimPeriodo false k := by
  refine ⟨by decide, by decide, ?_⟩
  intro k aviso h
  unfold denunciaValida fimPeriodo at h; unfold fimPeriodo
  simp [avisoDenunciaMeses] at h ⊢; omega

/-- Source: DL 270/2001 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The explorer may resolve the contract at any time
in the research phase and in the first six years (72 months) after the exploitation licence. -/
def resolucaoPermitida (fasePesquisa : Bool) (mesesDesdeLicencaExploracao : Nat) : Bool :=
  fasePesquisa || mesesDesdeLicencaExploracao < 72

/-! ## Art. 18 — cessation of the contract -/

inductive ModoTransmissao | entreVivos | mortisCausa
  deriving DecidableEq, Repr

structure Contrato18 where
  celebracao : Date
  prevePesquisa : Bool               -- used only by reading B of a)
  pedidoPesquisa : Option Date
  pedidoExploracao : Option Date
  fimPesquisa : Option Date          -- end of the research licence, if any
  pedidoIndeferido : Bool
  licencaCessou : Bool
  cessou1617 : Bool                  -- contract ended under arts. 16/17 or this article
  exploradorAdquiriuPosicao : Bool
  transmissao : Option (ModoTransmissao × Date)
  pedidoTransmissaoLicenca : Option Date
  transmissaoDenegada : Bool

def requeridoAte (r : Option Date) (lim : Date) : Bool :=
  match r with
  | some d => decide (d ≤ lim)
  | none => false

/-- Literal a): research licence not requested within one year of the contract. -/
def cessaA_literal (c : Contrato18) (hoje : Date) : Bool :=
  decide (plusYears c.celebracao 1 < hoje) && !requeridoAte c.pedidoPesquisa (plusYears c.celebracao 1)

/-- Source: DL 270/2001 [decreto] art. 18 n.º 1 a) (vigor 2007-10-13). Reading B: a) applies only to contracts that
provide for a research phase. -/
def cessaA_B (c : Contrato18) (hoje : Date) : Bool := c.prevePesquisa && cessaA_literal c hoje

/-- Source: DL 270/2001 [decreto] art. 18 n.º 1 b) (vigor 2007-10-13). No research request and no exploitation request
within two years of the contract. -/
def cessaB (c : Contrato18) (hoje : Date) : Bool :=
  decide (plusYears c.celebracao 2 < hoje) && c.pedidoPesquisa.isNone &&
    !requeridoAte c.pedidoExploracao (plusYears c.celebracao 2)

/-- Source: DL 270/2001 [decreto] art. 18 n.º 1 c)–h) (vigor 2007-10-13). The remaining causes: exploitation licence not
requested within one year after the research licence ends; refusal; cessation of the licence; cessation under
arts. 16/17 without the explorer acquiring the owner's position; transfer (inter vivos or mortis causa) without a
licence-transfer request within two years, or denied. -/
def cessaCH (c : Contrato18) (hoje : Date) : Bool :=
  (match c.fimPesquisa with
   | some f => decide (plusYears f 1 < hoje) && !requeridoAte c.pedidoExploracao (plusYears f 1)
   | none => false) ||
  c.pedidoIndeferido || c.licencaCessou ||
  (c.cessou1617 && !c.exploradorAdquiriuPosicao) ||
  (match c.transmissao with
   | some (m, t) =>
       (decide (plusYears t 2 < hoje) && !requeridoAte c.pedidoTransmissaoLicenca (plusYears t 2)) ||
       (m == .entreVivos && c.transmissaoDenegada)
   | none => false)

/-- Source: DL 270/2001 [decreto] art. 18 n.º 1 (vigor 2007-10-13). The contract has ceased (reading B of a)). -/
def contratoCessou (c : Contrato18) (hoje : Date) : Bool :=
  cessaA_B c hoje || cessaB c hoje || cessaCH c hoje

/-- Source: DL 270/2001 [decreto] art. 18 n.º 2 (vigor 2007-10-13). After cessation under e), f) or g) the explorer
keeps access to the area to fulfil the closure and landscape-recovery obligations of the PARP. -/
def mantemAcesso (porE porF porG : Bool) : Bool := porE || porF || porG

/-- With a) applied to every contract, whenever b) applies a) applies too, so b) never adds a
cause. Not so if a) is only for contracts that provide for research. -/
theorem cessa_b_implies_a_literal (c : Contrato18) (hoje : Date) (h : cessaB c hoje = true) :
    cessaA_literal c hoje = true := by
  unfold cessaB at h; unfold cessaA_literal requeridoAte
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h ⊢
  obtain ⟨⟨h1, h2⟩, _⟩ := h
  cases hp : c.pedidoPesquisa with
  | none =>
    refine ⟨?_, rfl⟩
    show (plusYears c.celebracao 1).key < hoje.key
    have : (plusYears c.celebracao 2).key < hoje.key := h1
    unfold plusYears Date.key at *; simp only at *; omega
  | some _ => simp [hp] at h2

/-- An exploitation-only contract of 2024-01-10 whose exploitation licence was requested on 2025-06-01
(within the two years of b)): ceased on 2025-06-01 under literal a), alive under reading B. -/
def exemploDirecto : Contrato18 :=
  { celebracao := ⟨2024, 1, 10⟩, prevePesquisa := false, pedidoPesquisa := none,
    pedidoExploracao := some ⟨2025, 6, 1⟩, fimPesquisa := none, pedidoIndeferido := false,
    licencaCessou := false, cessou1617 := false, exploradorAdquiriuPosicao := false,
    transmissao := none, pedidoTransmissaoLicenca := none, transmissaoDenegada := false }

theorem direct_exploitation_contract_killed_literal :
    cessaA_literal exemploDirecto ⟨2025, 6, 1⟩ = true := by decide

theorem direct_exploitation_contract_survives_B :
    contratoCessou exemploDirecto ⟨2025, 12, 31⟩ = false := by decide

/-! ## Art. 21 — research-licence procedure (day numbers) -/

/-- Source: DL 270/2001 [decreto] art. 21 n.º 3 (vigor 2007-10-13). Deadline of the PARP entity and municipality
opinions: 30 days after receiving the request; silence is a favourable opinion. -/
def prazoPareceres21 (recepcao : Nat) : Nat := recepcao + 30

/-- Source: DL 270/2001 [decreto] art. 21 n.º 4, n.º 5 (vigor 2007-10-13). Decision deadline: 20 days after the end of
the opinion period; silence is a favourable decision; technical conditions may be imposed within 30 more days. -/
def prazoDecisao21 (recepcao : Nat) : Nat := prazoPareceres21 recepcao + 20
def prazoCondicoes21 (recepcao : Nat) : Nat := prazoDecisao21 recepcao + 30

def deferimentoTacito21 (recepcao hoje : Nat) (decidido : Bool) : Bool :=
  !decidido && prazoDecisao21 recepcao < hoje

/-- Source: DL 270/2001 [decreto] art. 21 n.º 6 (vigor 2007-10-13); art. 29 n.º 1 (vigor 2007-10-13). When conditions are
imposed, art. 29 applies with the art. 29 n.º 1 acceptance period (20 days) halved. -/
def acceptDaysHalved : Nat := 20 / 2

/-- Whole research-licence procedure: tacit decision after day 50, conditions until day 80 from receipt. -/
theorem research_procedure_span (r : Nat) : prazoDecisao21 r = r + 50 ∧ prazoCondicoes21 r = r + 80 := by
  unfold prazoCondicoes21 prazoDecisao21 prazoPareceres21; omega

/-! ## Art. 23 — extension of the research licence -/

/-- Source: DL 270/2001 [decreto] art. 23 n.º 2 (vigor 2007-10-13). Clarifications may be asked within 10 days of the
request; the applicant answers within the same 10 days. -/
def esclarecimentosTempestivos (pedido diaEsclarecimento diaResposta : Nat) : Bool :=
  diaEsclarecimento ≤ pedido + 10 && diaResposta ≤ diaEsclarecimento + 10

/-- Source: DL 270/2001 [decreto] art. 23 n.º 3 (vigor 2007-10-13). Tacit approval of the extension, unless the
applicant proposed opening new working faces: no pronouncement until 10 days after the end of the initial term,
or (after clarifications) the answer fully satisfies the requests. -/
def prorrogacaoTacita (abreFrentes pronunciou : Bool) (fimInicial hoje : Nat)
    (houveEsclarecimentos respostaSatisfaz : Bool) : Bool :=
  !abreFrentes && ((!pronunciou && fimInicial + 10 < hoje) || (houveEsclarecimentos && respostaSatisfaz))

/-- Source: DL 270/2001 [decreto] art. 23 n.º 4 (vigor 2007-10-13). The PARP entity, municipality and DGEG are informed
within 8 days of the decision or tacit approval. -/
def prazoComunicacao23 (decisao : Nat) : Nat := decisao + 8

/-- Proposing new working faces always excludes tacit approval. -/
theorem frentes_no_tacit (f h : Nat) (a b c : Bool) : prorrogacaoTacita true a f h b c = false := by
  simp [prorrogacaoTacita]

/-! ## Art. 28 — exploitation-licence procedure -/

/-- Source: DL 270/2001 [decreto] art. 28 n.º 3, n.º 4, n.º 5, n.º 9 (vigor 2007-10-13). Decision deadline: 80 days
from the request, plus days of suspension (missing elements, additional elements, pending DIA). -/
def prazoDecisao28 (requerimento diasSuspensao : Nat) : Nat := requerimento + 80 + diasSuspensao

/-- Source: DL 270/2001 [decreto] art. 28 n.º 7 a), b), d) (vigor 2007-10-13). DRE as licensing entity: 20 days to
send to the PARP entity, 40 for its decision (silence = no opposition), 20 for the DRE decision; c) runs within b). -/
def cadeiaDRE : List Nat := [20, 40, 20]

/-- Source: DL 270/2001 [decreto] art. 28 n.º 8 a), b), d) (vigor 2007-10-13). Municipality as licensing entity: 10, 40
and 20 days; c) runs within b). -/
def cadeiaCM : List Nat := [10, 40, 20]

/-- Source: DL 270/2001 [decreto] art. 28 n.º 7 c), n.º 8 c), n.º 7 b), n.º 8 b) (vigor 2007-10-13). Effect of silence
of a consulted entity: favourable opinion (ARS, ACT, municipality, 20 days) / no opposition (PARP entity, DRE). -/
def silencioFavoravel (diaSolicitacao prazo hoje : Nat) (respondeu : Bool) : Bool :=
  !respondeu && diaSolicitacao + prazo < hoje

theorem dre_chain_exhausts_decision_period : cadeiaDRE.sum = 80 := by decide
theorem cm_chain_slack : cadeiaCM.sum + 10 = 80 := by decide

/-! ## Art. 29 — award of the licence -/

/-- Source: DL 270/2001 [decreto] art. 29 n.º 1, n.º 4 (vigor 2007-10-13). The licence stands (not deemed refused by
the applicant) if the conditions are accepted in writing within 20 days of notification and the caução is provided
within the term fixed, which may not exceed six months. -/
def prazoCaucaoValido (meses : Nat) : Bool := meses ≤ 6

def licencaNaoRecusada (notificacao aceitacao : Nat) (caucaoNoPrazo : Bool) : Bool :=
  aceitacao ≤ notificacao + 20 && caucaoNoPrazo

/-- Source: DL 270/2001 [decreto] art. 29 n.º 3 (vigor 2007-10-13). The triennial programme is due 180 days after the
notification of the award. -/
def prazoProgramaTrienal (notificacaoAtribuicao : Nat) : Nat := notificacaoAtribuicao + 180

/-- Source: DL 270/2001 [decreto] art. 29 n.º 5 (vigor 2007-10-13). A duly instructed exploitation request under a
research licence may be refused only if the plano de pedreira is not approved (besides n.º 4). -/
def indeferimentoPermitido29 (aoAbrigoPesquisa planoAprovado outroFundamento : Bool) : Bool :=
  if aoAbrigoPesquisa then !planoAprovado else (!planoAprovado || outroFundamento)

/-- Art. 30 grounds (read in this session, outside the batch): refusal on b)–h) at any time. Under art. 29 n.º 5 a
request under a research licence with an approved plan cannot be refused even on such a ground. -/
theorem refusal_29_vs_30 : indeferimentoPermitido29 true true true = false := by decide

/-! ## Art. 31 — inspections -/

/-- Source: DL 270/2001 [decreto] art. 31 n.º 2, n.º 8 (vigor 2007-10-13). Mandatory inspection at `meses` after the
licence: every 36 months for classes 1–3; class 4 exempt unless part of an integrated project. -/
def vistoriaObrigatoria (cls : Nat) (projectoIntegrado : Bool) (meses : Nat) : Bool :=
  (cls ≤ 3 || projectoIntegrado) && meses > 0 && meses % 36 == 0

/-- Source: DL 270/2001 [decreto] art. 31 n.º 1 (vigor 2007-10-13). Optional inspection 180 days after the licence,
when the entities deem it adequate. -/
def vistoriaFacultativa (adequado : Bool) (diasDesdeLicenca : Nat) : Bool :=
  adequado && diasDesdeLicenca == 180

/-- Source: DL 270/2001 [decreto] art. 31 n.º 4, n.º 6 (vigor 2007-10-13). Convocation at least 15 days before the
inspection; the auto is communicated within 30 days. -/
def convocatoriaTempestiva (convocatoria vistoria : Nat) : Bool := convocatoria + 15 ≤ vistoria
def prazoComunicacaoAuto (vistoria : Nat) : Nat := vistoria + 30

theorem classe4_never_mandatory (m : Nat) : vistoriaObrigatoria 4 false m = false := by
  simp [vistoriaObrigatoria]

/-! ## Arts. 34–36 — enlargement, integrated projects, fusion -/

/-- Source: DL 270/2001 [decreto] art. 34 n.º 1 (vigor 2007-10-13). A CM-licensed quarry exceeding the class 3/4 limits
must request alteration of the licence (arts. 27–28). -/
def precisaAlteracao34 (licencaCM : Bool) (classeAntes classeDepois : Nat) : Bool :=
  licencaCM && classeAntes ≥ 3 && classeDepois ≤ 2

/-- Source: DL 270/2001 [decreto] art. 34 n.º 2 (vigor 2007-10-13). Mere prior communication (silence for 20 days = no
objection) when the enlargement is ≤ 30 % of the quarry area and an equivalent explored area is recovered. -/
def comunicacaoPrevia34 (areaM2 ampliacaoM2 : Nat) (recuperacaoEquivalente : Bool) : Bool :=
  ampliacaoM2 * 100 ≤ areaM2 * 30 && recuperacaoEquivalente

/-- Source: DL 270/2001 [decreto] art. 35 n.º 4 (vigor 2007-10-13). The integrated project is signed by the public
entities and at least 50 % of the explorers involved. -/
def projectoIntegradoAssinado (entidadesPublicas : Bool) (assinaram total : Nat) : Bool :=
  entidadesPublicas && 2 * assinaram ≥ total

/-- Source: DL 270/2001 [decreto] art. 35 n.º 5 (vigor 2007-10-13); art. 36 n.º 4 (vigor 2007-10-13). Mere prior
communication (20 days' silence = no objection) when neither the enlargement exceeds 30 % of the licensed areas
nor the final area exceeds 25 ha. -/
def comunicacaoPrevia (areasLicenciadasM2 ampliacaoM2 finalAreaM2 : Nat) : Bool :=
  !(ampliacaoM2 * 100 > areasLicenciadasM2 * 30 || finalAreaM2 > 250000)

/-- The "not both" reading of the negated "ou". -/
def comunicacaoPreviaNotBoth (areasLicenciadasM2 ampliacaoM2 finalAreaM2 : Nat) : Bool :=
  !(ampliacaoM2 * 100 > areasLicenciadasM2 * 30) || !(finalAreaM2 > 250000)

/-- The readings differ: tripling a 5 ha set to 20 ha. -/
theorem readings_35_differ :
    comunicacaoPrevia 50000 150000 200000 = false ∧ comunicacaoPreviaNotBoth 50000 150000 200000 = true := by
  decide

/-! ## Art. 40 — revocation -/

/-- Three infractions within some 12-month window. -/
def tresEm12Meses (ds : List Date) : Bool :=
  ds.any fun a => decide (3 ≤ (ds.filter fun b => decide (a ≤ b) && decide (b < plusYears a 1)).length)

inductive Materia | parp | seguranca | outra
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 40 n.º 1 a)–d) (vigor 2007-10-13). Grounds for revocation by the granting
entity: three infringements (defence zones / safety) within 12 months; unjustified non-compliance with inspection
orders; gravity or repetition showing incapacity; failure to replenish or reinforce the caução (e) revoked). -/
def fundamentoRevogacao (infraccoes : List Date) (incumprimentoInjustificado incapacidade
    naoRepoeOuReforcaCaucao : Bool) : Bool :=
  tresEm12Meses infraccoes || incumprimentoInjustificado || incapacidade || naoRepoeOuReforcaCaucao

/-- Source: DL 270/2001 [decreto] art. 40 n.º 2, n.º 3 (vigor 2007-10-13). Extra procedural step: binding opinion of
the PARP entity (PARP matters), or reasoned request of the plano de lavra entity with PARP-entity opinion (safety). -/
def revogacaoPodeAvancar (m : Materia) (fundamento parecerVinculativoPARP pedidoEntidadeLavra
    parecerPARP : Bool) : Bool :=
  fundamento &&
    match m with
    | .parp => parecerVinculativoPARP
    | .seguranca => pedidoEntidadeLavra && parecerPARP
    | .outra => true

example : tresEm12Meses [⟨2024, 1, 5⟩, ⟨2024, 7, 1⟩, ⟨2025, 1, 4⟩] = true := by decide
example : tresEm12Meses [⟨2024, 1, 5⟩, ⟨2024, 7, 1⟩, ⟨2025, 1, 5⟩] = false := by decide

/-! ## Art. 42 — technical director -/

inductive Formacao | minasGeologicaGeotecnica | afim | outra
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 42 n.º 1, n.º 2 (vigor 2007-10-13). Adequate higher-education specialty:
mining/geological/geotechnical engineering, or a related technical degree plus specific training or at least five
years of proven operational experience. -/
def especialidadeAdequada (f : Formacao) (formacaoAdicional : Bool) (anosExperiencia : Nat) : Bool :=
  match f with
  | .minasGeologicaGeotecnica => true
  | .afim => formacaoAdicional || anosExperiencia ≥ 5
  | .outra => false

/-- Source: DL 270/2001 [decreto] art. 42 n.º 1, n.º 2, n.º 4, n.º 7 (vigor 2007-10-13). Who may be technical director of
a quarry of class `cls`; classes 3/4 also accept a person of recognised suitability with ≥ 5 years in the sector,
except in an integrated project; explosives require specific training. -/
def responsavelHabilitado (cls : Nat) (projectoIntegrado : Bool) (f : Formacao) (formacaoAdicional : Bool)
    (anosExperiencia : Nat) (idoneo usaExplosivos formacaoExplosivos : Bool) : Bool :=
  (especialidadeAdequada f formacaoAdicional anosExperiencia ||
     (cls ≥ 3 && !projectoIntegrado && idoneo && anosExperiencia ≥ 5)) &&
    (!usaExplosivos || formacaoExplosivos)

/-- Source: DL 270/2001 [decreto] art. 42 n.º 5 (vigor 2007-10-13). Load limit of a technical director (unless all quarries
are in the same company): at most 3 class 1 or 9 class 2, one class 1 counting as three class 2. -/
def cargaPermitida (mesmaEmpresa : Bool) (n1 n2 : Nat) : Bool :=
  mesmaEmpresa || 3 * n1 + n2 ≤ 9

/-- Source: DL 270/2001 [decreto] art. 42 n.º 6 (vigor 2007-10-13). A full-time higher-education technician is required
above 450 000 t/ano of industrial rock, more than 70 m depth, or more than 75 000 t of ornamental rock. -/
def tecnicoTempoInteiro (rochaIndustrialTAno profundidadeCm rochaOrnamentalT : Nat) : Bool :=
  rochaIndustrialTAno > 450000 || profundidadeCm > 7000 || rochaOrnamentalT > 75000

theorem carga_mixed : cargaPermitida false 2 3 = true ∧ cargaPermitida false 2 4 = false := by decide

/-! ## Art. 44 — open-pit rules -/

/-- Source: DL 270/2001 [decreto] art. 44 n.º 1 a), b) (vigor 2007-10-13). Open-pit compliance: straight benches worked
top-down (unless otherwise approved) and a soil-free strip of at least 2 m around the excavation edge. -/
def ceuAbertoConforme (degrausCimaParaBaixo outroModoAprovado : Bool) (faixaCm : Nat) : Bool :=
  (degrausCimaParaBaixo || outroModoAprovado) && faixaCm ≥ 200

/-- Source: DL 270/2001 [decreto] art. 44 n.º 2, n.º 3 (vigor 2007-10-13). Prior DRE authorisation is needed for
underground works in an open pit and for horizontal/sub-horizontal blasting in industrial-rock quarries. -/
def precisaAutorizacaoDRE (trabalhosSubterraneos tirosHorizontais rochaIndustrial : Bool) : Bool :=
  trabalhosSubterraneos || (tirosHorizontais && rochaIndustrial)

/-! ## Art. 48 — cultural finds -/

inductive Achado | arqueologico | paleontologico | mineralogico | cavidadeCarsica
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 48 n.º 1, n.º 2 (vigor 2007-10-13). Recipients of the communication of a find. -/
def destinatarios (a : Achado) (areaClassificada : Bool) : List Entidade :=
  match a with
  | .arqueologico => [.CM, .patrimonio] ++ (if areaClassificada then [.ICNB] else [])
  | _ => [.CM, .ICNB, .DGEG]
  -- `.CM` stands for "entidade licenciadora" (CM or DRE, art. 2 i))

/-- Source: DL 270/2001 [decreto] art. 48 n.º 1 (vigor 2007-10-13). Archaeological finds: communication within 48 hours. -/
def prazoAchadoHoras (a : Achado) : Option Nat :=
  if a = .arqueologico then some 48 else none

/-! ## Art. 50 — abandonment -/

/-- Source: DL 270/2001 [decreto] art. 50 n.º 1 (vigor 2007-10-13). Abandonment: declared by the explorer, or the work
is interrupted, unless justified (recognised), the explorer proves an interruption of less than two continued
years, or suspension was previously authorised. -/
def abandono (declarado interrompida justificado : Bool) (mesesInterrupcao : Nat) (provou autorizado : Bool) :
    Bool :=
  declarado || (interrompida && !justificado && !(provou && mesesInterrupcao < 24) && !autorizado)

/-- Source: DL 270/2001 [decreto] art. 50 n.º 3 (vigor 2007-10-13). Deadline to justify the interruption: 30 days from
notification. -/
def prazoJustificacao50 (notificacao : Nat) : Nat := notificacao + 30

inductive Responsavel | caucaoEntidadePARP | proprietario
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 50 n.º 8, n.º 9 (vigor 2007-10-13). On abandonment the PARP entity uses the caução;
without a caução, recovery falls on the landowner. -/
def responsavelRecuperacao (existeCaucao : Bool) : Responsavel :=
  if existeCaucao then .caucaoEntidadePARP else .proprietario

/-! ## Art. 52 — caução -/

inductive Metodo | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 52 n.º 1 (vigor 2007-10-13). A caução is due from a research-licence holder who
opens working faces, and from every exploitation-licence holder. -/
def caucaoExigida (licencaExploracao abreFrentes : Bool) : Bool := licencaExploracao || abreFrentes

/-- Source: DL 270/2001 [decreto] art. 52 n.º 4, n.º 5 (vigor 2007-10-13). Allowed method: class 4 always c); without the
information needed, c) on the totality. -/
def metodoPermitido (cls : Nat) (informacaoDisponivel : Bool) (m : Metodo) : Bool :=
  if cls == 4 || !informacaoDisponivel then m == .c else true

/-- Source: DL 270/2001 [decreto] art. 52 n.º 5 a) (vigor 2007-10-13). X = Ctrec − (Ctrec : Atl) × (Avg + Arec), as
Ctrec·(Atl − Avg − Arec)/Atl (cents, m²). -/
def caucaoA (ctrec atl avg arec : Nat) : Nat := ctrec * (atl - (avg + arec)) / atl

/-- Source: DL 270/2001 [decreto] art. 52 n.º 5 b) (vigor 2007-10-13). X = Ctrec − (Ctrec : Vtex) × (Vtex − Vex), as
Ctrec·Vex/Vtex. -/
def caucaoB (ctrec vtex vex : Nat) : Nat := ctrec * vex / vtex

/-- Source: DL 270/2001 [decreto] art. 52 n.º 5 c) (vigor 2007-10-13). X = C × (Atl − Arec). -/
def caucaoC (c atl arec : Nat) : Nat := c * (atl - arec)

/-- Method a) never exceeds the PARP cost. -/
theorem caucaoA_le (ctrec atl avg arec : Nat) : caucaoA ctrec atl avg arec ≤ ctrec := by
  unfold caucaoA
  apply Nat.div_le_of_le_mul
  rw [Nat.mul_comm atl ctrec]
  exact Nat.mul_le_mul_left _ (Nat.sub_le _ _)

/-- Recovering more area never raises the caução under method a). -/
theorem caucaoA_antitone (ctrec atl avg r r' : Nat) (h : r ≤ r') :
    caucaoA ctrec atl avg r' ≤ caucaoA ctrec atl avg r := by
  unfold caucaoA
  apply Nat.div_le_div_right
  apply Nat.mul_le_mul_left
  omega

/-- At the start (nothing explored, all licensed area untouched) a) gives 0 while c) charges the whole area. -/
theorem metodoC_vs_A_at_start (ctrec c atl : Nat) :
    caucaoA ctrec atl atl 0 = 0 ∧ caucaoC c atl 0 = c * atl := by
  simp [caucaoA, caucaoC]

/-- Source: DL 270/2001 [decreto] art. 52 n.º 7 (vigor 2007-10-13). After a payment from the caução, the initial value
must be replenished within 90 days of notification. -/
def prazoReposicao (notificacao : Nat) : Nat := notificacao + 90

/-- Source: DL 270/2001 [decreto] art. 52 n.º 8 (vigor 2007-10-13). Above 250 000 € on first application, three years
are granted to provide the remainder of the caução (years; `none` = no extra term). -/
def prazoRemanescenteAnos (x : Cents) : Option Nat := if x > 25000000 then some 3 else none

/-! ## Art. 53 — release of the caução -/

/-- Source: DL 270/2001 [decreto] art. 53 n.º 2 (vigor 1900-01-01). The inspection takes place at most 45 days after the
request, convening the plan entities at least 20 days before. -/
def vistoria53Valida (pedido convocatoria vistoria : Nat) : Bool :=
  vistoria ≤ pedido + 45 && convocatoria + 20 ≤ vistoria

/-- Source: DL 270/2001 [decreto] art. 53 n.º 1, n.º 3 (vigor 1900-01-01). Release proportional to the degree of
completion of the PARP (`grau` in milli-percent; full at 100 %), exact in units of 10⁻⁵ cent. -/
def liberacao (caucao : Cents) (grau : Rate) : Int := scaled caucao (min grau 100000)

/-- A timely inspection on day 45 forces convening by day 25 after the request. -/
theorem convocatoria_latest (p c v : Nat) (h : vistoria53Valida p c v = true) : c ≤ p + 25 := by
  unfold vistoria53Valida at h; simp at h; omega

/-! ## Art. 60 — accessory sanctions -/

inductive Sancao | perda | privacaoSubsidios | suspensaoLicenca | encerramento | suspensaoProfissao
  deriving DecidableEq, Repr

/-- Source: DL 270/2001 [decreto] art. 60 n.º 3 (vigor 2007-10-13). Maximum duration (months from the final decision):
two years for licence suspension and suspension of professional activity. -/
def duracaoMaxMeses : Sancao → Option Nat
  | .suspensaoLicenca | .suspensaoProfissao => some 24
  | _ => none

/-- Source: DL 270/2001 [decreto] art. 60 n.º 3 (vigor 2007-10-13). Restart after c)/e) needs express authorisation,
which cannot be granted while the conditions of the infraction persist. -/
def reinicioPermitido (autorizacao condicoesMantem : Bool) : Bool := autorizacao && !condicoesMantem

/-- Source: DL 270/2001 [decreto] art. 60 n.º 4 (vigor 2007-10-13). Publicity at the offender's expense for a), b), e). -/
def publicitacao : Sancao → Bool
  | .perda | .privacaoSubsidios | .suspensaoProfissao => true
  | _ => false

/-- Source: DL 270/2001 [decreto] art. 60 n.º 1, n.º 2 (vigor 2007-10-13). Closure of the quarry is applied notably to
unlicensed research or exploitation (otherwise by gravity and fault). -/
def encerramentoIndicado (actividadeNaoLicenciada gravidadeJustifica : Bool) : Bool :=
  actividadeNaoLicenciada || gravidadeJustifica

end Law.Acts.DL_270_2001.P013
