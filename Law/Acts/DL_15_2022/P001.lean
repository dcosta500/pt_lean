import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Energia.SEN

/-!
# Decreto-Lei n.º 15/2022 (Sistema Elétrico Nacional), batch 001

## Articles formalized
* Art. 3 (definições): the definitions that carry a decidable condition or a number: voltage levels
  (b, g, uu, ww), BTE/BTN (h, i), controlo (v), empresa horizontal / verticalmente integrada (x, y),
  alteração substancial (c), autoconsumidor and ACI/ACC (f), excedente (dd), grau de eletrointensidade (ll),
  potência garantida aparente (eee), potência instalada (fff), potência adicional (ccc), sobre-equipamento (sss),
  reequipamento (lll).
* Art. 15 (plataforma eletrónica): which procedures run on the platform (n.º 1), fallback by e-mail (n.º 8),
  5-day re-insertion (n.º 9), notification through the SPNE (n.º 6).
* Art. 16 (gestor do procedimento): n.º 3 (content of the proof of submission), n.º 4 (5 days).
* Art. 26 (consulta ao operador / gestor global): 20-day opinion, 10 days to ask for clarifications, suspension.
* Art. 27 (critérios da licença de produção): the 40 % MIBEL share, its reference date, the capacity counted
  (n.º 3), the divestment route (n.º 4), the 800 MW reserve at Sines (n.º 2).
* Art. 28 (decisão da licença de produção): 30-day deadline, prior hearing, grounds, notification.
* Art. 29 (conteúdo da licença de produção): minimum content, annexed documents, release of one third of the
  guarantee.
* Art. 31 (direitos e deveres do titular): reporting dates (n.º 2 h), the 1 MW / 1 MVA threshold of n.º 2 n),
  direct lines (n.º 1 c), default start-of-operation period (n.º 2 e).

## Modelling choices and readings
* Day counts ("dias") are counted under the CPA (DL 4/2015 art. 87: start day excluded, suspended on Saturdays,
  Sundays and holidays, end moved to the next open day); `Law.Prazos.cpaEnd` is used with an arbitrary calendar `C`
  (holidays are a parameter). Days are `Date.toDays` numbers. Dates stated as dates ("até ao dia 15") are `Date`s.
* Art. 31 n.º 2 h): "Até ao dia 15 de cada mês" and "Até ao final do mês de março de cada ano" are
  fixed dates for a reporting act: the end passes from a Sunday or holiday of
  `Law.Prazos.calendario` to the next working day (CC art. 279 e), `passaFim`), in
  `prazoDadosMensais` and `prazoDadosAnuais`; the dates the text names are `dataNominalMensal` and
  `dataNominalAnual`. Reading not taken: the CPA (art. 87), which would also move an end falling on
  a Saturday.
* Voltages are in millivolts, so that "superior a 45 kV" is exact; contracted power in VA.
* Art. 3 v) "controlo": influence "determinante" is a Bool input; the three listed means (more than half of the
  capital, of the votes, of the board designations) are alternatives (the "ou" of ii)); exactly half does not control.
* Art. 3 c) "alteração substancial": the listed characteristics are read as alternatives (any one changing makes the
  alteration substantial; for thermal/hydro plants the unit counts and boilers/turbines/generators count too).
  The conjunctive reading is `substancialConj`; `substancial_conj_strictly_stronger` shows the exact cases that differ.
* Art. 3 sss): «Sobre-equipamento» is «a alteração do centro eletroprodutor de fontes de energia
  renováveis» that raises installed power with more generators or inverters, so `sobreEquipamento`
  takes `renovavel`, as `reequipamento` does.
* Art. 3 eee): "eólica e solar" 10 %, "hídrica" 30 %, every other source 100 % of the connection power
  ("potência de ligação"); amounts are kept exact in units of 1/100 VA.
* Art. 27 n.º 3: the capacity counted is, per plant, the potência garantida aparente (from the
  connection power). Only a) sets a proportion ("neste caso, na proporção da respetiva
  participação", read as referring to the indirect case): installations of indirectly dominated
  companies count by the participation share (`contribuicao`); those of the applicant, of directly
  dominated and of group companies in full. The titles of b) count in full, b) naming the same
  companies without a proportion (`contribuicaoTitulo`, `detido`). Reading not taken: the proportion
  of a) carries over to b) (`detidoProporcional`, never above `detido`: `proporcional_le_detido`).
  The same plant appearing both as an installation (a) and as a still effective title (b) is counted
  twice by the literal text (`detido_duplicado`); the caller must list each plant once (reading: an
  operating plant is counted under a) only). With an indirect participation that choice changes the
  result: in proportion under a), in full under b). The total MIBEL capacity is a parameter (VA).
* Art. 27 n.º 4: "encerre ou aliene ... capacidade suficiente para não exceder a referida quota". Reading F: the
  quota is the one measured at the reference date, so the denominator stays fixed (`licencaAtribuivel`). Reading E:
  closing (not selling) capacity also removes it from the denominator (`quotaAposFecho`); `fecho_implica_fixo` and
  `fixo_nao_implica_fecho` show E is stricter, with the exact case. In both, `desinvestido` is what
  is closed or sold «até à data da atribuição da licença de exploração», not by the production
  licence: when that licence is granted it may still be capacity to be closed or sold.
* Art. 27 n.º 2: the 800 MW are read as set aside from the receiving capacity at Sines.
* Art. 26: the suspension of n.º 3 pauses the 20-day period (days already elapsed up to the request count; the
  count resumes the day after the answer); a request after the 10 days has no suspensive effect.
