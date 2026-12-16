import Law.Common

/-!
# Portaria 82-C/2020 (emergency reinforcement of social and health facilities, COVID-19), batch 007

## Articles formalized
art. 2 (eligible promoters: public or private non-profit entities in the social/health area, research centres and
higher-education institutions for containment / student-training projects, private employers for the substitution
incentive; eligible projects; initial duration 1 to 3 months, extensions of 1, 2 or 3 months up to 6 consecutive
months, short extension for projects ending in March 2022 up to 2022-03-31), 3 (who may be integrated: eight
categories, exclusion of special-protection groups, students and trainees aged 18 or more, refusal does not cancel
the IEFP registration), 4 (monthly grant 1 IAS for subsidised unemployed, 1,5 IAS for the others, +30 % for QNQ
level ≥ 6 in CPP major group 2, transport subsidy up to 10 % IAS unless justified, students in training projects
0,5 IAS not cumulable), 5 (IEFP co-finances 90 % of the grant, transport fully by IEFP up to 10 % IAS when the
promoter cannot provide it, the remaining 10 % of brigade projects through the social-security protocol, signature
recognition waived for extension addenda), 5-A (employment premium: 16 IAS, +30 %, prorated on 40 h, conditions,
60/20/20 instalments conditional on maintenance, proportional vs total restitution, workers not counted in the level,
next-month restoration), 6 (decision within 2 working days, acceptance within 5), 7 (CEI/CEI+ grant top-up of
0,8 IAS / 0,5 IAS, applicability, three months from 2020-03-01), 7-A (substitution incentive: 25 % IAS per month,
3 months + 3, cumulative requirements, required document, 5 + 5 working days, contract copy within 30 days),
10 (in force from 2020-04-01, effects until 2022-03-31, late premium requests within 30 working days of the project
end, substitution requests until 2022-03-31).

Triaged: none.

## Modelling choices and readings
* IAS is a parameter (`Cents`). Amounts are expressed as a `Rate` of the IAS (milli-percent: 1 IAS = `100000`) and
  turned into money with `Law.scaled` (units of 10⁻⁵ cent). All the rates of this portaria are exact at that scale.
* Working days are inputs (`Nat` counts): holidays are outside the DB text.
* Art. 2 n.º 4: the end date of a project is an input; we check the 6-month cap on the month counts and the
  2022-03-31 limit on the date.
* Art. 5-A n.º 2: the text says the premium "é majorado em 30 %, em conformidade com o princípio" of Portaria
  84/2015 without stating the condition here; the majoração is a `Bool` input (`majorado`). Read literally as
  unconditional, the 16 IAS of n.º 1 would never be paid unmajorated.
* Art. 5-A n.º 3: the premium is multiplied by `horas / 40` (hours capped at 40).
* Art. 5-A n.os 9-11: the statute does not say proportional to what; we read "restituição proporcional" as
  proportional to the part of the 12-month period not fulfilled (`restituicaoX12`, expressed ×12 to stay exact).
* Art. 5-A n.º 13 (a drop must be restored in the following month): modelled over the months 0..11 of the
  obligation, looking at month i+1; for a drop in the last month this looks at month 12, outside the 12-month period.
* Art. 7 n.º 3 "duração de três meses": modelled as a month index of the regime (`mesDoRegime < 3`).
* Art. 7-A n.º 8 "30 dias" (no "úteis"): calendar days from the approval notification, via `Date.addDays`.

## Notes (not findings)
* The whole measure is spent: art. 10 n.º 1 limits its effects to 2022-03-31 (with the late windows of n.os 2-3).
* Art. 4 n.º 6 gives students of training projects 0,5 IAS "não acumulável com os apoios previstos no n.º 1", but
  does not say which prevails; a student (art. 3 n.º 1 g)) in such a project also meets n.º 1 b) (1,5 IAS). We adopt
  the special rule (0,5 IAS); the two readings differ by exactly 1 IAS (`n4_6_leituras_diferem`).
