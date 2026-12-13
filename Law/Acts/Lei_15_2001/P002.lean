import Law.Common
import Law.Fiscal.RGIT
import Law.LGT.Deadlines

/-!
# RGIT (Lei 15/2001, anexo): appeal on review, common and customs crimes, customs coimas, arts. 113 and 115

## Articles formalized
* 86 (with 85): the only appeal from a review decision.
* Crimes: 88 (frustração de créditos), 89 (associação criminosa), 90 (desobediência qualificada),
  91 (violação de segredo), 93 and 94 (contrabando), 97-A (death-penalty and torture goods), 98, 99,
  100 (receptação), 101 (auxílio material), 106-A (admission of workers not communicated).
* Contra-ordenações: 108 (descaminho), 109, 109-A, 110, 110-A, 111, 111-A, 112, 112-A, 113, 115.

## Modelling choices and readings
* Prison is in days, 1 month = 30 and 1 year = 360 (as in `Law.Fiscal.RGIT`); only comparisons matter.
  "Até" without a minimum: 1 month of prison (CP art. 41.º n.º 1), 10 days of fine (RGIT art. 12.º n.º 1).
* A function of type `Option Pena` / `Option Coima` gives `none` when the article does not apply.
  "Se pena mais grave não lhe couber" is the input `maisGrave`: the other provision then applies.
* Legal persons: express frame if the article has one; otherwise the type frame doubled, up to 1920 days
  (art. 12.º n.ºs 2, 3); if the type has only prison (art. 89.º), the general 20 to 1920 days of n.º 2.
* Coimas are type frames. `moldura` applies negligence (24.º n.º 2), attempt (27.º n.º 4), legal person,
  minimum and ceilings (26.º). Whether a type maximum above the ceilings is "o contrário" of art. 26.º
  n.ºs 1 and 2 is the parameter `teto` (`true`: the ceilings bind).
* Art. 90: "em matéria de derrogação do sigilo bancário" may qualify only the judicial authority or every
  order in the sentence: parameter `todas`.
* Art. 91 n.º 3 does not repeat "sem estar devidamente autorizado" nor the intent of n.º 2; neither is added.
* Art. 108 n.º 1: the facts of art. 92.º are those of n.º 1 a) to d); undeclared cash (art. 92.º n.º 1 e))
  is dealt with by the special rule of art. 108.º n.º 6.
* Art. 109 n.º 1: whether the branch "de forma organizada" of art. 96.º n.º 1 also covers alíneas a) to e)
  is not clear in the text of art. 96.º: parameter `todasAsAlineas`.
* Art. 109 n.º 2 l): "não dispuser ou não actualizar … e não mantiver": parameter `cumulativa`.
* Art. 109-A n.º 1: the undue refund is read as a condition of punishment. It is not required in n.º 2.
* Art. 106-A: the 24 hours of CRC art. 29.º n.º 2 b) are counted as the day after the start; the six months
  run from date to date (CC art. 279.º c)), without moving a term that ends on a Sunday or holiday.

## Findings
* `limiar93_exato`: organised smuggling at exactly 15 000 € (50 000 € of goods) is no crime, while one cent
  less or more is.
* `n8_leituras_divergem_iff`: "esse dever" in art. 108 n.º 8 now follows the new n.º 7 and no longer the
  cash duty of n.º 6, for which it was written (Lei 53-A/2006 art. 95.º, then n.ºs 6 and 7).
* `negligencia109A_vazia_iff`: the negligence frame of art. 109-A is empty under 2000 € of fuel.
* `membro_acima_do_fundador`: a mere member of the association (2 to 8 years) is punished more than its
  founder (1 to 5), contrary to the scale of CP art. 299.º.

## Observations (not claimed as errors)
* `leituras86`: "pelo tribunal tributário … ou pelo Tribunal Central Administrativo" (art. 86) has to qualify
  "coima aplicada"; tied to "decisão proferida" it contradicts art. 85 n.º 1.
* `agravamento109n6_so_tentativa`: if the ceilings of art. 26.º bind, doubling the maximum (109 n.º 6)
  changes nothing for a consummated offence; n.º 6 makes sense only as an exception to them.
* `tentativas`: an attempt is punishable under arts. 93, 97-A, 99, 89 and 100 n.º 2, not under 88, 90, 91,
  94, 98, 100 n.º 1, 101 and 106-A.

## Left out
* How the court sets the sanction inside the frame, ancillary sanctions (art. 28.º), who is liable for the
  acts of a legal person (arts. 6.º, 7.º), and the content of the EU regulations and of the CIEC rules to
  which the articles refer (inputs).
-/

namespace Law.Acts.Lei_15_2001.P002
open Law Law.Date
open Law.Fiscal.RGIT (Person Culpa dbl cap26 floor26 yr)
open Law.LGT.Deadlines (addMonths)

/-! ## Art. 86.º: appeal from a review decision -/

/-- Who applied the coima or decided the review. -/
inductive Orgao
  | administracao
  | tributario1   -- tribunal tributário de 1.ª instância
  | tca           -- Tribunal Central Administrativo
  | sta           -- Supremo Tribunal Administrativo
  deriving DecidableEq, Repr

/-- The instance immediately above. The judicial appeal from the administration goes to the tax court of
1st instance (RGIT art. 80.º n.º 1). -/
def superior : Orgao → Option Orgao
  | .administracao => some .tributario1
  | .tributario1 => some .tca
  | .tca => some .sta
  | .sta => none

/-- Source: Lei 15/2001 [anexo] art. 85 n.ºs 1, 2 (vigor 1900-01-01). Court that reviews a coima, by who applied it. -/
def revisor (aplicou : Orgao) : Option Orgao := superior aplicou

/-- Source: Lei 15/2001 [anexo] art. 85 n.º 1 (vigor 1900-01-01). Appeal from the review of an administrative decision. -/
def recurso85 (aplicou : Orgao) : Option Orgao :=
  if aplicou = .administracao then (revisor aplicou).bind superior else none

/-- What "pelo tribunal tributário de 1.ª instância ou pelo Tribunal Central Administrativo" qualifies. -/
inductive Leitura86
  | aplicada    -- "coima aplicada pelo tribunal …"
  | proferida   -- "decisão proferida … pelo tribunal …"
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 86 (vigor 1900-01-01). The only appeal: to the tax section of the STA, and only on points of law. -/
def recurso86 (l : Leitura86) (aplicou : Orgao) (materiaDeDireito : Bool) : Option Orgao :=
  let tribunal := match l with
    | .aplicada => some aplicou
    | .proferida => revisor aplicou
  if (tribunal = some .tributario1 ∨ tribunal = some .tca) ∧ materiaDeDireito then some .sta else none

