import Law.Common
import Law.Prazos.Counting

/-!
# Varios, batch 1833

Articles formalized (24, none triaged):
* DL 159/2012 (coastal-zone plans) arts. 2 (metric definitions: orla costeira 500 m / batimétrica 30 m, zona
  costeira 2 km, perigosidade = intensidade × probabilidade), 8 (zona terrestre de proteção 500 m, up to 1000 m),
  21 (sanções acessórias, suspension ≤ 2 years), 22 (60/15/15/10 split of coimas), 23 (sanctioning competence by
  alínea of art. 19 n.º 1).
* DRR 10/2013/M (BEP-RAM) arts. 9 (mandatory registration, 2.º dia útil, 5 dias úteis, 90 days), 14 (start-up
  within 3 months).
* DN 551/94 (industrial-property incentive) arts. 2, 5, 9, 11.
* Lei 94/2015 (funding of the AHB) arts. 4 (n.ºs 4–7; the formula of n.º 2 is "ver documento original" and is a
  parameter), 5, 8, 9, 12.
* Portaria 170-A/2020 (incentivo à normalização) arts. 5, 6, 8, 8-B, 9.
* DL 138/90 (price display) arts. 2, 4.  DL 269/98 [decreto] art. 1 (15 000 € ceiling).

Modelling choices and readings:
* Distances in metres (`Nat`); money in cents; rates in milli-percent; the DN 551/94 amounts stay in *contos*
  (no conversion to euros is in the text).  Business days: `Law.Prazos.addC C.biz`, day numbers as in
  `Law.Prazos`.  Judgment inputs ("justifique", "gravidade", "adequados") are `Bool` inputs.
* DN 551/94 art. 9 n.º 2 "majoradas em 5 %": two readings, +5 points (60 % → 65 %) or relative (60 % → 63 %);
  both are defined and `majoracao_readings_differ` shows they differ for every base rate.  We use the points
  reading in `incentivo`.
* Portaria 170-A/2020 art. 5 n.ºs 2–3: proportional reduction by days; a month is taken as `dm` days (30 in the
  theorems; the text gives no month length).
* Lei 94/2015 art. 4: the order of n.º 6 (−5 %/+10 % band) and n.º 7 (110 % for agrupamentos) is not stated; we
  apply 110 % to the formula and then the band (`dotacaoAgrupamento`); `agrupamento_order_matters` shows the two
  orders differ.

Notes (not findings):
* Lei 94/2015 art. 4 n.º 6 measures the variation "por reporte ao montante atribuído no ano precedente"; for an AHB
  (or a new agrupamento) with no amount in the previous year the band, read literally, collapses to 0
  (`banda_prev_zero`).  The text gives no rule for that case; flagged for the reviewer, not claimed as a finding.
* DN 551/94 art. 9 n.º 1 a)–b) grant 70 %, above the 2/3 ceiling of n.º 4; the ceiling binds whenever the relevant
  applications are (almost) the whole investment (`teto_dois_tercos_corta`).  Harmless: the relevant applications
  of art. 8 are normally a subset of the investment.
* Portaria 170-A/2020 art. 5: the phased modality b) (2 RMMG) pays less than the lump sum a) (1 RMMG) for any
  application period under 45 days (`modalidade_b_melhor_iff`).
* DL 159/2012 art. 23 n.º 2 names the "Direção-Geral da Autoridade Marítima" and n.º 4 the "Autoridade Marítima
  Nacional"; treated as distinct inputs.  Art. 22 ends with ";" after d) (DB artefact).
* Portaria 170-A/2020 art. 8 n.º 2 suspends "os prazos" of n.º 1, including ii), which already runs from the day
  after the last day of the measures; harmless.
* Lei 94/2015 art. 12 is spent (2015 funding; Ri rule until 2016-12-31) but formalized as written.

Left out: the formula itself (Lei 94/2015 art. 4 n.º 2), the annex risk weights, the art. 19/20 contents of
DL 159/2012 and the art. 5 n.º 1 alíneas of DRR 10/2013/M (not in this batch; referred to by letter only).
-/

namespace Law.Acts.Varios.P1833
open Law Law.Date
open Law.Prazos (Cal addC addC_add addC_mono_s addC_mono_k addMonths)

/-! ## DL 159/2012 -/

/-- A point near the coast: on land, its horizontal distance (m) from the line limiting the margin
(`inMargin` if it is in the margin itself) and from the linha de costa; at sea, its depth (m) and whether it is
inside territorial waters. -/
inductive CoastPoint where
  | land (inMargin : Bool) (fromMarginLine : Nat) (fromCoastLine : Nat)
  | sea (depth : Nat) (inTerritorialWaters : Bool)

/-- Source: DL 159/2012 [decreto] art. 2 g) (vigor 1900-01-01). Orla costeira: from the margin up to 500 m landward,
and seaward up to the 30 m bathymetric line. -/
def orlaCosteira : CoastPoint → Bool
  | .land inM d _ => inM || decide (d ≤ 500)
  | .sea depth _ => decide (depth ≤ 30)

/-- Source: DL 159/2012 [decreto] art. 2 l) (vigor 1900-01-01). Zona costeira: 2 km landward from the linha da
máxima preia-mar de águas vivas equinociais (the linha de costa, d)), seaward to the limit of territorial waters. -/
def zonaCosteira : CoastPoint → Bool
  | .land _ _ dc => decide (dc ≤ 2000)
  | .sea _ tw => tw