* Art. 31 n.º 2 n): "1 MW" is read as active power (kW) for plants and storage, "1 MVA" as apparent power for UPAC surplus.
* Art. 15 n.º 8–9 and art. 16 n.º 4 count "dias" under the CPA as above.

## Findings
None. (`parecer_ilimitado`: the licensing entity's answer to a request for clarification is not time-limited in art. 26
itself, so the opinion period is unbounded there; the overall caps of art. 14 are outside this batch, and
`Law.Energia.SEN` already records the same remark, so it is not reported as a defect.)

## Left out
Art. 3 definitions that are purely descriptive or open-textured (agente de mercado, armazenamento, biomassa,
capacidade firme / com restrições, comercialização entre pares, contratos, garantias de origem, rede interna, linha
direta, ...), the "pequenas e médias empresas" cross-reference, and the art. 3 jjj)/kkk) annex references.
Art. 15 n.ºs 2–5, 7, 10, 11 (functional and technical requirements of the platform), art. 16 n.ºs 1, 2, 5, 6
(duties of the manager without a decidable condition), art. 28 n.º 3 beyond the grounds flag, art. 29 n.º 2–3
(freedom to set values / incorporation of conditions), art. 31 n.º 1 a), b), d)–f) and n.º 2 a)–c), f)–g), i)–m),
o)–p).
-/

open Law Law.Prazos

namespace Law.Acts.DL_15_2022.P001

/-! ## Art. 3 — Definições -/

/-- Voltage between phases, effective value, in millivolts. -/
abbrev MilliVolt := Nat

/-- Source: DL 15/2022 [decreto] art. 3 g) (vigor 2026-08-28). «Baixa tensão»: effective voltage ≤ 1 kV. -/
def isBT (u : MilliVolt) : Bool := decide (u ≤ 1000000)

/-- Source: DL 15/2022 [decreto] art. 3 uu) (vigor 2026-08-28). «Média tensão»: > 1 kV and ≤ 45 kV. -/
def isMT (u : MilliVolt) : Bool := decide (1000000 < u ∧ u ≤ 45000000)

/-- Source: DL 15/2022 [decreto] art. 3 b) (vigor 2026-08-28). «Alta tensão»: > 45 kV and ≤ 110 kV. -/
def isAT (u : MilliVolt) : Bool := decide (45000000 < u ∧ u ≤ 110000000)

/-- Source: DL 15/2022 [decreto] art. 3 ww) (vigor 2026-08-28). «Muito alta tensão»: > 110 kV. -/
def isMAT (u : MilliVolt) : Bool := decide (110000000 < u)

/-- The four voltage definitions of art. 3 b), g), uu), ww) partition the voltages: exactly one holds. -/
theorem nivel_tensao_unico (u : Nat) :
    (isBT u).toNat + (isMT u).toNat + (isAT u).toNat + (isMAT u).toNat = 1 := by
  unfold isBT isMT isAT isMAT
  by_cases h1 : u ≤ 1000000
  · have h2 : ¬ (1000000 < u ∧ u ≤ 45000000) := by omega
    have h3 : ¬ (45000000 < u ∧ u ≤ 110000000) := by omega
    have h4 : ¬ (110000000 < u) := by omega
    simp [h1, h2, h3, h4]
  · by_cases h2 : u ≤ 45000000
    · have h2' : 1000000 < u ∧ u ≤ 45000000 := by omega
      have h3 : ¬ (45000000 < u ∧ u ≤ 110000000) := by omega
      have h4 : ¬ (110000000 < u) := by omega
      simp [h1, h2', h3, h4]
    · by_cases h3 : u ≤ 110000000
      · have h2' : ¬ (1000000 < u ∧ u ≤ 45000000) := by omega
        have h3' : 45000000 < u ∧ u ≤ 110000000 := by omega
        have h4 : ¬ (110000000 < u) := by omega
        simp [h1, h2', h3', h4]
      · have h2' : ¬ (1000000 < u ∧ u ≤ 45000000) := by omega
        have h3' : ¬ (45000000 < u ∧ u ≤ 110000000) := by omega
        have h4 : 110000000 < u := by omega
        simp [h1, h2', h3', h4]

/-- Source: DL 15/2022 [decreto] art. 3 h) (vigor 2026-08-28). «BTE»: supply in BT with contracted power above 41,4 kVA
(`pot` in VA). -/
def isBTE (u : MilliVolt) (pot : Nat) : Bool := isBT u && decide (41400 < pot)

/-- Source: DL 15/2022 [decreto] art. 3 i) (vigor 2026-08-28). «BTN»: supply in BT with contracted power ≤ 41,4 kVA
(`pot` in VA). -/
def isBTN (u : MilliVolt) (pot : Nat) : Bool := isBT u && decide (pot ≤ 41400)

/-- BTE and BTN split every BT supply exactly at 41,4 kVA (no gap, no overlap) and neither applies outside BT. -/
theorem bte_bten_partition (u : MilliVolt) (pot : Nat) :
    (isBT u = true → (isBTE u pot = !isBTN u pot)) ∧ (isBT u = false → isBTE u pot = false ∧ isBTN u pot = false) := by
  unfold isBTE isBTN
  constructor
  · intro h
    by_cases hp : pot ≤ 41400
    · have : ¬ (41400 < pot) := by omega
      simp [h, hp, this]
    · have : 41400 < pot := by omega
      simp [h, hp, this]
  · intro h; simp [h]

/-- Means of control of a company (inputs of art. 3 v)). -/
structure Controlo where
  capitalDetido : Nat
  capitalTotal : Nat
  votosDetidos : Nat
  votosTotal : Nat
  designaveis : Nat
  membrosTotal : Nat
  /-- "influência determinante" (judgment) -/
  influenciaDeterminante : Bool