/-- Read as "coima aplicada pelo tribunal", art. 86 never meets art. 85 n.º 1. Read as "decisão proferida pelo
tribunal", it gives a coima applied by the administration a second appeal court, the STA besides the TCA. -/
theorem leituras86 :
    (∀ o, recurso85 o = none ∨ recurso86 .aplicada o true = none) ∧
    recurso85 .administracao = some .tca ∧ recurso86 .proferida .administracao true = some .sta := by
  refine ⟨fun o => ?_, by decide, by decide⟩
  cases o <;> decide

/-! ## Penalties for crimes -/

/-- Penalty of a crime: prison (days) or, in alternative, a fine (day-fines); and the frame that the
article itself sets for legal persons, if any. -/
structure Pena where
  prisao : Nat × Nat
  multa : Option (Nat × Nat)
  coletiva : Option (Nat × Nat) := none
  deriving DecidableEq, Repr

/-- "Prisão até `p` ou multa até `m` dias": general minimum of 1 month (CP 41.º n.º 1) and of 10 days (RGIT 12.º n.º 1). -/
def ate (p m : Nat) : Pena := ⟨(30, p), some (10, m), none⟩

/-- Source: Lei 15/2001 [anexo] art. 12 n.ºs 2, 3 (vigor 1900-01-01). Fine for a legal person, in days. -/
def multaColetiva (p : Pena) : Nat × Nat :=
  match p.coletiva, p.multa with
  | some f, _ => f
  | none, some (lo, hi) => (max 20 (min (2 * lo) 1920), min (2 * hi) 1920)
  | none, none => (20, 1920)

/-- Source: DL 48/1995 [corpo] art. 73 n.º 1 a), b), c) (vigor 2017-11-21). Frame after special attenuation. -/
def atenuada (p : Pena) : Pena :=
  { prisao := (if 3 * yr ≤ p.prisao.1 then p.prisao.1 / 5 else 30, p.prisao.2 - p.prisao.2 / 3)
    multa := p.multa.map fun f => (10, f.2 - f.2 / 3)
    coletiva := p.coletiva.map fun f => (20, f.2 - f.2 / 3) }

/-- Source: DL 48/1995 [corpo] art. 23 n.º 1 (vigor 1900-01-01). An attempt is punishable if the law says so or the maximum is over 3 years. -/
def tentativaPunivel (expressa : Bool) (p : Pena) : Bool := expressa || decide (3 * yr < p.prisao.2)

/-! ### Art. 88.º: frustração de créditos -/

structure Frustracao where
  /-- the tax is already assessed or being assessed -/
  tributoLiquidadoOuEmLiquidacao : Bool
  /-- there is a debt to the social security institutions -/
  dividaSegSocial : Bool
  /-- the agent knows it -/
  sabe : Bool
  /-- intention to frustrate, in whole or in part, the tax credit -/
  intencao : Bool

def Frustracao.credito (f : Frustracao) : Bool :=
  f.sabe && (f.tributoLiquidadoOuEmLiquidacao || f.dividaSegSocial)

/-- What was done to the assets. -/
inductive AtoPatrimonio
  | alienar | danificar | ocultar | fazerDesaparecer | onerar
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 88 n.º 1 (vigor 2015-01-01). The debtor who disposes of, damages, hides, makes disappear or encumbers his own assets: 1 to 2 years or up to 240 days. -/
def pena88n1 (f : Frustracao) (temDeEntregar : Bool) (ato : Option AtoPatrimonio) : Option Pena :=
  if f.credito && f.intencao && temDeEntregar && ato.isSome then some ⟨(yr, 2 * yr), some (10, 240), none⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 88 n.º 2 (vigor 2015-01-01). Whoever takes part in acts or contracts that transfer or encumber assets, with that intention and those effects: up to 1 year or 120 days. -/
def pena88n2 (f : Frustracao) (outorgaTransferenciaOuOneracao efeitos : Bool) : Option Pena :=
  if f.credito && f.intencao && outorgaTransferenciaOuOneracao && efeitos then some (ate yr 120) else none

/-! ### Art. 89.º: associação criminosa -/

inductive Papel
  | promover | fundar | apoiar | chefiar | dirigir | fazerParte
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 89 n.ºs 1, 2, 3 (vigor 2012-01-01). Frame by role: 1 to 5 years to promote, found or support; 2 to 8 to lead, direct or belong. -/
def moldura89 : Papel → Pena
  | .promover | .fundar | .apoiar => ⟨(yr, 5 * yr), none, none⟩
  | .chefiar | .dirigir | .fazerParte => ⟨(2 * yr, 8 * yr), none, none⟩

/-- Source: Lei 15/2001 [anexo] art. 89 n.ºs 1, 2, 3 (vigor 2012-01-01). Applies if the group aims at tax crimes and no other criminal law sets a graver penalty. -/
def pena89 (dirigidaACrimesTributarios maisGrave : Bool) (p : Papel) : Option Pena :=
  if dirigidaACrimesTributarios && !maisGrave then some (moldura89 p) else none

/-- Source: Lei 15/2001 [anexo] art. 89 n.º 4 (vigor 2012-01-01). Condition for the (optional) special attenuation or absence of punishment. -/
def colaborou89 (impediu esforcouSeSeriamente comunicou permitiuEvitarCrimes : Bool) : Bool :=
  impediu || esforcouSeSeriamente || (comunicou && permitiuEvitarCrimes)

/-- Source: Lei 15/2001 [anexo] art. 89 n.º 4 (vigor 2012-01-01). Outcomes open to the court: `none` is no punishment. -/
def desfechos89 (p : Papel) (colaborou : Bool) : List (Option Pena) :=
  some (moldura89 p) :: if colaborou then [some (atenuada (moldura89 p)), none] else []

/-- Source: DL 48/1995 [corpo] art. 299 n.ºs 1, 2, 3 (vigor 2007-09-15). The general crime: members have the 1 to 5 years of the founders. -/
def moldura299 : Papel → Pena
  | .promover | .fundar | .apoiar | .fazerParte => ⟨(yr, 5 * yr), none, none⟩
  | .chefiar | .dirigir => ⟨(2 * yr, 8 * yr), none, none⟩

/-- **Finding.** For tax crimes a mere member faces more than the founder; the two laws differ only there. -/
theorem membro_acima_do_fundador :
    (moldura89 .fundar).prisao.1 < (moldura89 .fazerParte).prisao.1 ∧
    (moldura89 .fundar).prisao.2 < (moldura89 .fazerParte).prisao.2 ∧
    ∀ p, moldura89 p ≠ moldura299 p ↔ p = .fazerParte := by
  refine ⟨by decide, by decide, fun p => ?_⟩
  cases p <;> decide

/-! ### Art. 90.º: desobediência qualificada -/

inductive Emissor
  | diretorGeralImpostos        -- or legal substitute
  | diretorGeralAlfandegas      -- or legal substitute
  | autoridadeJudicial
  | outro
  deriving DecidableEq, Repr