/-- Source: DL 159/2012 [decreto] art. 2 h) (vigor 1900-01-01). Perigosidade = intensity × probability of
occurrence (both in the user's units). -/
def perigosidade (intensidade probabilidade : Nat) : Nat := intensidade * probabilidade

/-- With a margin `w` m wide, a land point of the orla costeira lies in the zona costeira iff `w + 500 ≤ 2000`
(taking the linha de costa as the inner edge of the margin, so `fromCoastLine = w + fromMarginLine`). -/
theorem orla_in_zona_iff (w : Nat) :
    (∀ d, orlaCosteira (.land false d (w + d)) = true → zonaCosteira (.land false d (w + d)) = true)
      ↔ w ≤ 1500 := by
  constructor
  · intro h
    have := h 500 (by simp [orlaCosteira])
    simp [zonaCosteira] at this; omega
  · intro hw d hd
    simp [orlaCosteira, zonaCosteira] at *; omega

/-- Source: DL 159/2012 [decreto] art. 8 n.ºs 1–2 (vigor 1900-01-01). Admissible width of the strip of the zona
terrestre de proteção: 500 m, or adjusted up to 1000 m when it is justified to include fundamental biophysical
systems (dunes, fossil cliffs, lagoons, estuaries, salt marshes…). -/
def larguraAdmissivel (justificado : Bool) (w : Nat) : Bool :=
  decide (w = 500) || (justificado && decide (500 ≤ w) && decide (w ≤ 1000))

/-- Source: DL 159/2012 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A land point is in the zona terrestre de
proteção (strip width `w`): in the margin, or within `w` m (horizontal) of the line limiting the margin. -/
def zonaTerrestreProtecao (w : Nat) : CoastPoint → Bool
  | .land inM d _ => inM || decide (d ≤ w)
  | .sea _ _ => false

/-- Any admissible strip contains the land part of the orla costeira (500 m from the margin). -/
theorem protecao_contem_orla (j : Bool) (w : Nat) (hw : larguraAdmissivel j w = true) (inM : Bool) (d dc : Nat)
    (h : orlaCosteira (.land inM d dc) = true) : zonaTerrestreProtecao w (.land inM d dc) = true := by
  cases j <;> cases inM <;> simp [larguraAdmissivel, orlaCosteira, zonaTerrestreProtecao] at * <;> omega

/-- Accessory sanctions of DL 159/2012 art. 21. -/
structure SancoesAcessorias where
  privacaoSubsidios : Bool
  perdaEquipamentos : Bool
  suspensaoMeses : Nat          -- 0 = none
  encerramento : Bool

/-- Source: DL 159/2012 [decreto] art. 21 (vigor 1900-01-01). Accessory sanctions are lawful when applied together
with a coima, justified by the gravity and the agent's fault (`justificadas`), with a suspension of authorisations
of at most two years and closure only of an establishment whose operation needs administrative authorisation. -/
def sancoesValidas (comCoima justificadas estabSujeitoAutorizacao : Bool) (s : SancoesAcessorias) : Bool :=
  let alguma := s.privacaoSubsidios || s.perdaEquipamentos || decide (0 < s.suspensaoMeses) || s.encerramento
  !alguma || (comCoima && justificadas && decide (s.suspensaoMeses ≤ 24)
              && (!s.encerramento || estabSujeitoAutorizacao))

/-- Source: DL 159/2012 [decreto] art. 22 a)–d) (vigor 1900-01-01). Shares (milli-percent) of the proceeds of the
coimas of art. 20: State 60 %, instructing entity 15 %, entity that drew up the auto 15 %, Fundo de Proteção dos
Recursos Hídricos 10 %. -/
def quotaEstado : Rate := 60000
def quotaInstrutora : Rate := 15000
def quotaAutuante : Rate := 15000
def quotaFundo : Rate := 10000

theorem quotas_somam_100 : quotaEstado + quotaInstrutora + quotaAutuante + quotaFundo = 100000 := by decide

/-- Source: DL 159/2012 [decreto] art. 22 b)–c) (vigor 1900-01-01). Share (in 10⁻⁵ cent) of a coima `c` received by
an entity that instructs and/or drew up the auto: 15 % per role, so 30 % when it did both. -/
def quotaEntidade (c : Cents) (instruiu autuou : Bool) : Int :=
  (if instruiu then scaled c quotaInstrutora else 0) + (if autuou then scaled c quotaAutuante else 0)

theorem quota_dupla (c : Cents) : quotaEntidade c true true = c * 30000 := by
  simp [quotaEntidade, scaled, quotaInstrutora, quotaAutuante]; omega

/-- Alíneas of DL 159/2012 art. 19 n.º 1 (contents not in this batch). -/
inductive Al19 where | a | b | c | d | e
  deriving DecidableEq, Repr

inductive Entidade where
  | rjigt104   -- entities of art. 104 of the RJIGT
  | apa
  | dgamLocal  -- local organs of the Direção-Geral da Autoridade Marítima
  | portuaria  -- entity competent for the port-administration area
  | amnLocal   -- local organs of the Autoridade Marítima Nacional
  deriving DecidableEq, Repr