/-- "mais de metade": strictly more than half. -/
def maisDeMetade (x total : Nat) : Bool := decide (total < 2 * x)

/-- Source: DL 15/2022 [decreto] art. 3 v) (vigor 2026-08-28). «Controlo»: determining influence leading directly to
(i) more than half of the share capital, or (ii) more than half of the votes, or (iii) the power to appoint more than
half of the management or supervisory body. -/
def controlo (c : Controlo) : Bool :=
  c.influenciaDeterminante &&
    (maisDeMetade c.capitalDetido c.capitalTotal || maisDeMetade c.votosDetidos c.votosTotal ||
      maisDeMetade c.designaveis c.membrosTotal)

/-- Exactly half of the capital, votes and designations never amounts to control. -/
theorem metade_exata_nao_controla (c : Controlo) (h1 : 2 * c.capitalDetido = c.capitalTotal)
    (h2 : 2 * c.votosDetidos = c.votosTotal) (h3 : 2 * c.designaveis = c.membrosTotal) :
    controlo c = false := by
  unfold controlo maisDeMetade
  simp [h1, h2, h3]

/-- Control needs the determining influence even if a majority is held. -/
theorem controlo_exige_influencia (c : Controlo) (h : c.influenciaDeterminante = false) : controlo c = false := by
  simp [controlo, h]

/-- Source: DL 15/2022 [decreto] art. 3 x) (vigor 2026-08-28). «Empresa horizontalmente integrada»: carries out at least
one SEN activity and also one not directly connected to the SEN. -/
def horizontalmenteIntegrada (exerceSEN exerceForaSEN : Bool) : Bool := exerceSEN && exerceForaSEN

/-- Source: DL 15/2022 [decreto] art. 3 y) (vigor 2026-08-28). «Empresa verticalmente integrada»: a company or group
under the control of the same person(s) that carries out at least one of transport/distribution and at least one of
production/commercialisation. -/
def verticalmenteIntegrada (mesmoControlo transporte distribuicao producao comercializacao : Bool) : Bool :=
  mesmoControlo && (transporte || distribuicao) && (producao || comercializacao)

/-- Characteristics changed by an alteration of a plant (inputs of art. 3 c)). -/
structure Alteracao where
  tecnologia : Bool
  combustivelOuFonte : Bool
  termicoOuHidro : Bool
  numeroGrupos : Bool
  caldeiras : Bool
  turbinas : Bool
  geradores : Bool

/-- Source: DL 15/2022 [decreto] art. 3 c) (vigor 2026-08-28). «Alteração substancial», reading D (disjunctive): any of
technology, fuel/primary source and, for thermal or hydro plants, number of generating groups, boilers, turbines or
generators changes. -/
def substancial (a : Alteracao) : Bool :=
  a.tecnologia || a.combustivelOuFonte ||
    (a.termicoOuHidro && (a.numeroGrupos || a.caldeiras || a.turbinas || a.geradores))

/-- Source: DL 15/2022 [decreto] art. 3 c) (vigor 2026-08-28). Reading C (conjunctive): all the listed characteristics
must change (technology, fuel/source and, for thermal/hydro, groups, boilers, turbines and generators). -/
def substancialConj (a : Alteracao) : Bool :=
  a.tecnologia && a.combustivelOuFonte &&
    (!a.termicoOuHidro || (a.numeroGrupos && a.caldeiras && a.turbinas && a.geradores))

/-- The conjunctive reading implies the disjunctive one. -/
theorem substancialConj_implies (a : Alteracao) (h : substancialConj a = true) : substancial a = true := by
  unfold substancialConj at h; unfold substancial
  simp at h; simp [h.1.1]

/-- The two readings of art. 3 c) differ: a change of technology alone is substantial under D, not under C. -/
theorem substancial_conj_strictly_stronger :
    ∃ a : Alteracao, substancial a = true ∧ substancialConj a = false :=
  ⟨⟨true, false, false, false, false, false, false⟩, by decide, by decide⟩

/-- Source: DL 15/2022 [decreto] art. 3 f) (vigor 2026-08-28). «Autoconsumidor»: a final consumer who produces renewable
energy for own consumption in installations in national territory; if non-domestic, those activities must not be the
main commercial or professional activity. -/
def autoconsumidor (consumidorFinal produzRenovavelProprio instalacoesEmPortugal domestico atividadePrincipal : Bool) : Bool :=
  consumidorFinal && produzRenovavelProprio && instalacoesEmPortugal && (domestico || !atividadePrincipal)

inductive Autoconsumo | nenhum | individual | coletivo
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 3 f) (vigor 2026-08-28). ACI when the self-consumption is confined to one electrical
installation of use (IU); ACC when it spans two or more IU. -/
def modalidade (nIU : Nat) : Autoconsumo := if nIU = 0 then .nenhum else if nIU = 1 then .individual else .coletivo

/-- Source: DL 15/2022 [decreto] art. 3 dd) (vigor 2026-08-28). «Energia excedente da produção para autoconsumo»: energy
produced by UPAC and neither consumed nor stored (never negative). -/
def excedente (produzida consumida armazenada : Nat) : Nat := produzida - consumida - armazenada

/-- If what is consumed and stored does not exceed the production, produced = consumed + stored + surplus. -/
theorem excedente_balanco (p c a : Nat) (h : c + a ≤ p) : c + a + excedente p c a = p := by
  unfold excedente; omega