structure Ordem where
  emissor : Emissor
  legitima : Bool
  regularmenteComunicada : Bool
  /-- the order concerns the lifting of bank secrecy (for a court: it is competent in that matter) -/
  derrogacaoSigilo : Bool

/-- Source: Lei 15/2001 [anexo] art. 90 (vigor 1900-01-01). Disobeying an order due: up to 2 years or 240 days. `todas`: the bank secrecy matter qualifies the orders of the directors-general too. -/
def pena90 (todas : Bool) (o : Ordem) (obedeceu : Bool) : Option Pena :=
  let abrangida := match o.emissor with
    | .diretorGeralImpostos | .diretorGeralAlfandegas => !todas || o.derrogacaoSigilo
    | .autoridadeJudicial => o.derrogacaoSigilo
    | .outro => false
  if abrangida && o.legitima && o.regularmenteComunicada && !obedeceu then some (ate (2 * yr) 240) else none

/-! ### Arts. 91.º and 115.º: secrecy -/

structure Revelacao where
  /-- tax secret -/
  segredoFiscal : Bool
  /-- contributory situation before social security -/
  situacaoContributiva : Bool
  /-- known in the exercise of the functions or because of them (n.ºs 2, 3: or entrusted) -/
  porCausaDasFuncoes : Bool
  revelou : Bool
  aproveitou : Bool
  justaCausa : Bool
  consentimento : Bool
  funcionario : Bool
  autorizado : Bool
  /-- intention of an illegitimate benefit for himself or another -/
  intencaoBeneficio : Bool
  /-- intention to harm the public interest, the social security system or third parties -/
  intencaoPrejuizo : Bool
  /-- secret obtained through the lifting of bank secrecy or of another legal duty of secrecy -/
  obtidoPorDerrogacao : Bool

/-- Source: Lei 15/2001 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Intentional disclosure or use, without just cause and without consent: up to 1 year or 240 days. -/
def pena91n1 (r : Revelacao) (k : Culpa) : Option Pena :=
  if (r.segredoFiscal || r.situacaoContributiva) && r.porCausaDasFuncoes && (r.revelou || r.aproveitou) &&
      !r.justaCausa && !r.consentimento && decide (k = .dolo) then some (ate yr 240) else none

/-- Source: Lei 15/2001 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Unauthorised disclosure by an official with the special intent: up to 3 years or 360 days. -/
def pena91n2 (r : Revelacao) : Option Pena :=
  if r.funcionario && !r.autorizado && r.revelou && r.porCausaDasFuncoes && (r.intencaoBeneficio || r.intencaoPrejuizo)
  then some (ate (3 * yr) 360) else none

/-- Source: Lei 15/2001 [anexo] art. 91 n.º 3 (vigor 1900-01-01). Same penalty for an official who reveals a secret obtained by lifting bank secrecy; no special intent asked. -/
def pena91n3 (r : Revelacao) : Option Pena :=
  if r.funcionario && r.revelou && r.porCausaDasFuncoes && r.obtidoPorDerrogacao then some (ate (3 * yr) 360) else none

/-! ### Arts. 93.º and 94.º: contrabando -/

/-- What is measured: the tax missing or, if no tax is due, the customs value of the goods (cents). -/
inductive Valor
  | prestacao (emFalta : Nat)
  | semPrestacao (valorMercadoria : Nat)
  deriving DecidableEq, Repr

def Valor.montante : Valor → Nat
  | .prestacao t => t
  | .semPrestacao v => v

/-- 15 000 € of tax, 50 000 € of goods. -/
def Valor.limiar : Valor → Nat
  | .prestacao _ => 1500000
  | .semPrestacao _ => 5000000

/-- The branch "ou ainda, quando inferiores a estes valores e com a intenção de os iludir". -/
structure Modo where
  /-- intention to stay under the values -/
  intencaoDeIludir : Bool
  organizada : Bool
  dimensaoInternacional : Bool

def Modo.agravado (m : Modo) : Bool := m.intencaoDeIludir && (m.organizada || m.dimensaoInternacional)

/-- Value condition of arts. 92.º n.º 1 and 93.º n.º 1: over the value, or under it in the aggravated mode. -/
def crimePeloValor (v : Valor) (m : Modo) : Bool :=
  decide (v.limiar < v.montante) || (decide (v.montante < v.limiar) && m.agravado)

structure Circulacao where
  colocouOuDeteveEmCirculacao : Bool
  noInteriorDoTerritorio : Bool
  violaLeisAduaneirasDeCirculacao : Bool
  comGuiasOuDocumentos : Bool
  comSelosOuMarcas : Bool

def Circulacao.facto (c : Circulacao) : Bool :=
  c.colocouOuDeteveEmCirculacao && c.noInteriorDoTerritorio && c.violaLeisAduaneirasDeCirculacao &&
    (!c.comGuiasOuDocumentos || !c.comSelosOuMarcas)

/-- Source: Lei 15/2001 [anexo] art. 93 n.º 1 (vigor 2015-01-01). Circulation without documents or seals, over the value or organised: up to 3 years or 360 days. -/
def pena93 (c : Circulacao) (v : Valor) (m : Modo) : Option Pena :=
  if c.facto && crimePeloValor v m then some (ate (3 * yr) 360) else none

/-- **Finding.** In the aggravated mode every amount is a crime except the limit itself, because the text asks
for values "superior" or "inferiores". The fact then is only a contra-ordenação (art. 108). -/
theorem limiar93_exato (c : Circulacao) (v : Valor) (m : Modo) (hc : c.facto = true) (hm : m.agravado = true) :
    pena93 c v m = none ↔ v.montante = v.limiar := by
  simp [pena93, crimePeloValor, hc, hm]
  omega

/-- Source: Lei 15/2001 [anexo] art. 94 (vigor 1900-01-01). Goods of restricted circulation meant for trade, other than fish, on a vessel of up to 750 t: up to 3 years or 360 days, whatever their value. -/
def pena94 (arqueacao : Nat) (circulacaoCondicionada destinadasAComercio pescado : Bool) : Option Pena :=
  if arqueacao ≤ 750 ∧ circulacaoCondicionada ∧ destinadasAComercio ∧ ¬ pescado then some (ate (3 * yr) 360) else none

/-! ### Art. 97.º-A: goods for the death penalty or torture -/

/-- Annexes of Regulation (CE) 1236/2005. -/
inductive Anexo
  | II    -- goods with no practical use other than the death penalty or torture
  | III   -- goods that could be used for torture
  deriving DecidableEq, Repr

inductive Sentido | entrada | saida
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 97-A n.ºs 1, 2 (vigor 2012-01-01). Annex II, in or out: 1 to 5 years, legal persons 240 to 1200 days; annex III, only out: up to 3 years or 360 days. -/
def pena97A (a : Anexo) (s : Sentido) (comAutorizacoes apresentadas : Bool) : Option Pena :=
  if comAutorizacoes && apresentadas then none else
  match a, s with
  | .II, _ => some ⟨(yr, 5 * yr), none, some (240, 1200)⟩
  | .III, .saida => some (ate (3 * yr) 360)
  | .III, .entrada => none