/-- Source: DL 159/2012 [decreto] art. 23 n.ºs 1–4 (vigor 2015-07-14). Entities competent to instruct and apply
the coima for an infraction of art. 19 n.º 1 alínea `x`, committed (`areaPortuaria`) or not in an area of a port
administration. -/
def competentes (x : Al19) (areaPortuaria : Bool) : List Entidade :=
  match x with
  | .a => [.rjigt104]
  | .b | .c | .d => [.apa, .dgamLocal] ++ (if areaPortuaria then [.portuaria] else [])
  | .e => [.amnLocal]

/-- Source: DL 159/2012 [decreto] art. 23 n.º 5 (vigor 2015-07-14). The entity that drew up the auto keeps the case only if it
is competent; otherwise it must send it to a competent one. -/
def deveRemeter (autuante : Entidade) (x : Al19) (areaPortuaria : Bool) : Bool :=
  !(competentes x areaPortuaria).contains autuante

/-- n.º 3 adds the port authority only for alíneas b)–d): for e) and a) the port area changes nothing. -/
theorem porto_irrelevante_a_e (x : Al19) (hx : x = .a ∨ x = .e) :
    competentes x true = competentes x false := by
  rcases hx with rfl | rfl <;> rfl

/-! ## DRR 10/2013/M (BEP-RAM) -/

/-- Kinds of information of art. 5 n.º 1 alíneas a)–h) (contents not in this batch). -/
inductive Info5 where | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DRR 10/2013/M [corpo] art. 9 n.ºs 1–2 (vigor 2018-09-01). Registration in the BEP-RAM is mandatory for
alíneas b), c), e), f) of art. 5 n.º 1, and for a) (mobility offers) when a selection procedure applies. -/
def registoObrigatorio (x : Info5) (procedimentoSelecao : Bool) : Bool :=
  match x with
  | .b | .c | .e | .f => true
  | .a => procedimentoSelecao
  | _ => false

/-- Source: DRR 10/2013/M [corpo] art. 9 n.º 3 (vigor 2018-09-01). A recruitment made without the mandatory
registration is voidable (anulável). -/
def recrutamentoAnulavel (x : Info5) (procedimentoSelecao registado : Bool) : Bool :=
  registoObrigatorio x procedimentoSelecao && !registado

/-- Source: DRR 10/2013/M [corpo] art. 9 n.º 4 (vigor 2018-09-01). Last day to enter the offer in the BEP-RAM: the
2.º dia útil after the trigger (publication in the Jornal Oficial when mandatory, publication in the media, or the
other situations of art. 5 n.º 1). -/
def prazoInscricao (C : Cal) (gatilho : Nat) : Nat := addC C.biz gatilho 2

/-- Source: DRR 10/2013/M [corpo] art. 9 n.º 7 (vigor 2018-09-01). The lists of art. 5 n.º 1 e) must be available up
to five dias úteis after the start of the extinction of the service. -/
def prazoListasExtincao (C : Cal) (inicioExtincao : Nat) : Nat := addC C.biz inicioExtincao 5

/-- Display period of DRR 10/2013/M art. 9 n.º 8. -/
inductive Exibicao where
  | prazoCandidaturas      -- the fixed application period
  | enquantoDisponibilidade
  | dias (n : Nat) (renovavel : Bool)
  | naoPrevisto
  deriving DecidableEq, Repr

/-- Source: DRR 10/2013/M [corpo] art. 9 n.ºs 8–9 (vigor 2018-09-01). How long the information stays: the application
period for a)–c), while the availability lasts for e)–f), 90 consecutive days (renewable) for g)–h); n.º 9 allows
earlier removal when it lost utility or at the interested party's initiative (`retiradaAntecipada`). -/
def exibicao (x : Info5) : Exibicao :=
  match x with
  | .a | .b | .c => .prazoCandidaturas
  | .e | .f => .enquantoDisponibilidade
  | .g | .h => .dias 90 true
  | .d => .naoPrevisto

/-- Source: DRR 10/2013/M [corpo] art. 9 n.ºs 8 c), 9 (vigor 2018-09-01). Removal of a g)/h) item on day `dia`
(published on `pub`, `renovacoes` renewals of 90 days) is lawful when the period ended or n.º 9 applies. -/
def remocaoLicita (pub dia renovacoes : Nat) (perdeuUtilidade iniciativaInteressado : Bool) : Bool :=
  decide (pub + 90 * (renovacoes + 1) ≤ dia) || perdeuUtilidade || iniciativaInteressado

/-- Source: DRR 10/2013/M [corpo] art. 14 (vigor 1900-01-01). Latest start-up of the BEP-RAM: three months after the
entry into force of the regulation of art. 13. -/
def arranqueBEPRAM (vigorRegulamentacao : Date) : Date := addMonths vigorRegulamentacao 3

/-- An alínea d) item is never mandatory and has no display period: it is outside arts. 9 n.ºs 1–2 and 8. -/
theorem info_d_fora (p : Bool) : registoObrigatorio .d p = false ∧ exibicao .d = .naoPrevisto := ⟨rfl, rfl⟩

/-! ## DN 551/94 -/