* Art. 5 n.º 1 co-finances only the grants of art. 4 n.os 1 and 2; the 0,5 IAS of art. 4 n.º 6 is not mentioned.
* Art. 7 n.º 4 a) names only "subsídio de desemprego ou de subsídio social de desemprego": a CEI participant on
  partial unemployment subsidy gets the 0,5 IAS of b).
* Art. 4 n.º 2: even with the +30 %, a subsidised unemployed person's grant (1,3 IAS) stays below the plain grant of
  the other categories (1,5 IAS) (`n4_majorado_subsidiado_lt_outros`); they keep the subsidy (n.º 3).

## Left out
The content of Portaria 128/2009, Portaria 84/2015, Lei 13/2003 and DL 10-A/2020 art. 25.º-A (inputs here); forms,
portals and contract models (art. 4 n.º 5, art. 5 n.º 5, art. 5-A n.º 5, art. 6 n.º 1).
-/

namespace Law.Acts.Portaria_82_C_2020.P007

open Law

/-! ### Art. 10 -/

/-- Source: Portaria 82-C/2020 [corpo] art. 10 n.º 1 (vigor 2021-12-23). Last day of effects of the portaria. -/
def fimEfeitos : Date := ⟨2022, 3, 31⟩

/-- Source: Portaria 82-C/2020 [corpo] art. 10 n.º 1 (vigor 2021-12-23). In force the day after publication
(2020-03-31) and producing effects until 2022-03-31. -/
def produzEfeitos (d : Date) : Bool := decide (Date.addDays ⟨2020, 3, 31⟩ 1 ≤ d) && decide (d ≤ fimEfeitos)

/-- Source: Portaria 82-C/2020 [corpo] art. 10 n.º 2 (vigor 2021-12-23). A premium request (art. 5-A) is in time
during the effects or, after 2022-03-31, within 30 working days of the project end. -/
def pedidoPremioTempestivo (dataPedido : Date) (diasUteisAposFimProjeto : Nat) : Bool :=
  decide (dataPedido ≤ fimEfeitos) || decide (diasUteisAposFimProjeto ≤ 30)

/-- Source: Portaria 82-C/2020 [corpo] art. 10 n.º 3 (vigor 2021-12-23). Substitution-incentive requests (art. 7-A)
must be filed by 2022-03-31 (effects may run beyond). -/
def pedidoIncentivoTempestivo (dataPedido : Date) : Bool := decide (dataPedido ≤ fimEfeitos)

example : produzEfeitos ⟨2020, 4, 1⟩ = true := by decide
example : produzEfeitos ⟨2020, 3, 31⟩ = false := by decide

/-! ### Art. 2 -/

/-- Features of a candidate entity. -/
structure Entidade where
  publica : Bool
  finsLucrativos : Bool
  areaSocialSaude : Bool
  investigacaoOuEnsinoSuperior : Bool
  deriving Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.º 1 (vigor 2021-12-23). Promoters of the measure: public entities or
private non-profit legal persons acting in the social and health area. -/
def promotoraN1 (e : Entidade) : Bool := (e.publica || !e.finsLucrativos) && e.areaSocialSaude

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.º 6 (vigor 2021-12-23). Research centres and higher-education
institutions are promoters for containment or student-training projects under a protocol with IEFP and ISS. -/
def promotoraN6 (e : Entidade) (projetoContencaoOuCapacitacao protocoloIEFPeISS : Bool) : Bool :=
  e.investigacaoOuEnsinoSuperior && projetoContencaoOuCapacitacao && protocoloIEFPeISS

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.º 8 (vigor 2021-12-23). Eligible for the substitution incentive:
private employers, with or without profit, acting in the areas of n.º 1. -/
def elegivelIncentivo (e : Entidade) : Bool := !e.publica && e.areaSocialSaude