/-! ### Arts. 98.º and 99.º: customs guarantees, marks and seals -/

/-- Source: Lei 15/2001 [anexo] art. 98 n.º 1 (vigor 2009-01-01). Owner, depositary, carrier or customs declarant of seized goods who disposes of, encumbers, destroys, damages or spoils them, at the seizure or later. -/
def pena98n1 (donoDepositarioTransportadorOuDeclarante apreendidasNosTermosDaLei : Bool)
    (alienouOnerouDestruiuDanificouOuInutilizou : Bool) : Option Pena :=
  if donoDepositarioTransportadorOuDeclarante && apreendidasNosTermosDaLei &&
      alienouOnerouDestruiuDanificouOuInutilizou then some (ate (3 * yr) 360) else none

/-- Source: Lei 15/2001 [anexo] art. 98 n.º 2 (vigor 2009-01-01). Same penalty for who, knowing of proceedings under the RGIT against him or a co-participant, destroys, disposes of or encumbers goods seized or arrested as a guarantee, even for a debt of another. -/
def pena98n2 (sabeDoProcesso apreendidosOuArrestadosEmGarantia destruiuAlienouOuOnerou : Bool) : Option Pena :=
  if sabeDoProcesso && apreendidosOuArrestadosEmGarantia && destruiuAlienouOuOnerou
  then some (ate (3 * yr) 360) else none

/-- Source: Lei 15/2001 [anexo] art. 99 n.º 1 (vigor 1900-01-01). Opening, breaking or spoiling, even in part, customs marks or seals put by a competent official to identify or secure goods under control, or to certify a seizure or other measure. -/
def pena99 (abriuRompeuOuInutilizou prescritosNasLeisAduaneiras apostosPorFuncionarioCompetente : Bool)
    (mercadoriaSobFiscalizacao certificaProvidenciaCautelar : Bool) : Option Pena :=
  if abriuRompeuOuInutilizou && prescritosNasLeisAduaneiras && apostosPorFuncionarioCompetente &&
      (mercadoriaSobFiscalizacao || certificaProvidenciaCautelar) then some (ate (3 * yr) 360) else none

/-! ### Arts. 100.º and 101.º: receptação and material aid -/

structure Recetacao where
  /-- goods that are the object of a customs crime -/
  objetoDeCrimeAduaneiro : Bool
  /-- intention of a patrimonial advantage for himself or a third party -/
  intencaoDeVantagem : Bool
  /-- hid, took in pledge, acquired, held, kept, passed on, helped to pass on, or secured possession -/
  conduta : Bool
  /-- the agent lives of it -/
  modoDeVida : Bool

/-- Source: Lei 15/2001 [anexo] art. 100 n.ºs 1, 2 (vigor 1900-01-01). Up to 3 years or 360 days; as a way of life, up to 5 years or 600 days. -/
def pena100 (r : Recetacao) : Option Pena :=
  if r.objetoDeCrimeAduaneiro && r.intencaoDeVantagem && r.conduta then
    some (if r.modoDeVida then ate (5 * yr) 600 else ate (3 * yr) 360)
  else none

/-- Source: Lei 15/2001 [anexo] art. 100 n.ºs 3, 4 (vigor 1900-01-01). The court may attenuate freely or exempt: goods handed to the competent authority and true source named, before or during the criminal case; not if it is proved to be a way of life, nor after a conviction for the crime of n.º 1. -/
def podeAtenuarOuIsentar100 (antesOuNoDecursoDoProcesso entregou indicouComVerdade : Bool)
    (provadoModoDeVida jaCondenadoN1 : Bool) : Bool :=
  antesOuNoDecursoDoProcesso && entregou && indicouComVerdade && !provadoModoDeVida && !jaCondenadoN1

/-- Source: Lei 15/2001 [anexo] art. 101 (vigor 1900-01-01). Helping another, materially, to profit from goods of a customs crime: up to 2 years or 240 days. -/
def pena101 (auxilioMaterial aproveitarBeneficioEconomico objetoDeCrimeAduaneiro : Bool) : Option Pena :=
  if auxilioMaterial && aproveitarBeneficioEconomico && objetoDeCrimeAduaneiro then some (ate (2 * yr) 240) else none

/-! ### Art. 106.º-A: admission of workers not communicated -/

/-- Source: Lei 110/2009 [anexo] art. 29 n.º 2 (vigor 2026-01-01). Last day to communicate: the start of the contract; the 24 hours after the start in the justified cases of alínea b). -/
def termoComunicacao (inicio : Date) (alineaB : Bool) : Date := if alineaB then addDays inicio 1 else inicio

/-- Source: Lei 15/2001 [anexo] art. 105 n.º 1 (vigor 2009-01-01). Penalty: up to 3 years or 360 days. -/
def pena105n1 : Pena := ate (3 * yr) 360

/-- Source: Lei 15/2001 [anexo] art. 106-A (vigor 1900-01-01). An employer with no communication (in the terms of CRC art. 29 n.ºs 1 to 3) within six months after the end of the legal period has the penalties of art. 105 n.º 1. `hoje` is the day of the check. -/
def pena106A (inicio : Date) (alineaB : Bool) (comunicou : Option Date) (hoje : Date) : Option Pena :=
  let limite := addMonths (termoComunicacao inicio alineaB) 6
  let falta := match comunicou with
    | some d => decide (limite < d)
    | none => decide (limite < hoje)
  if falta then some pena105n1 else none

example : pena106A ⟨2026, 1, 15⟩ false (some ⟨2026, 7, 15⟩) ⟨2026, 12, 1⟩ = none := by decide
example : pena106A ⟨2026, 1, 15⟩ false (some ⟨2026, 7, 16⟩) ⟨2026, 12, 1⟩ = some pena105n1 := by decide

/-! ### Attempts -/

/-- Crimes of this batch, for the rule on attempts. -/
inductive Crime
  | c88n1 | c88n2 | c89 (p : Papel) | c90 | c91n1 | c91n2 | c91n3 | c93 | c94 | c97An1 | c97An2 | c98 | c99
  | c100n1 | c100n2 | c101 | c106A
  deriving DecidableEq, Repr

def Crime.pena : Crime → Pena
  | .c88n1 => ⟨(yr, 2 * yr), some (10, 240), none⟩
  | .c88n2 => ate yr 120
  | .c89 p => moldura89 p
  | .c90 | .c101 => ate (2 * yr) 240
  | .c91n1 => ate yr 240
  | .c97An1 => ⟨(yr, 5 * yr), none, some (240, 1200)⟩
  | .c100n2 => ate (5 * yr) 600
  | .c91n2 | .c91n3 | .c93 | .c94 | .c97An2 | .c98 | .c99 | .c100n1 | .c106A => ate (3 * yr) 360