/-- Supportable items of DN 551/94 art. 2. -/
inductive Apoio where
  | patenteNacional | patenteEstrangeiroDireta | patenteEuropeiaInternacional
  | modelosDesenhos | marcaAssociada (assinalaObjeto : Bool)
  | manutencaoPatente (concessao : Date)
  | prototipos
  | aimEstrangeiro | aimCentralizado | aimDescentralizado
  deriving DecidableEq, Repr

/-- Source: DN 551/1994 [decreto] art. 2 a)–h) (vigor 1997-06-07). Is the item supportable for an application filed
on `candidatura`?  Marks only when they mark the products of the patent/model/design (e)); maintenance only of
patents granted less than three years before the application (f)). -/
def apoiavel (candidatura : Date) : Apoio → Bool
  | .marcaAssociada s => s
  | .manutencaoPatente c => decide (candidatura < ⟨c.y + 3, c.m, c.d⟩)
  | _ => true

/-- Is the item in alínea h) (AIM of medicines)? -/
def Apoio.isAIM : Apoio → Bool
  | .aimEstrangeiro | .aimCentralizado | .aimDescentralizado => true
  | _ => false

/-- General conditions of DN 551/94 art. 5 n.º 1 a)–h), each `true` when met or not applicable. -/
structure Condicoes5 where
  constituida : Bool
  estruturaAdequada : Bool
  viabilidade : Bool
  contabilidadePOC : Bool
  sistemasControlo : Bool
  situacaoRegularizada : Bool
  cadastroIndustrial : Bool
  licenciamento : Bool

def Condicoes5.todas (c : Condicoes5) : Bool :=
  c.constituida && c.estruturaAdequada && c.viabilidade && c.contabilidadePOC && c.sistemasControlo
    && c.situacaoRegularizada && c.cadastroIndustrial && c.licenciamento

/-- Source: DN 551/1994 [decreto] art. 5 n.º 3 (vigor 1997-06-07). Coverage of net assets by equity above 25 %. -/
def coberturaCapitais (capitaisProprios activoLiquido : Int) : Bool :=
  decide (25 * activoLiquido < 100 * capitaisProprios)

/-- Access of the promoter: all of n.º 1, plus the legal right to the IP title for items a)–g)
(n.º 2) or equity coverage > 25 % for h) (n.º 3); a company constituted within the 60 dias úteis
before the application need only meet n.º 1 a) and prove it requested its commercial registration
(n.º 4; the rest is proved later). Days are day numbers.

«Nos 60 dias úteis anteriores à data da apresentação da candidatura» is a period that starts on the
60th dia útil before the application, so a closed day just before that one is outside.

Source: DN 551/1994 [decreto] art. 5 n.ºs 1–4 (vigor 1997-06-07). -/
def acessoPromotor (C : Cal) (item : Apoio) (c : Condicoes5) (constituicao candidatura : Nat)
    (requereuRegisto direitoLegal : Bool) (capitaisProprios activoLiquido : Int) : Bool :=
  let recente := decide (candidatura ≤ addC C.biz constituicao 60)
  if recente then c.constituida && requereuRegisto
  else c.todas && (if item.isAIM then coberturaCapitais capitaisProprios activoLiquido else direitoLegal)

/-- Application on Monday 3 April 2000: the period of n.º 4 starts on Monday 10 January. A company
constituted on that day need only meet n.º 1 a); one constituted on Sunday the 9th must meet all of
n.º 1. -/
example :
    let soConstituida : Condicoes5 := ⟨true, false, false, false, false, false, false, false⟩
    let acesso := fun constituicao : Date => acessoPromotor Law.Prazos.pt .patenteNacional
      soConstituida constituicao.toDays (toDays ⟨2000, 4, 3⟩) true true 0 0
    acesso ⟨2000, 1, 10⟩ = true ∧ acesso ⟨2000, 1, 9⟩ = false := by decide +kernel

/-- Categories of DN 551/94 art. 9 n.º 1 (by the relevant applications of art. 8). -/
inductive Cat9 where
  | a | b | c
  | dEstrangeiro | dCentralizado | dDescentralizado
  | e | f
  deriving DecidableEq, Repr

def Cat9.majoravel : Cat9 → Bool
  | .a | .b | .c => false
  | _ => true

/-- Source: DN 551/1994 [decreto] art. 9 n.º 1 (vigor 1997-08-30). Base rate (milli-percent). -/
def taxaBase : Cat9 → Rate
  | .a | .b => 70000
  | .c => 55000
  | _ => 60000

/-- Source: DN 551/1994 [decreto] art. 9 n.º 1 (vigor 1997-08-30). Ceiling, in contos. -/
def tetoContos : Cat9 → Nat
  | .a => 3000
  | .b | .c | .dDescentralizado => 10000
  | .dEstrangeiro => 2500
  | .dCentralizado => 20000
  | .e => 4500
  | .f => 12000

/-- Source: DN 551/1994 [decreto] art. 9 n.º 2 (vigor 1997-08-30). "Majoradas em 5 %", reading P (+5 points). -/
def taxaMajoradaPontos (base : Rate) : Rate := base + 5000
/-- Source: DN 551/1994 [decreto] art. 9 n.º 2 (vigor 1997-08-30). "Majoradas em 5 %", reading R (relative, ×1.05). -/
def taxaMajoradaRelativa (base : Rate) : Rate := base * 105 / 100