/-- Source: DL 15/2022 [decreto] art. 3 ll) (vigor 2026-08-28). «Grau de eletrointensidade»: annual electricity
consumption divided by the gross value added, as the fraction (consumo, VAB); undefined when VAB = 0. -/
def grauEletrointensidade (consumoAnual vab : Nat) : Option (Nat × Nat) :=
  if vab = 0 then none else some (consumoAnual, vab)

/-- Primary energy source, as distinguished in art. 3 eee). -/
inductive Fonte | eolica | solar | hidrica | outra
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 3 eee) (vigor 2026-08-28). Percentage of the connection power taken as guaranteed
apparent power: wind and solar 10 %, hydro 30 %, otherwise 100 %. -/
def pctGarantida : Fonte → Nat
  | .eolica => 10
  | .solar => 10
  | .hidrica => 30
  | .outra => 100

/-- Source: DL 15/2022 [decreto] art. 3 eee) (vigor 2026-08-28). «Potência garantida aparente» of a plant with connection
power `lig` (VA), in units of 1/100 VA (so the percentage is exact). -/
def garantida100 (f : Fonte) (lig : Nat) : Nat := pctGarantida f * lig

/-- The guaranteed power never exceeds the connection power (in 1/100 VA: ≤ 100·lig). -/
theorem garantida_le (f : Fonte) (lig : Nat) : garantida100 f lig ≤ 100 * lig := by
  unfold garantida100 pctGarantida; cases f <;> simp <;> omega

/-- Wind and solar count for a tenth, hydro for three tenths of what any other source of the same connection power counts. -/
theorem garantida_ordem (lig : Nat) :
    garantida100 .solar lig ≤ garantida100 .hidrica lig ∧ garantida100 .hidrica lig ≤ garantida100 .outra lig := by
  unfold garantida100 pctGarantida
  constructor <;> exact Nat.mul_le_mul_right _ (by decide)

/-- Active and apparent power (kW, kVA). -/
structure Pot where
  kw : Nat
  kva : Nat

/-- Source: DL 15/2022 [decreto] art. 3 fff) (vigor 2026-08-28). «Potência instalada»: for solar plants and battery
storage, the nominal output power of the inverters (kW and kVA); otherwise that of the generating equipment. -/
def potenciaInstalada (solarOuBaterias : Bool) (inversores equipamentos : Pot) : Pot :=
  if solarOuBaterias then inversores else equipamentos

/-- Source: DL 15/2022 [decreto] art. 3 ccc) (vigor 2026-08-28). «Potência adicional»: installed power minus connection
power (may be negative; the statute does not say it is floored). -/
def potenciaAdicional (instalada ligacao : Nat) : Int := (instalada : Int) - ligacao

theorem potenciaAdicional_pos_iff (i l : Nat) : 0 < potenciaAdicional i l ↔ l < i := by
  unfold potenciaAdicional; omega

/-- Source: DL 15/2022 [decreto] art. 3 sss) (vigor 2026-08-28). «Sobre-equipamento»: an alteration
of a plant of renewable sources raising installed power with more generators or inverters, up to
50 % of the connection power of the initial production licence (`aumento` is the total increase, in
the same unit). -/
def sobreEquipamento (renovavel maisEquipamento : Bool) (aumento ligacaoInicial : Nat) : Bool :=
  renovavel && maisEquipamento && decide (0 < aumento) && decide (2 * aumento ≤ ligacaoInicial)

/-- A sobre-equipamento never has an increase beyond half the initial connection power. -/
theorem sobreEquipamento_limite (r m : Bool) (a l : Nat) (h : sobreEquipamento r m a l = true) :
    2 * a ≤ l := by
  simp [sobreEquipamento] at h; exact h.2

-- the same addition of 10 to 100, to a gas plant and to a renewable one
example : sobreEquipamento false true 10 100 = false ∧
    sobreEquipamento true true 10 100 = true := by
  decide

/-- Source: DL 15/2022 [decreto] art. 3 lll) (vigor 2026-08-28). «Reequipamento»: total or partial replacement of the
generating equipment of a renewable plant without changing its implantation area. -/
def reequipamento (renovavel substituiEquipamento alteraArea : Bool) : Bool :=
  renovavel && substituiEquipamento && !alteraArea

/-! ## Art. 15 — Plataforma eletrónica -/

inductive Procedimento
  | licencaProducao | licencaExploracao | registoProducao | comunicacaoPrevia | contraordenacao | outro
  deriving DecidableEq, Repr

inductive Canal | plataforma | correioEletronico
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 15 n.º 1 (vigor 2026-08-28). Procedures processed through the platform: production
and operating licences, registration of production units, prior communication; processes of contraordenação are excluded. -/
def tramitacaoInformatica : Procedimento → Bool
  | .licencaProducao | .licencaExploracao | .registoProducao | .comunicacaoPrevia => true
  | _ => false

/-- Source: DL 15/2022 [decreto] art. 15 n.º 8 (vigor 2026-08-28). Channel used for a platform procedure: the platform, or
e-mail to the licensing entity when the platform is unavailable (temporarily or until it enters into operation). -/
def canalTramitacao (p : Procedimento) (plataformaDisponivel : Bool) : Option Canal :=
  if tramitacaoInformatica p then some (if plataformaDisponivel then .plataforma else .correioEletronico) else none

/-- Source: DL 15/2022 [decreto] art. 15 n.º 9 (vigor 2026-08-28). Last day for the DGEG to insert in the platform what was
delivered by e-mail: five days after the unavailability ends (`cessacao` is the day number). -/
def prazoInsercao (C : Cal) (cessacao : Nat) : Nat := cpaEnd C false cessacao 5

theorem prazoInsercao_ge (C : Cal) (c : Nat) : c + 5 ≤ prazoInsercao C c := cpa_ge_cont C c 5