/-- Kind of project. -/
inductive TipoProjeto
  | sobrecarga          -- n.º 2: overload or preventive reinforcement due to COVID-19
  | brigada             -- n.º 3: rapid-intervention brigades
  | contencaoCapacitacao -- n.º 6
  deriving DecidableEq, Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.os 2, 3 e 6 (vigor 2021-12-23). Project eligibility: overload
projects caused by the pandemic; brigades by entities with a social-security protocol; n.º 6 projects. -/
def projetoElegivel (e : Entidade) (t : TipoProjeto) (sobrecargaPandemia protocoloSS protocoloIEFPeISS : Bool) :
    Bool :=
  match t with
  | .sobrecarga => promotoraN1 e && sobrecargaPandemia
  | .brigada => promotoraN1 e && protocoloSS
  | .contencaoCapacitacao => promotoraN6 e true protocoloIEFPeISS

/-- Duration plan of a project in months: initial period and successive extensions. -/
structure Plano where
  inicial : Nat
  prorrogacoes : List Nat
  deriving Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.º 4 (vigor 2021-12-23). Initial duration 1 to 3 full months,
extensions of 1, 2 or 3 months, at most 6 consecutive months, ending no later than the end of effects. -/
def planoValido (p : Plano) (fimProjeto : Date) : Bool :=
  decide (1 ≤ p.inicial) && decide (p.inicial ≤ 3) &&
  p.prorrogacoes.all (fun k => decide (1 ≤ k) && decide (k ≤ 3)) &&
  decide (p.inicial + p.prorrogacoes.sum ≤ 6) && decide (fimProjeto ≤ fimEfeitos)

/-- Source: Portaria 82-C/2020 [corpo] art. 2 n.º 5 (vigor 2021-12-23). Projects due to end in the last month of
effects (March 2022) may be extended by less than a month, up to 2022-03-31. -/
def prorrogacaoCurtaValida (cessacaoPrevista novaData : Date) : Bool :=
  decide (cessacaoPrevista.y = 2022) && decide (cessacaoPrevista.m = 3) && decide (1 ≤ cessacaoPrevista.d) &&
  decide (cessacaoPrevista < novaData) && decide (novaData ≤ fimEfeitos)

private theorem length_le_sum (l : List Nat) (h : l.all (fun k => decide (1 ≤ k) && decide (k ≤ 3)) = true) :
    l.length ≤ l.sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.length_cons, List.sum_cons]
    have := ih h.2
    omega

/-- At most five extensions fit in the 6-month cap (one-month start, five one-month extensions). -/
theorem n2_4_max_cinco_prorrogacoes (p : Plano) (d : Date) (h : planoValido p d = true) :
    p.prorrogacoes.length ≤ 5 := by
  simp only [planoValido, Bool.and_eq_true, decide_eq_true_eq] at h
  have := length_le_sum _ h.1.1.2
  omega

/-- The n.º 5 extension is always shorter than a month: the new end is fewer than 31 days after the planned end
(both lie in March 2022). -/
theorem n2_5_menos_de_um_mes (c n : Date) (h : prorrogacaoCurtaValida c n = true) :
    n.key - c.key < 31 := by
  simp only [prorrogacaoCurtaValida, fimEfeitos, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨hy, hm⟩, hd⟩, hlt⟩, hle⟩ := h
  change c.key < n.key at hlt
  change n.key ≤ Date.key ⟨2022, 3, 31⟩ at hle
  simp only [Date.key, hy, hm] at hlt hle ⊢
  omega

/-! ### Art. 3 -/

/-- Categories of art. 3 n.º 1 a) to h). -/
inductive Destinatario
  | desempregadoSubsidiado      -- a)
  | desempregadoRSI             -- b)
  | outroDesempregadoInscrito   -- c)
  | desempregadoNaoInscrito     -- d)
  | trabalhadorSuspensoReduzido -- e)
  | trabalhadorTempoParcial     -- f)
  | estudanteOuFormando         -- g)
  | independenteParcialParado   -- h)
  deriving DecidableEq, Repr