theorem majoracao_readings_differ (b : Rate) (hb : 0 < b) (hb' : b < 100000) :
    taxaMajoradaRelativa b < taxaMajoradaPontos b := by
  unfold taxaMajoradaRelativa taxaMajoradaPontos; unfold Rate at *; omega

/-- Source: DN 551/1994 [decreto] art. 9 n.ºs 1–4 (vigor 1997-08-30). Non-repayable grant (in 10⁻⁵ contos) for
relevant applications `aplic` (contos) of category `k`: rate (+5 points under n.º 2 for d)–f) when the firm has
IPQ-certified quality or uses SINFRAPEDIP services) capped at the alínea ceiling; for d)–f) also the 70 000 contos
per-promoter ceiling given `jaConcedido` (10⁻⁵ contos already granted under d)–f)); and never above 2/3 of the total
investment cost `invest` (contos). -/
def incentivo (k : Cat9) (aplic invest : Nat) (qualidade : Bool) (jaConcedido : Nat) : Nat :=
  let taxa : Nat := (if k.majoravel && qualidade then taxaMajoradaPontos (taxaBase k) else taxaBase k).toNat
  let v1 := min (aplic * taxa) (tetoContos k * 100000)
  let v2 := if k.majoravel then min v1 (70000 * 100000 - jaConcedido) else v1
  min v2 (invest * 100000 * 2 / 3)

theorem incentivo_le_dois_tercos (k : Cat9) (a i : Nat) (q : Bool) (j : Nat) :
    3 * incentivo k a i q j ≤ 2 * (i * 100000) := by
  unfold incentivo; simp only; omega

/-- When the relevant applications are the whole investment and below the ceilings, the 70 % of a)/b) is cut by
the 2/3 ceiling of n.º 4. -/
theorem teto_dois_tercos_corta (k : Cat9) (hk : k = .a ∨ k = .b) (i : Nat) (hi : 0 < i) (hc : i * 70000 ≤ 3000 * 100000) :
    incentivo k i i false 0 < i * 70000 := by
  rcases hk with rfl | rfl <;>
  · simp [incentivo, Cat9.majoravel, taxaBase, tetoContos]; omega

/-- Source: DN 551/1994 [decreto] art. 11 n.º 1 (vigor 1997-06-07). INPI concludes the analysis of an a)–g)
application within 60 dias úteis of its filing. -/
def prazoINPI (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 60

/-- Source: DN 551/1994 [decreto] art. 11 n.ºs 2–3 (vigor 1997-06-07). For h): INPI forwards to the DGI within five
dias úteis of filing; the DGI analyses within 60 dias úteis (from receipt `recebido`). -/
def prazoEnvioDGI (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 5
def prazoDGI (C : Cal) (recebido : Nat) : Nat := addC C.biz recebido 60

/-- If the INPI forwards in time, the DGI analysis of an h) application ends at most 65 dias úteis after filing. -/
theorem aim_ate_65 (C : Cal) (s r : Nat) (hr : r ≤ prazoEnvioDGI C s) :
    prazoDGI C r ≤ addC C.biz s 65 := by
  unfold prazoDGI prazoEnvioDGI at *
  rw [show (65 : Nat) = 5 + 60 from rfl, addC_add]
  exact addC_mono_s _ hr 60

/-! ## Lei 94/2015 -/

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Qi may not exceed the number of firefighters
resulting from the typification portaria. -/
def qiEfetivo (qi tipificacao : Nat) : Nat := min qi tipificacao

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Ai and Pi, in half-units: halved when municipal
or sapadores corps also act in the same area. -/
def metadeSePartilhada (v : Nat) (partilhada : Bool) : Nat := if partilhada then v else 2 * v

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Funding of an AHB (cents ×100) after the band:
no fall of more than 5 % nor rise of more than 10 % against the previous year's amount `ant`; `formula` is the
result of n.º 2 (formula "ver documento original", a parameter). -/
def banda (formula ant : Cents) : Int := max (ant * 95) (min (formula * 100) (ant * 110))

theorem banda_bounds (f a : Cents) (ha : 0 ≤ a) : a * 95 ≤ banda f a ∧ banda f a ≤ a * 110 := by
  unfold banda; unfold Cents at *; constructor <;> omega

/-- With no amount in the previous year the band, read literally, allows nothing. -/
theorem banda_prev_zero (f : Cents) : banda f 0 = 0 := by unfold banda; unfold Cents at *; omega

/-- Source: Lei 94/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Agrupamentos of AHB: 110 % of the formula, then
the band of n.º 6 (cents ×100). -/
def dotacaoAgrupamento (formula ant : Cents) : Int := max (ant * 95) (min (formula * 110) (ant * 110))

/-- The other order (band first, then 110 %). -/
def dotacaoAgrupamentoAlt (formula ant : Cents) : Int := banda formula ant * 110 / 100

theorem agrupamento_order_matters : dotacaoAgrupamento 1050 1000 ≠ dotacaoAgrupamentoAlt 1050 1000 := by decide

/-- Source: Lei 94/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). ANPC transfers in duodécimos: monthly amount
(cents ×12 avoided: floor of annual/12; rounding not stated). -/
def duodecimo (anual : Cents) : Cents := anual / 12