/-- Source: DL 15/2022 [decreto] art. 15 n.º 6 (vigor 2026-08-28). Notification goes through the Serviço Público de
Notificações Eletrónicas when the notified person or their representative has joined it; this includes contraordenação
processes, although those are outside the platform of n.º 1. -/
def notificaPorSPNE (aderiuNotificando aderiuMandatario : Bool) : Bool := aderiuNotificando || aderiuMandatario

/-- Contraordenação processes are outside the platform (n.º 1) but are notified through the SPNE (n.º 6) whenever the
person has joined it: the two numbers address different things, with no conflict. -/
theorem contraordenacao_fora_plataforma_mas_spne :
    tramitacaoInformatica .contraordenacao = false ∧ notificaPorSPNE true false = true := by decide

/-! ## Art. 16 — Gestor do procedimento -/

/-- Source: DL 15/2022 [decreto] art. 16 n.º 4 (vigor 2026-08-28). Until the platform is operating, the DGEG informs the
applicant of the procedure manager within five days of the submission (`apresentacao` day number); once the platform
operates the proof of submission itself carries the identification (n.º 3), so no such deadline exists. -/
def prazoInformarGestor (C : Cal) (plataformaEmFuncionamento : Bool) (apresentacao : Nat) : Option Nat :=
  if plataformaEmFuncionamento then none else some (cpaEnd C false apresentacao 5)

/-- Source: DL 15/2022 [decreto] art. 16 n.º 3 (vigor 2026-08-28). The electronic proof of submission must contain the
manager's identification and the place, hours and means by which he can be contacted. -/
def comprovativoCompleto (identificacao lugar horario forma : Bool) : Bool :=
  identificacao && lugar && horario && forma

theorem prazoGestor_ge (C : Cal) (a : Nat) : ∃ d, prazoInformarGestor C false a = some d ∧ a + 5 ≤ d :=
  ⟨_, rfl, cpa_ge_cont C a 5⟩

/-! ## Art. 26 — Consulta ao operador da rede e ao gestor global -/

/-- Business days elapsed after day `a` up to and including day `b`. -/
def decorridos (C : Cal) (a b : Nat) : Nat := (List.range (b - a)).countP (fun i => C.biz (a + 1 + i))

/-- Source: DL 15/2022 [decreto] art. 26 n.º 3 (vigor 1900-01-01). A request for clarifications is in time when made within
10 days after receipt of the request for an opinion. -/
def pedidoEsclarecimentoNoPrazo (C : Cal) (rececao pedido : Nat) : Bool :=
  decide (rececao ≤ pedido) && decide (pedido ≤ cpaEnd C false rececao 10)

/-- Source: DL 15/2022 [decreto] art. 26 n.ºs 2 e 3 (vigor 1900-01-01). Last day of the opinion: 20 days from receipt; a
timely request for clarifications (`some (pedido, resposta)`: day asked, day the licensing entity answered) suspends the
period until the answer, the days already elapsed still counting.

A timely request still unanswered has no value here: the period is suspended and has no last day
yet, and `none` would read as no request made. -/
def prazoParecer (C : Cal) (rececao : Nat) (esclarecimento : Option (Nat × Nat)) : Nat :=
  match esclarecimento with
  | none => cpaEnd C false rececao 20
  | some (pedido, resposta) =>
    if pedidoEsclarecimentoNoPrazo C rececao pedido && decide (pedido ≤ resposta) then
      cpaEnd C false resposta (20 - decorridos C rececao pedido)
    else cpaEnd C false rececao 20

theorem parecer_sem_pedido (C : Cal) (r : Nat) : prazoParecer C r none = cpaEnd C false r 20 := rfl

/-- The licensing entity's answer is not time-limited in art. 26: for any day `N` there is a timely request answered at
`N` and the opinion period then ends no earlier than `N`. -/
theorem parecer_ilimitado (C : Cal) (r N : Nat) :
    N ≤ prazoParecer C r (some (r, max N r)) := by
  have h10 : r + 10 ≤ cpaEnd C false r 10 := cpa_ge_cont C r 10
  have hp : pedidoEsclarecimentoNoPrazo C r r = true := by
    simp [pedidoEsclarecimentoNoPrazo]; omega
  have hle : r ≤ max N r := Nat.le_max_right _ _
  have := cpa_ge_cont C (max N r) (20 - decorridos C r r)
  have hN : N ≤ max N r := Nat.le_max_left _ _
  unfold prazoParecer
  simp [hp, hle]
  omega

/-! ## Art. 27 — Critérios gerais da licença de produção -/

/-- Source: DL 15/2022 [decreto] art. 27 n.º 1 c) (vigor 1900-01-01). The quota is measured at 31 December of the year
before the application. -/
def dataReferenciaQuota (pedido : Date) : Date := ⟨pedido.y - 1, 12, 31⟩

/-- How a plant (or title) is attributed to the applicant (art. 27 n.º 3). -/
inductive Relacao | proprio | dominadaDireta | dominadaIndireta | grupo
  deriving DecidableEq, Repr

/-- A plant or an effective prior-control title counted for the MIBEL share. -/
structure Item where
  relacao : Relacao
  /-- participation in milli-percent, used only when `relacao = dominadaIndireta` -/
  participacao : Nat
  fonte : Fonte
  /-- connection power in VA -/
  potLigacaoVA : Nat

/-- Share of an installation (a) attributed to the applicant, in milli-percent. -/
def fatorMilli (i : Item) : Nat :=
  match i.relacao with
  | .dominadaIndireta => i.participacao
  | _ => 100000