structure Pessoa where
  cat : Destinatario
  /-- belongs to a special-protection group of DL 10-A/2020 art. 25.º-A or other legislation (input) -/
  grupoProtecaoEspecial : Bool
  idade : Nat
  deriving Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 3 n.º 1 (vigor 2020-12-25). May be integrated in a project: one of the
categories a)-h), not in a special-protection group; students and trainees aged at least 18. -/
def podeIntegrar (p : Pessoa) : Bool :=
  !p.grupoProtecaoEspecial && (p.cat != .estudanteOuFormando || decide (18 ≤ p.idade))

/-- Source: Portaria 82-C/2020 [corpo] art. 3 n.º 3 (vigor 2020-12-25). Registration with IEFP after a registered
unemployed person refuses to take part: unchanged (refusal does not cancel it). -/
def inscricaoAposRecusa (inscrito : Bool) (_recusou : Bool) : Bool := inscrito

/-! ### Art. 4 -/

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 1 (vigor 2020-12-25). Monthly grant as a rate of the IAS:
1 IAS (complementary) for subsidised unemployed (a), 1,5 IAS for b) to h). -/
def bolsaBaseRate : Destinatario → Rate
  | .desempregadoSubsidiado => 100000
  | _ => 150000

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 2 (vigor 2020-12-25). +30 % for QNQ level 6 or higher performing
functions of CPP major group 2. -/
def bolsaRate (c : Destinatario) (nivelQNQ : Nat) (funcoesCPPGG2 : Bool) : Rate :=
  if 6 ≤ nivelQNQ && funcoesCPPGG2 then bolsaBaseRate c * 130 / 100 else bolsaBaseRate c

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 1 (vigor 2020-12-25). Monthly grant in 10⁻⁵ cent. -/
def bolsa (ias : Cents) (c : Destinatario) (nivelQNQ : Nat) (funcoesCPPGG2 : Bool) : Int :=
  scaled ias (bolsaRate c nivelQNQ funcoesCPPGG2)

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 3 (vigor 2020-12-25). Monthly income of the participant: the grant
plus, for a) and b), the unemployment subsidy / RSI kept (10⁻⁵ cent). -/
def rendimentoMensal (ias : Cents) (c : Destinatario) (nivelQNQ : Nat) (gg2 : Bool) (prestacaoMantida : Cents) :
    Int :=
  bolsa ias c nivelQNQ gg2 +
    (if c = .desempregadoSubsidiado || c = .desempregadoRSI then prestacaoMantida * 100000 else 0)

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 4 b) (vigor 2020-12-25). Transport subsidy against proof of
expense: up to 10 % of the IAS, more only when duly justified (10⁻⁵ cent). -/
def subsidioTransporte (ias despesa : Cents) (superiorJustificado : Bool) : Int :=
  if superiorJustificado then despesa * 100000 else min (despesa * 100000) (scaled ias 10000)

/-- Source: Portaria 82-C/2020 [corpo] art. 4 n.º 6 (vigor 2020-12-25). Students of the n.º 6/7 training projects:
0,5 IAS monthly, not cumulable with n.º 1 (adopted reading: this grant replaces n.º 1). -/
def bolsaEstudanteCapacitacaoRate : Rate := 50000

/-- The two readings of art. 4 n.º 6 differ by exactly 1 IAS for a student (g) without majoração. -/
theorem n4_6_leituras_diferem (q : Nat) (hq : q < 6) :
    bolsaRate .estudanteOuFormando q true - bolsaEstudanteCapacitacaoRate = 100000 := by
  have : (6 ≤ q && true) = false := by simp; omega
  simp [bolsaRate, this, bolsaBaseRate, bolsaEstudanteCapacitacaoRate]