/-- Source: Lei 94/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Receipts for the amounts transferred in month
`m` of year `y` are due by the 20th of the following month. -/
def prazoRecibos (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 20⟩ else ⟨y, m + 1, 20⟩

/-- Source: Lei 94/2015 [decreto] art. 8 (vigor 1900-01-01). Annual transfer to the Fundo de Proteção Social do
Bombeiro: 5 % of the amount transferred to the AHB under art. 5 (10⁻⁵ cent). -/
def transferenciaFPSB (transferidoAHB : Cents) : Int := scaled transferidoAHB 5000

/-- Source: Lei 94/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). AHB answer ANPC requests within 15 dias úteis. -/
def prazoResposta (C : Cal) (pedido : Nat) : Nat := addC C.biz pedido 15

/-- Source: Lei 94/2015 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Reference budget until 2015-12-31: 110 % of the
amount distributed in 2014 under the PPC (cents ×100). -/
def orcamentoReferencia2015 (ppc2014Total : Cents) : Int := ppc2014Total * 110

/-- Source: Lei 94/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). 2015 funding of an AHB (cents ×100): between
103 % and 125 % of its 2014 PPC amount; the band of art. 4 n.º 6 does not apply. -/
def financiamento2015 (formula ppc2014 : Cents) : Int := max (ppc2014 * 103) (min (formula * 100) (ppc2014 * 125))

/-- Source: Lei 94/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Source of Ri: until 2016-12-31 the 14
1/250 000 susceptibility maps of the Plano Nacional de Emergência; afterwards the 1/50 000 maps of art. 4 n.º 3. -/
def riCartasTransitorias (d : Date) : Bool := decide (d ≤ (⟨2016, 12, 31⟩ : Date))

theorem financiamento2015_bounds (f p : Cents) (hp : 0 ≤ p) :
    p * 103 ≤ financiamento2015 f p ∧ financiamento2015 f p ≤ p * 125 := by
  unfold financiamento2015; unfold Cents at *; constructor <;> omega

/-! ## Portaria 170-A/2020 -/

/-- Source: Portaria 170-A/2020 [corpo] art. 5 n.ºs 1 a), 2 a)–b), 3 (vigor 1900-01-01). Modality a): one RMMG per
worker (monthly average `somaTrab / meses` when the measures lasted more than a month), reduced in proportion to
the days of application if under a month (`dm` days); floor in cents (rounding not stated). -/
def apoioA (rmmg : Cents) (somaTrab meses dias dm : Nat) : Cents :=
  rmmg * somaTrab * (min dias dm : Nat) / ((max meses 1) * dm : Nat)

/-- Source: Portaria 170-A/2020 [corpo] art. 5 n.ºs 1 b), 2 a), 2 c), 3 (vigor 1900-01-01). Modality b): two RMMG per
worker paid over six months, reduced in proportion to the days if under three months. -/
def apoioB (rmmg : Cents) (somaTrab meses dias dm : Nat) : Cents :=
  2 * rmmg * somaTrab * (min dias (3 * dm) : Nat) / ((max meses 1) * (3 * dm) : Nat)

/-- Per-worker factor of each modality, in RMMG/90 (`dm = 30`): a) `3·min(d,30)`, b) `2·min(d,90)`. -/
def fatorA (d : Nat) : Nat := 3 * min d 30
def fatorB (d : Nat) : Nat := 2 * min d 90

/-- Modality b) yields at least as much as a) exactly when the measures lasted 45 days or more. -/
theorem modalidade_b_melhor_iff (d : Nat) (hd : 0 < d) : fatorA d ≤ fatorB d ↔ 45 ≤ d := by
  unfold fatorA fatorB; omega

/-- Source: Portaria 170-A/2020 [corpo] art. 5 n.ºs 4–5 (vigor 1900-01-01). Contribution relief (milli-percent of
the employer contributions): with modality b), 50 % for the workers covered; 100 % for two months for open-ended
contracts creating net employment within three months after the end of b). -/
def dispensaContribuicoes (modalidadeB criacaoLiquidaIndeterminado : Bool) : Rate × Nat :=
  if !modalidadeB then (0, 0)
  else if criacaoLiquidaIndeterminado then (100000, 2) else (50000, 0)

/-- Documents of the application (art. 6 n.º 2 a)–d)). -/
structure Docs6 where
  semDivida : Bool
  compromissoHonra : Bool
  iban : Bool
  termoAceitacao : Bool

/-- Source: Portaria 170-A/2020 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The application is complete when filed
within the IEFP window (n.º 1) with the four documents. -/
def requerimentoCompleto (dentroPeriodo : Bool) (d : Docs6) : Bool :=
  dentroPeriodo && d.semDivida && d.compromissoHonra && d.iban && d.termoAceitacao

/-- Source: Portaria 170-A/2020 [corpo] art. 6 n.ºs 5–6 (vigor 1900-01-01). IEFP decides within 10 dias úteis of the
application, the period being suspended for `suspensos` dias úteis (requests for clarification, hearing). -/
def prazoDecisao (C : Cal) (apresentacao suspensos : Nat) : Nat := addC C.biz apresentacao (10 + suspensos)