/-- Source: Lei 15/2001 [anexo] art. 93 n.º 2 (vigor 2015-01-01). "A tentativa é punível"; the same in 97-A n.º 3 and 99 n.º 2. -/
def Crime.tentativaExpressa : Crime → Bool
  | .c93 | .c97An1 | .c97An2 | .c99 => true
  | _ => false

/-- Source: Lei 15/2001 [anexo] art. 97-A n.º 3 (vigor 2012-01-01). An attempt is punishable by express words (93, 97-A, 99) or by the subsidiary rule of CP art. 23 n.º 1 (RGIT art. 3 a)). -/
def Crime.tentativa (c : Crime) : Bool := tentativaPunivel c.tentativaExpressa c.pena

theorem tentativas (c : Crime) :
    c.tentativa = true ↔ c = .c93 ∨ c = .c97An1 ∨ c = .c97An2 ∨ c = .c99 ∨ c = .c100n2 ∨ ∃ p, c = .c89 p := by
  cases c with
  | c89 p => cases p <;> simp [Crime.tentativa, tentativaPunivel, Crime.tentativaExpressa, Crime.pena, moldura89, yr]
  | _ => simp [Crime.tentativa, tentativaPunivel, Crime.tentativaExpressa, Crime.pena, ate, yr]

/-! ## Contra-ordenações: frames -/

/-- Type frame of a coima, in cents. `soNegligencia`: the type is written for negligence, so that the
halving of art. 24 n.º 2 does not apply. -/
structure Coima where
  lo : Nat
  hi : Nat
  soNegligencia : Bool := false
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 26 n.ºs 1 to 4 (vigor 2012-01-01), with arts. 24 n.º 2 and 27 n.º 4 (vigor 1900-01-01). Applicable frame. `teto`: the ceilings of art. 26 n.ºs 1 and 2 bind this type. -/
def moldura (teto : Bool) (c : Coima) (p : Person) (k : Culpa) (tentada : Bool) : Coima :=
  let t := if tentada then 2 else 1
  let n := if k = .neg ∧ c.soNegligencia = false then 2 else 1
  let h := dbl p * c.hi / t / n
  { c with lo := max (dbl p * c.lo / t) floor26, hi := if teto then min h (cap26 p k) else h }

/-! ### Art. 108.º: descaminho -/

/-- Articles whose facts are punished here when they are no crime. -/
inductive Crime108 | a92 | a93 | a95
  deriving DecidableEq, Repr

/-- Value condition of each crime; art. 95.º (vigor 2015-01-01) has no branch for organised conduct. -/
def crimeValor108 (a : Crime108) (v : Valor) (m : Modo) : Bool :=
  match a with
  | .a92 | .a93 => crimePeloValor v m
  | .a95 => decide (v.limiar < v.montante)

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 1 (vigor 2021-02-27). 250 € to 165 000 €. -/
def coima108 : Coima := ⟨25000, 16500000, false⟩

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 1 (vigor 2021-02-27). Facts of arts. 92, 93 or 95 that are no crime because of the value, or done by negligence whatever the value. -/
def descaminho108n1 (a : Crime108) (factoDescrito : Bool) (v : Valor) (m : Modo) (k : Culpa) : Option Coima :=
  if factoDescrito && (decide (k = .neg) || !crimeValor108 a v m) then some coima108 else none

/-- What happens to the means of transport. -/
inductive DestinoTransporte
  | semPerda
  | perda
  | infratorPagaOValor    -- art. 19.º n.º 1 a)
  | quantiaRazoavel       -- art. 19.º n.º 1 b): the court sets an amount
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 2 (vigor 2021-02-27). Loss of the transport used in the offence of n.º 1 if the goods concerned are the more valuable part of the load and worth over 3750 €, with the exceptions of art. 19 n.º 1. -/
def transporte108 (usadoNaContraOrdenacaoDoN1 : Bool) (valorInfracao valorRestante : Nat)
    (semConhecimentoNemNegligenciaDoDono desproporcionada : Bool) : DestinoTransporte :=
  if usadoNaContraOrdenacaoDoN1 ∧ valorRestante < valorInfracao ∧ 375000 < valorInfracao then
    if semConhecimentoNemNegligenciaDoDono then .infratorPagaOValor
    else if desproporcionada then .quantiaRazoavel
    else .perda
  else .semPerda

/-- Facts of n.ºs 3 and 5. -/
inductive Facto108
  /-- 3 a) breach of the rules of the customs procedures or destinations -/
  | regimeOuDestinoViolado
  /-- 3 b) goods diverted from the purpose of the procedure -/
  | desvioDoFim
  /-- 3 c) goods under domiciliation used or changed unlawfully before clearance, or stored elsewhere -/
  | domiciliacao (utilizadasOuModificadasIlicitamente armazenadasNoutroLocal impedeOuDificultaAcaoAduaneira : Bool)
  /-- 3 d) parts imported on several forms that make a new product once assembled in the country -/
  | componentesSeparados (variosFormularios formamProdutoNovo : Bool)
      (finalidadeDeIludirPrestacao subtrairAContingentacao : Bool)
  /-- 5 goods imported with exemption for social, cultural or philanthropic ends, used otherwise or given away -/
  | bensIsentos (afetosOuCedidosAOutrosFins violaORegime : Bool)

/-- Source: Lei 15/2001 [anexo] art. 108 n.ºs 3, 5 (vigor 2021-02-27). The "mesma coima" of n.º 1. In 3 c) the hindrance to customs is read with the storage elsewhere. -/
def descaminho108n3n5 : Facto108 → Option Coima
  | .regimeOuDestinoViolado | .desvioDoFim => some coima108
  | .domiciliacao u a i => if u || (a && i) then some coima108 else none
  | .componentesSeparados f n p c => if f && n && (p || c) then some coima108 else none
  | .bensIsentos a v => if a && v then some coima108 else none

/-- The two duties to inform. -/
inductive Dever
  | dinheiroLiquido       -- n.º 6
  | informacoesPrevias    -- n.º 7
  deriving DecidableEq, Repr

structure Informacao where
  prestada : Bool
  correta : Bool
  completa : Bool
  /-- the wrong or missing items can be supplied, or ordered to be supplied, at the control -/
  supriveisNoControlo : Bool
  culposas : Bool

/-- Which duty is "esse dever" in n.º 8. -/
inductive Leitura108n8
  | dinheiro    -- the cash duty ("formulário", "declarante"), as when the rule was written
  | anterior    -- the duty named just before, in n.º 7
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 8 (vigor 2021-02-27). Wrong or incomplete information counts as a breach, unless it can be supplied at the control and there is no fault. -/
def incumprimentoPresumido (i : Informacao) : Bool :=
  !(i.correta && i.completa) && !(i.supriveisNoControlo && !i.culposas)