/-- Even majorated, a subsidised unemployed person's grant stays below the plain grant of b)-h). -/
theorem n4_majorado_subsidiado_lt_outros (c : Destinatario) (hc : c ≠ .desempregadoSubsidiado) (q : Nat) (g : Bool) :
    bolsaRate .desempregadoSubsidiado q g < bolsaRate c 0 false := by
  cases c <;> simp_all [bolsaRate, bolsaBaseRate] <;> split <;> decide

/-! ### Art. 5 -/

/-- Source: Portaria 82-C/2020 [corpo] art. 5 n.º 1 (vigor 2020-12-25). IEFP share of the grant (90 %) as a rate
of the IAS. -/
def comparticipacaoIEFPRate (r : Rate) : Rate := r * 9 / 10

/-- Source: Portaria 82-C/2020 [corpo] art. 5 n.os 1 e 4 (vigor 2020-12-25). Remaining 10 % borne by the promoter
(for brigade projects of art. 2 n.º 3 it may be financed by the social-security protocol). -/
def remanescenteRate (r : Rate) : Rate := r - comparticipacaoIEFPRate r

/-- The 90 % split is exact for every grant of art. 4 n.os 1-2, and the promoter bears exactly 10 %. -/
theorem n5_1_divisao_exata (c : Destinatario) (q : Nat) (g : Bool) :
    comparticipacaoIEFPRate (bolsaRate c q g) * 10 = 9 * bolsaRate c q g ∧
    remanescenteRate (bolsaRate c q g) * 10 = bolsaRate c q g := by
  cases c <;> simp only [bolsaRate, bolsaBaseRate] <;> split <;>
    simp [comparticipacaoIEFPRate, remanescenteRate]

/-- Source: Portaria 82-C/2020 [corpo] art. 5 n.º 3 (vigor 2020-12-25). When the promoter cannot provide transport,
IEFP pays the transport subsidy in full up to 10 % of the IAS (10⁻⁵ cent). -/
def transporteIEFP (ias despesa : Cents) (entidadeNaoAsseguraTransporte : Bool) : Int :=
  if entidadeNaoAsseguraTransporte then min (despesa * 100000) (scaled ias 10000) else 0

/-- Source: Portaria 82-C/2020 [corpo] art. 5 n.os 5 e 6 (vigor 2020-12-25). Digital certification or signature
recognition is required for the acceptance term, except for an extension addendum. -/
def exigeCertificacaoOuReconhecimento (aditamentoProrrogacao : Bool) : Bool := !aditamentoProrrogacao

/-- Any justified transport cost above 10 % IAS is left to the promoter: IEFP never pays more than 10 % IAS. -/
theorem n5_3_iefp_teto (ias d : Cents) (b : Bool) (hi : 0 ≤ ias) :
    transporteIEFP ias d b ≤ scaled ias 10000 := by
  unfold transporteIEFP scaled; unfold Cents at *; split <;> omega

/-! ### Art. 5-A -/

structure CasoPremio where
  entidadePrivada : Bool
  contratoSemTermo : Bool
  diasUteisAposConclusao : Nat
  trabalhadoresApos : Nat
  trabalhadoresMesAnteriorInicio : Nat
  deriving Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.º 1 (vigor 2021-12-23). Private promoter hiring the participant
on an open-ended contract within 20 working days of the project end, raising headcount above the month before the
project started. -/
def elegivelPremio (c : CasoPremio) : Bool :=
  c.entidadePrivada && c.contratoSemTermo && decide (c.diasUteisAposConclusao ≤ 20) &&
  decide (c.trabalhadoresMesAnteriorInicio < c.trabalhadoresApos)

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.os 1 a 3 (vigor 2021-12-23). Premium as a rate of the IAS:
16 IAS, +30 % when majorated, prorated on a 40-hour week for part-time. -/
def premioRate (majorado : Bool) (horasSemanais : Nat) : Rate :=
  (if majorado then 1600000 * 130 / 100 else 1600000) * (min horasSemanais 40 : Nat) / 40

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.os 7 e 8 (vigor 2021-12-23). Instalments paid: 60 % after the
contracts start, 20 % in the 7th and 20 % in the 13th month, the last two only if contract and level are kept. -/
def pagoRate (total : Rate) (mantido7 mantido13 : Bool) : Rate :=
  total * 60 / 100 + (if mantido7 then total * 20 / 100 else 0) + (if mantido7 && mantido13 then total * 20 / 100 else 0)