/-- Source: Portaria 170-A/2020 [corpo] art. 8 n.ºs 1–2 (vigor 1900-01-01). Start of the 10-dias-úteis payment
period: the approval notice, or, when it came before the art. 4 period (`antesPeriodo`), the first dia útil after
the last day of the measures. -/
def inicioPagamento (C : Cal) (comunicacao ultimoDia : Nat) (antesPeriodo : Bool) : Nat :=
  if antesPeriodo then Law.Prazos.firstFrom C.biz Law.Prazos.W (ultimoDia + 1) else comunicacao

/-- Source: Portaria 170-A/2020 [corpo] art. 8 n.º 1 a), b) i) (vigor 1900-01-01). Deadline of the lump sum (a)) or
of the first instalment (b)): 10 dias úteis. -/
def prazoPrimeiroPagamento (C : Cal) (comunicacao ultimoDia : Nat) (antesPeriodo : Bool) : Nat :=
  addC C.biz (inicioPagamento C comunicacao ultimoDia antesPeriodo) 10

/-- Source: Portaria 170-A/2020 [corpo] art. 8 n.º 1 b) ii) (vigor 1900-01-01). Second instalment: within 180 days
counted from the day after the last day of the measures (that day is day 1). -/
def prazoSegundaPrestacao (ultimoDia : Nat) : Nat := ultimoDia + 180

/-- Source: Portaria 170-A/2020 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Modality b) in two equal instalments. -/
def prestacoes (total : Cents) : Cents × Cents := (total / 2, total - total / 2)

/-- Source: Portaria 170-A/2020 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Payment conditional on the duties of
art. 5 of DL 27-B/2020 being met. -/
def pagamentoDevido (deveresCumpridos : Bool) : Bool := deveresCumpridos

/-- Source: Portaria 170-A/2020 [corpo] art. 8-B n.º 1 (vigor 2022-08-12). Ordinary withdrawal: refund everything
received within 60 consecutive days of the notification (and regularise the 50 % relief with Social Security). -/
def prazoDevolucaoDesistencia (notificacao : Nat) : Nat := notificacao + 60

/-- Outcome of a withdrawal under art. 8-B n.ºs 2–3: modality after it, whether the 50 % relief is kept, IEFP payment. -/
structure Desistencia where
  modalidadeB : Bool
  mantemDispensa50 : Bool
  pagamentoIEFP : Bool

/-- Source: Portaria 170-A/2020 [corpo] art. 8-B n.ºs 2–3 (vigor 2022-08-12). Withdrawal under DL 27-B/2020 art. 6
n.º 5: a b) beneficiary is converted ex officio to a), keeps the 50 % relief, and IEFP pays nothing. -/
def desistenciaExcecional (eraB : Bool) : Desistencia :=
  { modalidadeB := false, mantemDispensa50 := eraB, pagamentoIEFP := false }

/-- Grounds of total restitution of art. 9 n.º 3. -/
structure Incumprimento where
  despedimentoProibido : Bool          -- a)
  despedimentoIlicitoNaoReintegrado : Bool  -- b)
  situacaoContributiva : Bool          -- c)
  anulacaoApoio : Bool                 -- d)
  falsasDeclaracoes : Bool             -- e)

def Incumprimento.total (i : Incumprimento) : Bool :=
  i.despedimentoProibido || i.despedimentoIlicitoNaoReintegrado || i.situacaoContributiva || i.anulacaoApoio
    || i.falsasDeclaracoes

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The fall of the employment level on day `q`
was restored within 30 days. -/
def repostoEmTempo (q : Nat) : Option Nat → Bool
  | some r => decide (r ≤ q + 30)
  | none => false

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Proportional restitution: the share
`eliminados / base` of what was received (cents, floor; the base of the proportion is not stated, an input). -/
def parteProporcional (recebido : Cents) (eliminados base : Nat) : Cents :=
  if base = 0 then 0 else recebido * (min eliminados base : Nat) / (base : Nat)

theorem parte_le (r : Cents) (hr : 0 ≤ r) (e b : Nat) : parteProporcional r e b ≤ r := by
  unfold parteProporcional
  split
  · exact hr
  · rename_i h
    have hb : (0 : Int) < (b : Int) := by omega
    apply Int.ediv_le_of_le_mul hb
    have : ((min e b : Nat) : Int) ≤ (b : Int) := by omega
    exact Int.mul_le_mul_of_nonneg_left this hr

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.ºs 2–3, 8 (vigor 1900-01-01). Amount to restitute to IEFP (cents):
everything on a n.º 3 ground or breach of art. 10 n.º 1 (n.º 8); otherwise, on a fall of the employment level
(day `diaQueda`) not restored within 30 days, the proportional share of n.º 2. -/
def restituicaoIEFP (recebido : Cents) (i : Incumprimento) (violouArt10 : Bool)
    (eliminados base : Nat) (diaQueda diaReposicao : Option Nat) : Cents :=
  if i.total || violouArt10 then recebido
  else match diaQueda with
    | none => 0
    | some q => if repostoEmTempo q diaReposicao then 0 else parteProporcional recebido eliminados base

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.ºs 6, 8 (vigor 1900-01-01). The relief already granted is paid
back to the ISS on an unrestored fall of employment (also of art. 4 n.º 9 c) of DL 27-B/2020), on a n.º 3 ground or
on breach of art. 10 n.º 1. -/
def devolveISS (i : Incumprimento) (violouArt10 quedaNaoReposta : Bool) : Bool :=
  i.total || violouArt10 || quedaNaoReposta

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Late-payment interest at the legal rate runs
on day `dia` if the restitution was not made voluntarily by the IEFP deadline. -/
def jurosMora (prazoIEFP dia : Nat) (pago : Bool) : Bool := !pago && decide (prazoIEFP < dia)