/-- Source: Lei 15/2001 [anexo] art. 108 n.ºs 6, 7, 8 (vigor 2021-02-27). The duty was not fulfilled: no information, or the case of n.º 8 for the duty it covers. -/
def violou (l : Leitura108n8) (d : Dever) (i : Informacao) : Bool :=
  let coberto := match l, d with
    | .dinheiro, .dinheiroLiquido | .anterior, .informacoesPrevias => true
    | _, _ => false
  !i.prestada || (coberto && incumprimentoPresumido i)

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 6 (vigor 2021-02-27). 1000 € to 165 000 €. -/
def coima108n6 : Coima := ⟨100000, 16500000, false⟩

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 6 (vigor 2021-02-27). Cash of 10 000 € or more carried by the person in one trip, entering or leaving the country, without fulfilling the duty to declare. -/
def descaminho108n6 (l : Leitura108n8) (montante : Nat) (entradaOuSaida transportadoPorSi : Bool) (i : Informacao) :
    Option Coima :=
  if entradaOuSaida && transportadoPorSi && decide (1000000 ≤ montante) && violou l .dinheiroLiquido i
  then some coima108n6 else none

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 7 (vigor 2021-02-27). Prior information on goods under international restrictive measures not given to the AT, if no graver offence applies. -/
def descaminho108n7 (l : Leitura108n8) (exigiveisPorMedidasRestritivas maisGrave : Bool) (i : Informacao) : Option Coima :=
  if exigiveisPorMedidasRestritivas && !maisGrave && violou l .informacoesPrevias i then some coima108n6 else none

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 9 (vigor 2021-02-27). No reduction under art. 30 for undeclared cash, whatever the conditions met; a case must always be opened. -/
def reducao30 (d : Dever) (condicoesDoArt30 : Bool) : Bool := decide (d ≠ .dinheiroLiquido) && condicoesDoArt30

/-- **Finding.** The reading of "esse dever" decides, for both duties, every case of information that was given
but is wrong or incomplete without excuse, and only those. -/
theorem n8_leituras_divergem_iff (d : Dever) (i : Informacao) :
    violou .dinheiro d i ≠ violou .anterior d i ↔ i.prestada = true ∧ incumprimentoPresumido i = true := by
  cases d <;> cases h : i.prestada <;> cases h' : incumprimentoPresumido i <;> simp [violou, h, h']

/-- Source: Lei 15/2001 [anexo] art. 108 n.º 10 (vigor 2021-02-27). "A tentativa é punível": frame of an attempt, for any frame `c` of the article. -/
def tentativa108 (teto : Bool) (c : Coima) (p : Person) : Coima := moldura teto c p .dolo true

/-! ### Art. 109.º: introdução irregular no consumo -/

/-- Facts of art. 96.º. -/
inductive Facto96
  | alineasAE    -- n.º 1 a) to e)
  | alineaF      -- n.º 1 f): benefit by false declarations or other fraud
  | veiculo      -- n.º 2
  deriving DecidableEq, Repr

/-- Value condition of art. 96.º (vigor 2021-02-27); the value of the goods is net of tax. For vehicles there is
only the tax. -/
def crimeValor96 (todasAsAlineas : Bool) (f : Facto96) (v : Valor) (m : Modo) : Bool :=
  match f, v with
  | .alineasAE, v => if todasAsAlineas then crimePeloValor v m else decide (v.limiar < v.montante)
  | .alineaF, v => crimePeloValor v m
  | .veiculo, .prestacao t => crimePeloValor (.prestacao t) m
  | .veiculo, .semPrestacao _ => false

/-- Source: Lei 15/2001 [anexo] art. 109 n.ºs 5, 6 (vigor 2015-01-01). Half for products taxed at the zero rate; double the maximum for n.º 2 p). -/
def ajuste109 (taxaZero agravado : Bool) (c : Coima) : Coima :=
  let d := if taxaZero then 2 else 1
  { c with lo := c.lo / d, hi := (if agravado then 2 else 1) * (c.hi / d) }

/-- Source: Lei 15/2001 [anexo] art. 109 n.º 1 (vigor 2015-01-01). Facts of art. 96 that are no crime because of the value, or done by negligence: 1500 € to 165 000 €, halved if the products are taxed at the zero rate (n.º 5, which covers "os números anteriores"). -/
def introducao109n1 (todasAsAlineas taxaZero : Bool) (f : Facto96) (factoDescrito : Bool) (v : Valor) (m : Modo)
    (k : Culpa) : Option Coima :=
  if factoDescrito && (decide (k = .neg) || !crimeValor96 todasAsAlineas f v m)
  then some (ajuste109 taxaZero false ⟨150000, 16500000, false⟩) else none

/-- Facts of n.ºs 2 and 3. Alíneas g), i) and j) of n.º 2 are revoked. -/
inductive Facto109
  /-- a) accompanying documents, declarations of release for consumption or monthly sales summaries -/
  | a (apresentados nosTermosEPrazos : Bool)
  /-- b) products diverted from the purpose of the tax regime, or used in equipment without authorisation -/
  | b (desvioDoFim equipamentoNaoAutorizado semAutorizacaoPreviaAT : Bool)
  /-- c) accounts of the CIEC; immediate entry of shipments, receipts and releases -/
  | c (temContabilidade inscreveImediatamente : Bool)
  /-- d) shipment under duty suspension; guarantee given and tax, in cents -/
  | d (garantiaExigivel : Bool) (garantia : Option Nat) (imposto : Nat)
  /-- e) storage in a tax warehouse other than the one specially authorised for the nature of the product -/
  | e (entrepostoAutorizado : Bool)
  /-- f) distinct products mixed -/
  | f (autorizacaoPrevia : Bool)
  /-- h) rules of the warehouses on entry and exit of products -/
  | h (cumpreRegras : Bool)
  /-- l) calibration certificates; meters, pipes, gauges and valves in good working order -/
  | l (temCertificados certificadosAtualizados instrumentosOperacionais : Bool)
  /-- m) features and metrological values of the equipment changed -/
  | m (comunicacaoPrevia : Bool)
  /-- n) price charged and approved retail price, if there is one -/
  | n (preco : Nat) (homologado : Option Nat)
  /-- o) inspection refused, obstructed or prevented, including information not given -/
  | o (recusouObstruiuOuImpediu : Bool)
  /-- p) rules on seals, packaging, holding or marketing, such as the quantity limits -/
  | p (violaRegras : Bool)
  /-- q) coloured and marked diesel bought or used -/
  | q (titularDoCartao : Bool)
  /-- r) exempt products used -/
  | r (reconhecimentoExigivel reconhecida : Bool)
  /-- 3 a) vehicle released, shipped, exported, used or held -/
  | veicA (obrigacoesCumpridas : Bool)
  /-- 3 b) vehicle used with documents or conditions, and period to present it to customs -/
  | veicB (documentosValidos dentroDasCondicoes apresentadoNoPrazo : Bool)
  /-- 3 c) conditions or charges that go with a tax benefit -/
  | veicC (violaCondicionalismos : Bool)
  /-- 3 d) transformation, change of chassis or engine, or use of a vehicle so transformed -/
  | veicD (implicaImpostoOuTaxaMaisElevada : Bool)
  /-- 3 e) tax benefit on a vehicle by false declarations or other fraud -/
  | veicE (obteveVantagem meioFraudulento : Bool)
  deriving DecidableEq