/-- Cause of termination of the supported contract. -/
inductive CausaCessacao
  | denunciaTrabalhador | caducidadeImpossibilidade | despedimentoJustaCausa | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.os 9 a 11 (vigor 2021-12-23). Restitution: proportional for the
three causes of n.º 10, total otherwise. Amount ×12; proportional = received × unfulfilled months (reading). -/
def restituicaoX12 (recebido : Int) (causa : CausaCessacao) (mesesCumpridos : Nat) : Int :=
  match causa with
  | .outra => 12 * recebido
  | _ => recebido * ((12 - mesesCumpridos : Nat) : Int)

/-- Reason a worker left. -/
inductive SaidaTrabalhador
  | iniciativaPropria | invalidez | falecimento | reformaVelhice | despedimentoJustaCausa
  | caducidadeTermoArt140n2ad | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.º 12 (vigor 2021-12-23). Departures that do not count against the
employment level. -/
def saidaDescontaNivel : SaidaTrabalhador → Bool
  | .outra => true
  | _ => false

/-- Source: Portaria 82-C/2020 [corpo] art. 5-A n.os 4 e 13 (vigor 2021-12-23). Breach of the level obligation: in
some month 0..11 the level is below target and not restored in the following month. -/
def incumprimentoNivel (nivel : Nat → Nat) (alvo : Nat) : Bool :=
  (List.range 12).any (fun i => decide (nivel i < alvo) && decide (nivel (i + 1) < alvo))

/-- Full-time premium is 16 IAS or 20,8 IAS; part-time scales exactly with the hours. -/
theorem n5A_valores (h : Nat) (hh : h ≤ 40) :
    premioRate false 40 = 1600000 ∧ premioRate true 40 = 2080000 ∧
    premioRate false h = 40000 * h ∧ premioRate true h = 52000 * h := by
  simp only [premioRate, Nat.min_eq_left hh]; refine ⟨by decide, by decide, ?_, ?_⟩ <;> simp <;> unfold Rate <;> omega

/-- The instalments add up to the whole premium when obligations are kept, and the first (60 %) is never at risk. -/
theorem n5A_7_prestacoes (h : Nat) (m : Bool) (a b : Bool) :
    pagoRate (premioRate m h) true true = premioRate m h ∧
    premioRate m h * 60 / 100 ≤ pagoRate (premioRate m h) a b := by
  unfold pagoRate premioRate
  cases m <;> cases a <;> cases b <;> simp <;> unfold Rate <;> omega

/-- A drop in the last obligation month is judged by the 13th month (outside the 12-month period). -/
theorem n5A_13_ultimo_mes :
    incumprimentoNivel (fun i => if i = 11 then 4 else 5) 5 = false ∧
    incumprimentoNivel (fun i => if i ≥ 11 then 4 else 5) 5 = true := by decide

/-! ### Art. 6 -/

/-- Source: Portaria 82-C/2020 [corpo] art. 6 n.º 2 (vigor 1900-01-01). IEFP decision within two working days of
the request. -/
def decisaoMedidaTempestiva (diasUteisDesdePedido : Nat) : Bool := decide (diasUteisDesdePedido ≤ 2)

/-- Source: Portaria 82-C/2020 [corpo] art. 6 n.º 3 (vigor 1900-01-01). The promoter returns the acceptance term
within five working days of the approval notification. -/
def aceitacaoMedidaTempestiva (diasUteisDesdeNotificacao : Nat) : Bool := decide (diasUteisDesdeNotificacao ≤ 5)

/-! ### Art. 7 -/