/-- Source: DL 15/2022 [decreto] art. 27 n.º 3 a) (vigor 1900-01-01). Contribution of one
installation: guaranteed apparent power times the attributed share (unit 10^-7 VA). -/
def contribuicao (i : Item) : Nat := garantida100 i.fonte i.potLigacaoVA * fatorMilli i

/-- Source: DL 15/2022 [decreto] art. 27 n.º 3 b) (vigor 1900-01-01). Contribution of one effective
prior-control title: in full (100000 milli-percent), whatever the relation; same unit. -/
def contribuicaoTitulo (i : Item) : Nat := garantida100 i.fonte i.potLigacaoVA * 100000

/-- Unit factor: 100 (percentages of art. 3 eee)) × 100000 (milli-percent). -/
def ESCALA : Nat := 10000000

/-- Source: DL 15/2022 [decreto] art. 27 n.º 3 a), b) (vigor 1900-01-01). Capacity attributed to the
applicant: installations (a) plus effective prior-control titles, operating or not (b). -/
def detido (instalacoes titulos : List Item) : Nat :=
  (instalacoes.map contribuicao).sum + (titulos.map contribuicaoTitulo).sum

/-- Source: DL 15/2022 [decreto] art. 27 n.º 3 b) (vigor 1900-01-01). Reading not taken: the
proportion of a) also applies to the titles of b). -/
def detidoProporcional (instalacoes titulos : List Item) : Nat :=
  (instalacoes.map contribuicao).sum + (titulos.map contribuicao).sum

/-- Literal reading: a plant listed both as installation and as still-effective title is counted in
both. -/
theorem detido_duplicado (i : Item) : detido [i] [i] = contribuicao i + contribuicaoTitulo i := by
  simp [detido]

theorem contribuicao_le_titulo (i : Item) (h : i.participacao ≤ 100000) :
    contribuicao i ≤ contribuicaoTitulo i := by
  unfold contribuicao contribuicaoTitulo fatorMilli
  apply Nat.mul_le_mul_left
  split <;> omega

theorem proporcional_le_detido (instalacoes titulos : List Item)
    (h : ∀ i ∈ titulos, i.participacao ≤ 100000) :
    detidoProporcional instalacoes titulos ≤ detido instalacoes titulos := by
  unfold detidoProporcional detido
  apply Nat.add_le_add_left
  induction titulos with
  | nil => simp
  | cons a l ih =>
    simp only [List.map_cons, List.sum_cons]
    exact Nat.add_le_add (contribuicao_le_titulo a (h a List.mem_cons_self))
      (ih fun i hi => h i (List.mem_cons_of_mem _ hi))

/-- Source: DL 15/2022 [decreto] art. 27 n.º 1 c) (vigor 1900-01-01). The share of MIBEL production capacity must not be
above 40 % (`total` is the MIBEL capacity in VA; 40 % exactly is allowed). -/
def quotaAdmissivel (det total : Nat) : Bool := decide (100 * det ≤ 40 * (total * ESCALA))

-- a title of 1 000 VA, 30 % indirect participation, MIBEL capacity of 2 000 VA: 50 % or 15 %
example :
    let titulo : Item := ⟨.dominadaIndireta, 30000, .outra, 1000⟩
    detido [] [titulo] = 1000 * ESCALA ∧ detidoProporcional [] [titulo] = 300 * ESCALA ∧
      quotaAdmissivel (detido [] [titulo]) 2000 = false ∧
      quotaAdmissivel (detidoProporcional [] [titulo]) 2000 = true := by
  decide

/-- Source: DL 15/2022 [decreto] art. 27 n.º 4 (vigor 1900-01-01). A licence may be granted to an applicant above 40 % only if,
by the grant of the operating licence, capacity (`desinvestido`, same unit as `det`) is closed or sold so as not to exceed
the quota; reading F (fixed denominator). With `desinvestido = 0` this is the plain n.º 1 c) test. -/
def licencaAtribuivel (det total desinvestido : Nat) : Bool := quotaAdmissivel (det - desinvestido) total

theorem sem_desinvestimento (det total : Nat) : licencaAtribuivel det total 0 = quotaAdmissivel det total := by
  simp [licencaAtribuivel]

/-- Smallest divestment that brings a holding back to 40 %. -/
def desinvestimentoMinimo (det total : Nat) : Nat := det - (40 * (total * ESCALA)) / 100

theorem desinvestimentoMinimo_iff (det total d : Nat) :
    licencaAtribuivel det total d = true ↔ desinvestimentoMinimo det total ≤ d := by
  unfold licencaAtribuivel quotaAdmissivel desinvestimentoMinimo
  simp only [decide_eq_true_eq]
  omega

/-- Source: DL 15/2022 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Reading E: closed capacity also leaves the denominator. -/
def quotaAposFecho (det total fechado : Nat) : Bool :=
  decide (100 * (det - fechado) ≤ 40 * (total * ESCALA - fechado))

/-- Reading E is at least as demanding as reading F. -/
theorem fecho_implica_fixo (det total d : Nat) (hd : d ≤ det) (ht : d ≤ total * ESCALA)
    (h : quotaAposFecho det total d = true) : licencaAtribuivel det total d = true := by
  unfold quotaAposFecho at h; unfold licencaAtribuivel quotaAdmissivel
  simp only [decide_eq_true_eq] at *
  omega

/-- ... and strictly: with a MIBEL total of 100 (VA) and a holding of 50 %, selling 10 % brings the quota to 40 % under F,
but closing 10 % leaves 40/90 > 40 % under E. -/
theorem fixo_nao_implica_fecho :
    ∃ det total d, d ≤ det ∧ d ≤ total * ESCALA ∧ licencaAtribuivel det total d = true ∧
      quotaAposFecho det total d = false :=
  ⟨500000000, 100, 100000000, by decide, by decide, by decide, by decide⟩