/-- Source: Lei 15/2001 [anexo] art. 109 n.ºs 2, 3 (vigor 2015-01-01). Whether the fact is an offence. `cumulativa`: alínea l) asks for both the certificates and the instruments to be at fault. -/
def punivel109 (cumulativa : Bool) : Facto109 → Bool
  | .a ap tp => !(ap && tp)
  | .b x y z => x || y || z
  | .c x y => !(x && y)
  | .d ex g i => (ex && g.isNone) || (match g with | some v => decide (v < i) | none => false)
  | .e aut | .f aut => !aut
  | .h ok => !ok
  | .l t a i => if cumulativa then !(t && a) && !i else !(t && a) || !i
  | .m com => !com
  | .n p h => match h with | some x => decide (p ≠ x) | none => false
  | .o x | .p x | .veicC x | .veicD x => x
  | .q t => !t
  | .r ex rec => ex && !rec
  | .veicA ok => !ok
  | .veicB d c pz => !(d && c && pz)
  | .veicE v f => v && f

/-- Only alínea p) of n.º 2 is aggravated. -/
def Facto109.agravado : Facto109 → Bool
  | .p _ => true
  | _ => false

/-- Source: Lei 15/2001 [anexo] art. 109 n.ºs 2, 3, 5, 6 (vigor 2015-01-01). 250 € to 165 000 €, with the adjustments of n.ºs 5 and 6. -/
def introducao109n2n3 (cumulativa taxaZero : Bool) (f : Facto109) : Option Coima :=
  if punivel109 cumulativa f then some (ajuste109 taxaZero f.agravado ⟨25000, 16500000, false⟩) else none

/-- Source: Lei 15/2001 [anexo] art. 109 n.º 4 (vigor 2015-01-01). "A tentativa é punível": frame of an attempt, for any frame of the article. -/
def tentativa109 (teto : Bool) (c : Coima) (p : Person) : Coima := moldura teto c p .dolo true

/-- Alínea l): the two readings part when exactly one of the two duties is breached. -/
theorem alineaL_leituras_iff (t a i : Bool) :
    punivel109 true (.l t a i) ≠ punivel109 false (.l t a i) ↔ (t && a) ≠ i := by
  cases t <;> cases a <;> cases i <;> decide

/-- If the ceilings of art. 26 bind, the doubled maximum of n.º 6 never shows in a consummated offence, for any
person, fault or tax rate. It shows only in an attempt on products taxed at the zero rate. -/
theorem agravamento109n6_so_tentativa (p : Person) (k : Culpa) (taxaZero tentada : Bool) :
    moldura true (ajuste109 taxaZero true ⟨25000, 16500000, false⟩) p k tentada ≠
      moldura true (ajuste109 taxaZero false ⟨25000, 16500000, false⟩) p k tentada ↔
    taxaZero = true ∧ tentada = true := by
  cases p <;> cases k <;> cases taxaZero <;> cases tentada <;> decide

/-! ### Art. 109.º-A: refund of the tax on professional diesel -/

inductive Facto109A
  | registoIndevido          -- n.º 1 a)
  | beneficioIndevido        -- n.º 1 b)
  | transferenciaParaOutro   -- n.º 2 a)
  | consumoIndevido          -- n.º 2 b)
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 109-A n.º 1 (vigor 2016-08-23). From 3000 € to three times the fuel wrongly declared or transferred, when that is higher. -/
def coima109A (abastecimentos : Nat) : Coima := ⟨300000, max 300000 (3 * abastecimentos), false⟩

/-- Source: Lei 15/2001 [anexo] art. 109-A n.ºs 1, 2, 3 (vigor 2016-08-23). N.º 1 asks for an undue refund, for the agent or another. Negligence is punished only in n.º 2 b), because n.º 3 names only that case. -/
def irregularidade109A (f : Facto109A) (k : Culpa) (reembolsoIndevido : Bool) (abastecimentos : Nat) : Option Coima :=
  let ok : Bool := match f with
    | .registoIndevido | .beneficioIndevido => decide (k = .dolo) && reembolsoIndevido
    | .transferenciaParaOutro => decide (k = .dolo)
    | .consumoIndevido => true
  if ok then some (coima109A abastecimentos) else none

/-- Source: Lei 15/2001 [anexo] art. 109-A n.º 4 (vigor 2016-08-23). The AT may immobilise the vehicle (by seizing its documents) for one to six months, with a reasoned decision after a hearing, when marked fuel was used outside the conditions of CIEC art. 93-A. -/
def imobilizacaoValida (combustivelMarcadoForaDasCondicoes fundamentada audienciaPrevia : Bool) (meses : Nat) : Bool :=
  combustivelMarcadoForaDasCondicoes && fundamentada && audienciaPrevia && decide (1 ≤ meses) && decide (meses ≤ 6)