/-- Source: Portaria 82-C/2020 [corpo] art. 7 n.os 1 a 3 (vigor 2020-09-17). The CEI/CEI+ top-up applies to
projects in art. 2 entities and areas, decided after entry into force or in execution, effects from 2020-03-01,
during three months. -/
def regimeCEIAplicavel (projetoEntidadeArt2 decididaAposVigorOuEmExecucao : Bool) (mes : Date)
    (mesDoRegime : Nat) : Bool :=
  projetoEntidadeArt2 && decididaAposVigorOuEmExecucao && decide ((⟨2020, 3, 1⟩ : Date) ≤ mes) &&
  decide (mesDoRegime < 3)

/-- Source: Portaria 82-C/2020 [corpo] art. 7 n.º 4 (vigor 2020-09-17). Top-up as a rate of the IAS: 0,8 IAS for
recipients of unemployment or social unemployment subsidy, 0,5 IAS for the others (fully paid by IEFP, n.º 5). -/
def majoracaoCEIRate (subsidioDesempregoOuSocial : Bool) : Rate :=
  if subsidioDesempregoOuSocial then 80000 else 50000

/-- Source: Portaria 82-C/2020 [corpo] art. 7 n.os 4 e 5 (vigor 2020-09-17). Monthly top-up in 10⁻⁵ cent. -/
def majoracaoCEI (ias : Cents) (subsidiado aplicavel : Bool) : Int :=
  if aplicavel then scaled ias (majoracaoCEIRate subsidiado) else 0

/-! ### Art. 7-A -/

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.os 1 e 3 (vigor 2021-06-25). Cumulative requirements: private
entity of art. 2 n.os 1/8 in the area, open-term contract to substitute an absent or impeded worker, hiring a
registered unemployed person. -/
def incentivoElegivel (e : Entidade) (termoIncertoSubstituicao desempregadoInscrito : Bool) : Bool :=
  elegivelIncentivo e && termoIncertoSubstituicao && desempregadoInscrito

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.º 2 (vigor 2021-06-25). 25 % of the IAS per month of execution,
at most three months, extendable by an equal period (total, rate of the IAS). -/
def incentivoRate (mesesExecucao : Nat) (prorrogado : Bool) : Rate :=
  25000 * (min mesesExecucao (if prorrogado then 6 else 3) : Nat)

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.º 4 (vigor 2021-06-25). Document required with the request:
a commitment declaration if filed before the contract, a copy of the contract if after. -/
inductive DocumentoPedido | declaracaoCompromisso | copiaContrato deriving DecidableEq, Repr

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.º 4 (vigor 2021-06-25). Which document goes with the request. -/
def documentoExigido (pedidoAnteriorAoContrato : Bool) : DocumentoPedido :=
  if pedidoAnteriorAoContrato then .declaracaoCompromisso else .copiaContrato

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.os 5 e 6 (vigor 2021-06-25). Decision within five working days;
acceptance term returned within five working days of the notification. -/
def prazosIncentivoCumpridos (diasUteisDecisao diasUteisAceitacao : Nat) : Bool :=
  decide (diasUteisDecisao ≤ 5) && decide (diasUteisAceitacao ≤ 5)

/-- Source: Portaria 82-C/2020 [corpo] art. 7-A n.º 8 (vigor 2021-06-25). After approval on a prior commitment,
the contract copy must be presented within 30 days (calendar, from the approval notification). -/
def copiaContratoTempestiva (notificacaoAprovacao entrega : Date) : Bool :=
  decide (entrega ≤ notificacaoAprovacao.addDays 30)

/-- The incentive never exceeds 1,5 IAS in total (six months at 25 %). -/
theorem n7A_teto (m : Nat) (p : Bool) : incentivoRate m p ≤ 150000 := by
  unfold incentivoRate; cases p <;> simp <;> unfold Rate <;> omega

end Law.Acts.Portaria_82_C_2020.P007