/-- Source: DL 15/2022 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Receiving capacity at the Sines node reserved for local
use of renewable energy, in MW. -/
def reservaSinesMW : Nat := 800

/-- Source: DL 15/2022 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Receiving capacity at Sines left outside the reserve
(reading: the 800 MW are set aside from the total). -/
def capacidadeSinesForaReserva (totalMW : Nat) : Nat := totalMW - reservaSinesMW

theorem sines_balanco (t : Nat) (h : reservaSinesMW ≤ t) : capacidadeSinesForaReserva t + reservaSinesMW = t := by
  unfold capacidadeSinesForaReserva reservaSinesMW at *; omega

/-! ## Art. 28 — Decisão do pedido de licença de produção -/

/-- Last of the end dates of the consulted entities' opinion periods ("final do prazo de pronúncia
das entidades consultadas"). The list is never empty, the network operator always being consulted
(art. 26 n.º 1): the 0 of `[]` is not a date. -/
def fimPronuncia (fins : List Nat) : Nat := fins.foldr max 0

theorem fimPronuncia_ge (fins : List Nat) (x : Nat) (h : x ∈ fins) : x ≤ fimPronuncia fins := by
  induction fins with
  | nil => simp at h
  | cons a l ih =>
    simp only [fimPronuncia, List.foldr_cons] at *
    rcases List.mem_cons.mp h with rfl | h'
    · exact Nat.le_max_left _ _
    · exact Nat.le_trans (ih h') (Nat.le_max_right _ _)

/-- Source: DL 15/2022 [decreto] art. 28 n.º 1 (vigor 1900-01-01). The licensing entity decides within 30 days from the end of
the opinion period of the consulted entities. -/
def prazoDecisao (C : Cal) (fins : List Nat) : Nat := cpaEnd C false (fimPronuncia fins) 30

theorem prazoDecisao_ge (C : Cal) (fins : List Nat) (x : Nat) (h : x ∈ fins) : x + 30 ≤ prazoDecisao C fins :=
  Nat.le_trans (Nat.add_le_add_right (fimPronuncia_ge fins x h) 30) (cpa_ge_cont C _ 30)

/-- What was done in a decision on a production licence. -/
structure DecisaoLP where
  dia : Nat
  projetoDesfavoravel : Bool
  audienciaPrevia : Bool
  indeferida : Bool
  fundamentoInformado : Bool
  notificadoRequerente : Bool
  notificadoOperadorRede : Bool
  notificadoGestorGlobal : Bool
  notificadasIntervenientes : Bool
  publicitadaSitio : Bool

/-- Source: DL 15/2022 [decreto] art. 28 n.ºs 1 a 4 (vigor 1900-01-01). A decision is regular when taken within 30 days of
the end of the opinion period, after hearing the interested party if the draft was unfavourable (CPA), with the grounds
given if the application is refused, and notified to the applicant, the network operator, the global manager and the other
entities involved and published on the entity's website. -/
def decisaoConforme (C : Cal) (fins : List Nat) (d : DecisaoLP) : Bool :=
  decide (d.dia ≤ prazoDecisao C fins) &&
  (!d.projetoDesfavoravel || d.audienciaPrevia) &&
  (!d.indeferida || d.fundamentoInformado) &&
  d.notificadoRequerente && d.notificadoOperadorRede && d.notificadoGestorGlobal &&
  d.notificadasIntervenientes && d.publicitadaSitio

/-! ## Art. 29 — Conteúdo da licença de produção -/

/-- Elements present in a production licence. -/
structure ConteudoLicenca where
  titular : Bool
  caracteristicas : Bool
  pontoRececaoEPotencias : Bool
  /-- the installation is a UPAC -/
  upac : Bool
  cpeIndicado : Bool
  mencaoDependenciaCPE : Bool
  descricaoLigacao : Bool
  regimeRemuneracao : Bool
  prazoInicioExploracao : Bool

/-- Source: DL 15/2022 [decreto] art. 29 n.º 1 a)–g) (vigor 1900-01-01). Minimum content: holder, characteristics, reception
point and powers, connection works, remuneration regime, start-of-operation period; for a UPAC the CPE or the express
statement that the operating licence depends on it. (Item h), "outras obrigações ... eventualmente", is optional.) -/
def conteudoMinimo (c : ConteudoLicenca) : Bool :=
  c.titular && c.caracteristicas && c.pontoRececaoEPotencias &&
  (!c.upac || c.cpeIndicado || c.mencaoDependenciaCPE) &&
  c.descricaoLigacao && c.regimeRemuneracao && c.prazoInicioExploracao

/-- Documents annexed to the production licence. -/
structure AnexosLicenca where
  tituloReserva : Bool
  licencasEPareceres : Bool
  caucaoLiberacaoIdentificada : Bool
  esquemaUnifilar : Bool

/-- Source: DL 15/2022 [decreto] art. 29 n.º 4 a)–d) (vigor 1900-01-01). All four annexes are required. -/
def anexosCompletos (a : AnexosLicenca) : Bool :=
  a.tituloReserva && a.licencasEPareceres && a.caucaoLiberacaoIdentificada && a.esquemaUnifilar

/-- Source: DL 15/2022 [decreto] art. 29 n.º 4 c) (vigor 1900-01-01). Part of the guarantee released: one third of the
initial value (whole cents, floor). -/
def caucaoLibertada (inicial : Nat) : Nat := inicial / 3