/-- **Finding.** N.º 3 punishes negligence, and art. 24 n.º 2 then halves the maximum but not the minimum. Under
2000 € of fuel the halved maximum is below the minimum, for natural and legal persons, with or without the
ceilings of art. 26. -/
theorem negligencia109A_vazia_iff (teto : Bool) (p : Person) (s : Nat) :
    (moldura teto (coima109A s) p .neg false).hi < (moldura teto (coima109A s) p .neg false).lo ↔ s < 200000 := by
  cases teto <;> cases p <;>
    simp only [moldura, coima109A, dbl, cap26, floor26, Nat.max_def, Nat.min_def, and_self,
      if_true, if_false, Nat.div_one, Nat.one_mul, Bool.false_eq_true] <;>
    (repeat' split) <;> omega

/-! ### Arts. 110.º to 112.º-A -/

/-- Where the inspection takes place. -/
inductive Local
  | meioDeTransporte
  | estabelecimentoOuRecintoFechado
  | casaDeHabitacao
  deriving DecidableEq, Repr

inductive Conduta110
  /-- n.º 1: accounts, declarations, documents or goods refused to the bodies that investigate customs offences -/
  | recusa (entidadeCompetente : Bool)
  /-- n.º 2: a check or other inspection, even preventive, prevented or hindered -/
  | impedimento (ordenadaPorFuncionarioCompetente : Bool) (onde : Local)

/-- Source: Lei 15/2001 [anexo] art. 110 n.ºs 1, 2 (vigor 1900-01-01). 150 € to 15 000 €; n.º 2 does not cover a dwelling. -/
def coima110 : Conduta110 → Option Coima
  | .recusa c => if c then some ⟨15000, 1500000, false⟩ else none
  | .impedimento c o => if c && decide (o ≠ .casaDeHabitacao) then some ⟨15000, 1500000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 110-A (vigor 1900-01-01). Declarations, documents or information due to customs missing or late: 75 € to 3750 €. `prazo` is the last day fixed by law or by customs (the day of the request if to be shown at once), `hoje` the day of the check. -/
def coima110A (prazo : Date) (apresentou : Option Date) (hoje : Date) : Option Coima :=
  let falta := match apresentou with
    | some d => decide (prazo < d)
    | none => decide (prazo < hoje)
  if falta then some ⟨7500, 375000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 111 (vigor 1900-01-01). Intentional breach of the duty to cooperate, or errors and omissions in the documents that duty requires unless they are a graver offence: 75 € to 7500 €. -/
def coima111 (violacaoDoDeverDeCooperacao : Bool) (k : Culpa) (inexatidoesNosDocumentosDoDever maisGrave : Bool) :
    Option Coima :=
  if (violacaoDoDeverDeCooperacao && decide (k = .dolo)) || (inexatidoesNosDocumentosDoDever && !maisGrave)
  then some ⟨7500, 750000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 111-A (vigor 1900-01-01). Errors or omissions in declarations or other relevant documents that are not the offence of art. 111: 75 € to 5750 €. -/
def coima111A (omissaoOuInexatidao : Bool) (pelo111 : Option Coima) : Option Coima :=
  if omissaoOuInexatidao && pelo111.isNone then some ⟨7500, 575000, false⟩ else none

structure Aquisicao where
  adquiriuOuRecebeu : Bool
  /-- made sure beforehand of the lawful origin -/
  assegurouSeDaProveniencia : Bool
  /-- quality, condition of the seller or price give reasonable ground to suspect a customs offence -/
  fazSuspeitar : Bool
  /-- a graver sanction applies to the fact -/
  maisGrave : Bool

/-- Source: Lei 15/2001 [anexo] art. 112 n.º 1 (vigor 1900-01-01). Goods that reasonably raise suspicion, bought or received without a prior check: 75 € to 7500 €. -/
def coima112 (a : Aquisicao) : Option Coima :=
  if a.adquiriuOuRecebeu && !a.assegurouSeDaProveniencia && a.fazSuspeitar && !a.maisGrave
  then some ⟨7500, 750000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 112 n.º 2 (vigor 1900-01-01). The free attenuation or exemption of art. 100 n.ºs 3 and 4 applies with the adaptations needed: the case is the one for the contra-ordenação. -/
def podeAtenuarOuIsentar112 (antesOuNoDecursoDoProcesso entregou indicouComVerdade : Bool)
    (provadoModoDeVida jaCondenado : Bool) : Bool :=
  podeAtenuarOuIsentar100 antesOuNoDecursoDoProcesso entregou indicouComVerdade provadoModoDeVida jaCondenado

/-- Source: Lei 15/2001 [anexo] art. 112-A n.º 1 (vigor 2021-02-27). Breach of the due diligence duties on conflict minerals, found in an audit (arts. 6 and 7 of the Regulation) or an ex post control: 150 € to 15 000 €. -/
def coima112A (incumprimento apuradoEmAuditoria apuradoEmControloExPost : Bool) : Option Coima :=
  if incumprimento && (apuradoEmAuditoria || apuradoEmControloExPost) then some ⟨15000, 1500000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 112-A n.º 2 (vigor 2021-02-27). The notice to correct must set a period of at most 90 days. -/
def prazoCorrecaoValido (dias : Nat) : Bool := decide (dias ≤ 90)

/-- Source: Lei 15/2001 [anexo] art. 112-A n.ºs 2, 3 (vigor 2021-02-27). The breach is corrected: measures in place within the period set from the notice (days), and confirmed by an audit under art. 11 of the Regulation. -/
def corrigido112A (notificacao : Date) (dias : Nat) (implementacao : Option Date) (auditoriaConfirma : Bool) : Bool :=
  match implementacao with
  | some d => prazoCorrecaoValido dias && decide (d.toDays ≤ notificacao.toDays + dias) && auditoriaConfirma
  | none => false

/-! ### Arts. 113.º and 115.º -/

/-- The period for delivery (art. 113.º n.º 2): `termo` is its last day, if the administration fixed it. -/
inductive Prazo113
  | naoDeveSerFixado
  | deveSerFixado (termo : Option Date)

/-- Source: Lei 15/2001 [anexo] art. 113 n.º 2 (vigor 2012-01-01). When a period must be fixed first, the offence is complete only at its end; with no period fixed it is never complete. -/
def consumada113 (p : Prazo113) (hoje : Date) : Bool :=
  match p with
  | .naoDeveSerFixado => true
  | .deveSerFixado (some t) => decide (t < hoje)
  | .deveSerFixado none => false

/-- Source: Lei 15/2001 [anexo] art. 113 n.º 4 (vigor 2012-01-01). Relevant documents: books and other documents, and their electronic versions, indispensable to assess and inspect the taxpayer's situation. -/
def documentoRelevante (livroOuDocumentoOuVersaoEletronica indispensavelAoApuramentoEFiscalizacao : Bool) : Bool :=
  livroOuDocumentoOuVersaoEletronica && indispensavelAoApuramentoEFiscalizacao

structure Recusa113 where
  /-- delivery, showing or presentation refused to a competent official -/
  recusouAFuncionarioCompetente : Bool
  /-- accounts, or a document relevant under n.º 4 -/
  escritaContabilidadeOuDocumentoRelevante : Bool
  /-- free access to, or use of, the premises subject to inspection not allowed (n.º 3) -/
  impediuAcessoAosLocais : Bool
  /-- the facts are tax fraud -/
  fraudeFiscal : Bool

/-- Source: Lei 15/2001 [anexo] art. 113 n.ºs 1, 2, 3 (vigor 2012-01-01). Intentional refusal that is not tax fraud: 375 € to 75 000 €. Barring access to the premises counts as refusal. -/
def coima113 (r : Recusa113) (k : Culpa) (p : Prazo113) (hoje : Date) : Option Coima :=
  if decide (k = .dolo) && ((r.recusouAFuncionarioCompetente && r.escritaContabilidadeOuDocumentoRelevante) ||
      r.impediuAcessoAosLocais) && !r.fraudeFiscal && consumada113 p hoje
  then some ⟨37500, 7500000, false⟩ else none

/-- Source: Lei 15/2001 [anexo] art. 115 (vigor 2012-01-01). Tax secret known through the functions, revealed or used by negligence: 75 € to 1500 €. The type is for negligence, so its maximum is not halved. -/
def coima115 (r : Revelacao) (k : Culpa) : Option Coima :=
  if r.segredoFiscal && r.porCausaDasFuncoes && (r.revelou || r.aproveitou) && decide (k = .neg)
  then some ⟨7500, 150000, true⟩ else none

end Law.Acts.Lei_15_2001.P002