/-- Source: Portaria 170-A/2020 [corpo] art. 9 n.º 7 (vigor 1900-01-01). Breach of a duty of the termo de aceitação
removes the 50 % relief of art. 5 n.º 4. -/
def dispensa50Mantida (modalidadeB violouTermo : Bool) : Bool := modalidadeB && !violouTermo

theorem restituicao_le_recebido (r : Cents) (hr : 0 ≤ r) (i : Incumprimento) (v : Bool) (e b : Nat)
    (q p : Option Nat) : restituicaoIEFP r i v e b q p ≤ r := by
  unfold restituicaoIEFP
  split
  · exact Int.le_refl r
  · cases q with
    | none => exact hr
    | some q =>
      simp only
      split
      · exact hr
      · exact parte_le r hr e b

/-! ## DL 138/90 -/

/-- Source: DL 138/1990 [decreto] art. 2 f) (vigor 2022-05-28). Lowest price previously charged: the lowest price
in the 30 consecutive days before the reduction day `r` (`preco d` = price on day `d`, `none` if not sold). -/
def precoMaisBaixoAnterior (preco : Nat → Option Cents) (r : Nat) : Option Cents :=
  ((List.range 30).filterMap (fun i => preco (r - 1 - i))).foldl
    (fun acc p => match acc with | none => some p | some a => some (min a p)) none

/-- Units of measure of DL 138/90 art. 2 e). -/
inductive Unidade where | kg | l | m | m2 | m3 | t
  deriving DecidableEq, Repr

/-- Source: DL 138/1990 [decreto] art. 2 e) (vigor 2022-05-28). Admissible unit for the price per unit of measure:
1 kg or 1 l for food; 1 kg, 1 l, 1 m, 1 m², 1 m³ or 1 t for non-food products. -/
def unidadeAdmissivel (alimentar : Bool) (u : Unidade) : Bool :=
  if alimentar then u == .kg || u == .l else true

/-- Source: DL 138/1990 [decreto] art. 4 n.º 1 a)–e) (vigor 2022-05-28). The diploma does not apply to goods bought
for professional use, supplied with a service, sold private-to-private, food sold at the place of agricultural
production, or non-food products sold at public auction and art and antiques. -/
def foraDoAmbito (usoProfissional comServico particularParticular alimentar localProducaoAgricola
    hastaPublicaOuArte : Bool) : Bool :=
  usoProfissional || comServico || particularParticular || (alimentar && localProducaoAgricola)
    || (!alimentar && hastaPublicaOuArte)

/-- Source: DL 138/1990 [decreto] art. 4 n.º 2 g) (vigor 2022-05-28). Food in packages of up to 50 g / 50 ml or of
more than 10 kg / 10 l is exempt from the price per unit (quantity in g or ml). -/
def isentoPorEmbalagem (alimentar : Bool) (quantidade : Nat) : Bool :=
  alimentar && (decide (quantidade ≤ 50) || decide (10000 < quantidade))

/-- Other exemptions of DL 138/90 art. 4 n.º 2. -/
structure Isencoes4 where
  distribuidorAutomatico : Bool  -- a)
  aPeca : Bool                   -- b)
  pratosMesmaEmbalagem : Bool    -- c)
  fantasia : Bool                -- d) (food)
  diferentesMesmaEmbalagem : Bool -- e)
  misturaNaoAlimentar : Bool     -- f) (non-food)
  dispensadoPeso : Bool          -- h)
  perecivelDesconto : Bool       -- i) (food)

/-- Source: DL 138/1990 [decreto] art. 4 n.º 2 (vigor 2022-05-28). Must the price per unit of measure be shown?
Not if any exemption a)–j) applies (j): same as the sale price). -/
def precoUnidadeObrigatorio (alimentar : Bool) (i : Isencoes4) (quantidade : Nat) (precoVenda precoUnidade : Cents) :
    Bool :=
  !(i.distribuidorAutomatico || i.aPeca || i.pratosMesmaEmbalagem || (alimentar && i.fantasia)
    || i.diferentesMesmaEmbalagem || (!alimentar && i.misturaNaoAlimentar)
    || isentoPorEmbalagem alimentar quantidade || i.dispensadoPeso || (alimentar && i.perecivelDesconto)
    || decide (precoVenda = precoUnidade))

/-- The 50 g edge is exempt, the 10 kg edge is not ("até 50 g", "com mais de 10 kg"). -/
theorem embalagem_limites :
    isentoPorEmbalagem true 50 = true ∧ isentoPorEmbalagem true 51 = false ∧
    isentoPorEmbalagem true 10000 = false ∧ isentoPorEmbalagem true 10001 = true := by decide

/-! ## DL 269/98 -/

/-- Source: DL 269/1998 [decreto] art. 1 (vigor 2008-01-01). The annexed procedures cover pecuniary obligations from
contracts of value not above 15 000 €. -/
def procedimentoEspecialAplicavel (valorContrato : Cents) : Bool := decide (valorContrato ≤ 1500000)

end Law.Acts.Varios.P1833