/-- Source: DL 15/2022 [decreto] art. 29 n.º 4 c) (vigor 1900-01-01). Guarantee kept until entry into operation. -/
def caucaoMantida (inicial : Nat) : Nat := inicial - caucaoLibertada inicial

theorem caucao_libertada_mais_mantida (c : Nat) : caucaoLibertada c + caucaoMantida c = c := by
  unfold caucaoMantida caucaoLibertada; omega

/-- At least two thirds of the guarantee stay. -/
theorem caucao_mantida_dois_tercos (c : Nat) : 2 * c ≤ 3 * caucaoMantida c := by
  unfold caucaoMantida caucaoLibertada; omega

/-- Agrees with the figure used for art. 13 n.º 15 in `Law.Energia.SEN` (same one-third reduction). -/
theorem caucao_mantida_eq_SEN (c : Nat) : caucaoMantida c = Law.Energia.SEN.caucaoAposLP c := rfl

/-! ## Art. 31 — Direitos e deveres do titular -/

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) i) (vigor 1900-01-01). The date the text names for
month `mes` of `ano`: the 15th of the following month. -/
def dataNominalMensal (ano mes : Nat) : Date :=
  if mes = 12 then ⟨ano + 1, 1, 15⟩ else ⟨ano, mes + 1, 15⟩

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) ii) (vigor 1900-01-01). The date the text names
for civil year `ano`: the end of March of the following year. -/
def dataNominalAnual (ano : Nat) : Date := ⟨ano + 1, 3, 31⟩

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) i) (vigor 1900-01-01). Last day for the monthly
data: `dataNominalMensal`, passed from a Sunday or holiday to the next working day
(CC art. 279 e)). -/
def prazoDadosMensais (ano mes : Nat) : Date := passaFim (dataNominalMensal ano mes)

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) ii) (vigor 1900-01-01). Last day for the annual
data: `dataNominalAnual`, passed from a Sunday or holiday to the next working day
(CC art. 279 e)). -/
def prazoDadosAnuais (ano : Nat) : Date := passaFim (dataNominalAnual ano)

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) (vigor 1900-01-01). Monthly report sent in time. -/
def envioMensalTempestivo (ano mes : Nat) (entrega : Date) : Bool := decide (entrega ≤ prazoDadosMensais ano mes)

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 h) (vigor 1900-01-01). Annual report sent in time. -/
def envioAnualTempestivo (ano : Nat) (entrega : Date) : Bool := decide (entrega ≤ prazoDadosAnuais ano)

theorem dim_bounds (y m : Nat) : 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

theorem dataNominalMensal_valida (ano mes : Nat) (h : 1 ≤ mes ∧ mes ≤ 12) :
    (dataNominalMensal ano mes).valid = true := by
  unfold dataNominalMensal Date.valid
  by_cases h12 : mes = 12
  · simp [h12, Date.daysInMonth]
  · have := dim_bounds ano (mes + 1)
    simp [h12]; omega

/-- The named date always falls after the month it refers to (including December → January). -/
theorem dataNominalMensal_apos_mes (ano mes : Nat) (h : 1 ≤ mes ∧ mes ≤ 12) :
    (⟨ano, mes, Date.daysInMonth ano mes⟩ : Date) < dataNominalMensal ano mes := by
  unfold dataNominalMensal
  show Date.key _ < Date.key _
  have hd := (dim_bounds ano mes).2
  by_cases h12 : mes = 12
  · subst h12
    simp [Date.key]; omega
  · simp [h12, Date.key]; omega

-- 15 February 2026 is a Sunday and 31 March 2024 is Easter Sunday: both ends pass to the Monday
example : [16, 17].map (fun d => envioMensalTempestivo 2026 1 ⟨2026, 2, d⟩) = [true, false] ∧
    [1, 2].map (fun d => envioAnualTempestivo 2023 ⟨2024, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Kinds of installation of art. 31 n.º 2 n). -/
inductive Instalacao | centroEletroprodutor | armazenamento | upac
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 n) (vigor 1900-01-01). The communication channels allowing the global manager to
adjust injected active power are required for plants and storage with installed power above 1 MW (`potKW`) and for UPAC
expecting to inject a surplus above 1 MVA (`excedenteKVA`). -/
def exigeCanalAjustePotencia (i : Instalacao) (potKW excedenteKVA : Nat) : Bool :=
  match i with
  | .upac => decide (1000 < excedenteKVA)
  | _ => decide (1000 < potKW)

/-- Exactly 1 MW (or 1 MVA) is outside the obligation: "superior a". -/
theorem exatamente_1MW_isento (i : Instalacao) : exigeCanalAjustePotencia i 1000 1000 = false := by
  cases i <;> decide

/-- Source: DL 15/2022 [decreto] art. 31 n.º 1 c) (vigor 1900-01-01). The holder may set up direct lines to supply final clients
when supply through the RESP is not possible or when, in the licensing entity's assessment (judgment input), it is
technically and economically more advantageous for the SEN. -/
def linhaDiretaPermitida (viaRESPImpossivel maisVantajosaParaSEN : Bool) : Bool :=
  viaRESPImpossivel || maisVantajosaParaSEN

/-- Source: DL 15/2022 [decreto] art. 31 n.º 2 e) (vigor 1900-01-01). Period to start operation: the one fixed in the production
licence or, if none, the one in the decreto-lei (`legal`, outside this batch). -/
def prazoInicioExploracao (fixadoNaLicenca : Option Nat) (legal : Nat) : Nat := fixadoNaLicenca.getD legal

theorem licenca_prevalece (p legal : Nat) : prazoInicioExploracao (some p) legal = p := rfl

end Law.Acts.DL_15_2022.P001
