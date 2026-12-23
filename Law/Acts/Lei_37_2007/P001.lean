import Law.Common
import Law.Prazos.Counting

/-!
# Lei 37/2007 (tobacco): definitions, smoking bans and exceptions, signs, emissions, reporting, packaging, new products,
# electronic cigarettes

## Articles formalized
2 (the definitions that can be decided from facts: new tobacco product, cigarrilha, smoking-product / combustion-free
classification, hookah tobacco, smoking, cross-border distance sales and the country of the retailer, consumer, enclosed space,
workplace, information-society service), 4 (places where smoking is forbidden), 5 (exceptions), 6 (signs), 8 (emission levels),
9 (measurement and laboratories), 9-A (communication of ingredients and emissions), 10 (priority additives), 11-A, 11-B, 11-C, 11-D
(warnings and labelling), 12 (pack shape and content), 14-B (new tobacco products), 14-C (electronic cigarettes and refills).

## Modelling choices and readings
* Areas of warnings and packs are natural numbers in mm^2 (150 cm^2 = 15000 mm^2), lengths in mm, masses of a cigar in mg, emissions in
  micrograms (so 10 mg is 10000). Percentages are tested exactly with integers (`adv * 100 = 50 * sup`).
* "Cobrir 50 %" (and 65 %, 30 %, 40 %, 30 %) is read as covering exactly that share; the text says no "pelo menos".
* Facts left to judgment (standards of the "informação para deixar de fumar", the technical specifications set by EU acts, the
  "áreas ao ar livre", the consultation of the safety services) are `Bool` inputs. Values set by portaria or by another article
  (the maximum coima of the smoker in the sign of art. 6 n.º 4, the minimum area of the clients' zone of art. 5 n.º 7) are parameters.
* Art. 4: a place is described by the alíneas of n.º 1 it falls in. "Fumar" is the art. 2 s) notion (`isFumar`); n.º 3 adds nothing to it
  (`art4n3_incluido_em_fumar`). Art. 5 n.º 3 and 4 apply when *every* alínea of the place is in the list (reading "all"); a school is
  also a workplace (alínea b), and with the reading "any" the exclusion of alínea g) in n.º 3 would be empty
  (`leitura_alguma_esvazia_g`). The `l)` of art. 4 appears twice ("l) l)") in the DB text: one alínea.
* Art. 5 n.º 10 begins "Sem prejuízo do disposto no n.º 2 do artigo anterior", which on its face removes the effect of the rule
  (n.º 2 forbids smoking on vessels). It is read as an exception for the uncovered areas of vessels on regular lines, unless the
  carrier or the harbour master forbids it.
* Art. 5 n.º 5 and 9 both mention alínea p): n.º 5 reserved spaces need a) to d) and no bar or restaurant service; n.º 9 reserved
  rooms or floors need a) to c) and a ventilation that keeps the smoke from adjacent areas, at most 40 % of the units.
* Art. 6: "160 mm x 55 mm" are minimum length and height. The red sign is for forbidden and conditioned places, the blue one for
  the smoking areas.
* Art. 9-A n.º 1 "antes da sua comercialização": the communication is made on a day strictly before the first day of marketing.
  Art. 14-B n.º 1 and 14-C n.º 3: "antecedência mínima de seis meses" is counted back from marketing
  (`Prazos.mesesAntes`, CC 279 c)): the last day is the corresponding one, or the end of that month.
* Art. 11-B n.º 3: the statute does not say which series is used in which year; the offset is a parameter.
* Art. 11-C n.º 9 is read as a replacement of the percentages of n.º 7 and 8 by an area of 45 cm^2 when the surface is above
  150 cm^2 (see the finding). The alternative reading, 45 cm^2 as a minimum, is `area45Minimo`.

## Findings
* `art11C_n9_degrau`, `art11C_n9_leitura_minimo_inutil`: depends on the reading. Art. 11-C n.º 9:
  when the warnings are on «uma superfície superior a 150 cm2, as advertências devem cobrir uma área
  de 45 cm2». N.ºs 7 and 8 require 30 % and 40 % and do not say how they combine with n.º 9.
  - 45 cm^2 is a minimum: n.º 9 never has any effect, because 30 % of 150 cm^2 is already 45 cm^2;
  - 45 cm^2 replaces the percentages, as a fixed area for large surfaces: n.º 9 has effect and the
    rule can be applied. Its oddity is a step: a text warning covers 60 cm^2 on a 150 cm^2 surface
    and only 45 cm^2 on a 151 cm^2 one. That may be a choice of the legislator, and then it is no
    defect.

* `art11D_n2_n3_conflito`, `art11C_n7_n10_conflito`: art. 11-D n.º 2 and art. 11-C n.º 10 say the warnings "respeitar/cumprem os
  requisitos previstos no n.º 3 do artigo 11.º-A", and that n.º 3 includes alínea c) "Cobrir 50 % das superfícies em que são
  impressas"; but 11-D n.º 3 requires 30 % and 11-C n.º 7 and 8 require 30 % and 40 %. Depends on
  the reading. If the reference includes alínea c), both percentages are required of the same
  surface and cannot both hold (the theorems prove it for 30 %, not for the 40 % of 11-C n.º 8). If
  it brings only the requirements on the form of the text, the percentage of each article prevails
  as the special rule and there is no conflict. The module models the second reading; the text does
  not say which.

## Remarks that are not findings
* `art4n3_incluido_em_fumar`, `cigarroSemNicotina_nao_e_fumar`, `quarto9_dispensa_pressao_negativa`, `espaco5_so_adultos`,
  `rotacao_tres_anos_cobre_series`, `transitorio14C_data`.

## Left out
Art. 2: the pure definitions with no condition to decide (additive, tar, flavourings, ingredient, ...). Art. 4 n.º 4 (outdoor
spaces "sempre que possível"), art. 5 n.º 11 and 12 (who defines the areas; the ban on discriminating smokers), art. 6 n.º 6
(repealed), art. 9 n.º 5 (communication to the Commission), n.º 7 to 10 of art. 9-A except the dates, fees by portaria (art. 9-A n.º 11,
10 n.º 6, 14-B n.º 7, 14-C n.º 10), art. 10 n.º 2 to 5 (content of the studies), art. 11-A n.º 4 to 6 positional rules except the
minimum dimensions, art. 11-B n.º 2 and 7, art. 14-B n.º 5, 14-C n.º 5, 7 and 9.
-/

namespace Law.Acts.Lei_37_2007.P001

open Law
open Law.Prazos (mesesAntes)

/-! ## Article 2 -/

/-- Categories of tobacco product named in art. 2 aa) i) plus `outro` (anything else). -/
inductive Categoria where
  | cigarro | charuto | cigarrilha | tabacoEnrolar | tabacoCachimbo | tabacoCachimboAgua
  | tabacoMascar | rape | tabacoUsoOral | outro
  deriving DecidableEq, Repr

/-- The categories of art. 2 aa) i). -/
def listadaEmAa (c : Categoria) : Bool := c != .outro

/-- Source: Lei 37/2007 [decreto] art. 2 aa) (vigor 2024-01-16). A novo produto do tabaco is outside the listed categories and is
marketed after 19 May 2014 (the day itself does not count). -/
def novoProdutoDoTabaco (c : Categoria) (comercializadoEm : Date) : Bool :=
  !listadaEmAa c && decide (Date.mk 2014 5 19 < comercializadoEm)

/-- Source: Lei 37/2007 [decreto] art. 2 i) (vigor 2024-01-16). A cigarrilha is a cigar with a maximum weight of 3 g per unit
(weight in mg). -/
def ehCigarrilha (ehCharuto : Bool) (pesoPorUnidadeMg : Nat) : Bool := ehCharuto && decide (pesoPorUnidadeMg ≤ 3000)

/-- A product as far as the classification of art. 2 needs it. -/
structure Produto where
  categoria : Categoria
  /-- whether it is consumed through combustion (only relevant for `outro`, e.g. tabaco aquecido) -/
  comCombustao : Bool := false
  /-- whether it can be used both in a water pipe and as tabaco de enrolar (rr) -/
  utilizavelCachimboAguaEEnrolar : Bool := false
  /-- heated tobacco product (art. 2 nn), only relevant for `outro` -/
  aquecido : Bool := false

/-- Source: Lei 37/2007 [decreto] art. 2 dd) (vigor 2024-01-16). Produto do tabaco sem combustão: chewing tobacco, snuff and oral
tobacco, and any other product that involves no combustion; the classical smoking categories involve combustion. -/
def semCombustao (p : Produto) : Bool :=
  match p.categoria with
  | .tabacoMascar | .rape | .tabacoUsoOral => true
  | .outro => !p.comCombustao
  | _ => false

/-- Source: Lei 37/2007 [decreto] art. 2 ff) (vigor 2024-01-16). Produto do tabaco para fumar: any tobacco product that is not
combustion-free. -/
def paraFumar (p : Produto) : Bool := !semCombustao p

/-- Source: Lei 37/2007 [decreto] art. 2 rr) (vigor 2024-01-16). Water-pipe tobacco is a smoking product, except that a product
usable both in water pipes and as rolling tobacco is rolling tobacco. -/
def categoriaEfetiva (p : Produto) : Categoria :=
  if p.categoria = .tabacoCachimboAgua ∧ p.utilizavelCachimboAguaEEnrolar then .tabacoEnrolar else p.categoria

/-- Source: Lei 37/2007 [decreto] art. 2 nn) (vigor 2024-01-16). Tabaco aquecido: a new tobacco product heated to give an
inhaled emission with nicotine; it is combustion-free or for smoking according to its characteristics (`comCombustao`). -/
def ehTabacoAquecido (novo aquecidoEmissaoInalada : Bool) : Bool := novo && aquecidoEmissaoInalada

/-- Kinds of consumption relevant for "fumar". -/
inductive Consumo where
  | tabacoParaFumar | plantasParaFumar | cigEletronicoComNicotina | cigEletronicoSemNicotina
  | novoSemCombustaoInalavel | outroSemCombustao
  deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 2 s) (vigor 2024-01-16). Fumar: consumption of smoking tobacco, of herbal smoking products,
use of e-cigarettes with nicotine, or of new combustion-free tobacco products producing inhalable aerosols, vapours, gases or
particles. -/
def isFumar : Consumo → Bool
  | .tabacoParaFumar | .plantasParaFumar | .cigEletronicoComNicotina | .novoSemCombustaoInalavel => true
  | .cigEletronicoSemNicotina | .outroSemCombustao => false

/-- A retailer, as far as art. 2 vv) needs it (countries are codes). -/
structure Retalhista where
  pessoaSingular : Bool
  localAtividadeComercial : Nat
  sede : Nat
  administracaoCentral : Nat
  outrosEstabelecimentos : List Nat

/-- Source: Lei 37/2007 [decreto] art. 2 vv) i), ii) (vigor 2024-01-16). A retailer is established in a country: a natural person
if the place of commercial activity is there; otherwise if the registered office, central administration or a place of activity
(including branch or agency) is there. -/
def estabelecidoEm (r : Retalhista) (pais : Nat) : Bool :=
  if r.pessoaSingular then r.localAtividadeComercial == pais
  else r.sede == pais || r.administracaoCentral == pais || r.localAtividadeComercial == pais
    || r.outrosEstabelecimentos.contains pais

/-- Source: Lei 37/2007 [decreto] art. 2 vv) (vigor 2024-01-16). Cross-border distance sale: when ordering, the consumer is in a
country other than the one where the retailer is established. -/
def vendaDistanciaTransfronteirica (r : Retalhista) (paisConsumidorNaEncomenda : Nat) : Bool :=
  !estabelecidoEm r paisConsumidorNaEncomenda

/-- Source: Lei 37/2007 [decreto] art. 2 l) (vigor 2024-01-16). Comercialização: making products available to consumers located in
the national territory, with or without payment, wherever made; for cross-border distance sales the product is marketed in the
consumer's country. -/
def comercializadoEmPortugal (consumidorEmPortugal : Bool) : Bool := consumidorEmPortugal

/-- Source: Lei 37/2007 [decreto] art. 2 m) (vigor 2024-01-16). Consumidor: a natural person acting outside commercial, industrial,
craft or professional activity. -/
def ehConsumidor (pessoaSingular atuaNoAmbitoProfissional : Bool) : Bool := pessoaSingular && !atuaNoAmbitoProfissional

/-- Source: Lei 37/2007 [decreto] art. 2 jj) (vigor 2024-01-16). Recinto fechado: totally delimited by walls, walls or other surfaces
and with a cover. -/
def recintoFechado (totalmenteDelimitado comCobertura : Bool) : Bool := totalmenteDelimitado && comCobertura

/-- Source: Lei 37/2007 [decreto] art. 2 w) (vigor 2024-01-16). Local de trabalho: any place where the worker is and where he is,
directly or indirectly, under the employer's control. -/
def localDeTrabalho (trabalhadorPresente sujeitoControloDiretoOuIndireto : Bool) : Bool :=
  trabalhadorPresente && sujeitoControloDiretoOuIndireto

/-- Source: Lei 37/2007 [decreto] art. 2 kk) (vigor 2024-01-16). Serviço da sociedade da informação: provided at a distance, by
electronic means, at the individual request of a recipient and against payment. -/
def servicoSociedadeInformacao (adistancia eletronico pedidoIndividual contraPagamento : Bool) : Bool :=
  adistancia && eletronico && pedidoIndividual && contraPagamento

/-- Source: Lei 37/2007 [decreto] art. 2 qq) (vigor 2024-01-16). Tabaco para cachimbo: smoked by combustion and exclusively for
a pipe. -/
def tabacoParaCachimbo (consumidoPorCombustao destinadoExclusivamenteACachimbo : Bool) : Bool :=
  consumidoPorCombustao && destinadoExclusivamenteACachimbo

/-- Source: Lei 37/2007 [decreto] art. 2 hh), pp) (vigor 2024-01-16). Rapé is a combustion-free product consumed nasally;
tabaco de mascar a combustion-free product exclusively for chewing. -/
def ehRape (p : Produto) (viaNasal : Bool) : Bool := semCombustao p && viaNasal
def ehTabacoDeMascar (p : Produto) (exclusivamenteMascado : Bool) : Bool := semCombustao p && exclusivamenteMascado

theorem hookah_sempre_para_fumar (p : Produto) (h : p.categoria = .tabacoCachimboAgua) : paraFumar p = true := by
  unfold paraFumar semCombustao; simp [h]

theorem cigarrilha_so_ate_3g : ehCigarrilha true 3001 = false ∧ ehCigarrilha true 3000 = true := by decide

theorem novo_produto_dia_19_nao_conta :
    novoProdutoDoTabaco .outro ⟨2014, 5, 19⟩ = false ∧ novoProdutoDoTabaco .outro ⟨2014, 5, 20⟩ = true := by decide

theorem cigarroSemNicotina_nao_e_fumar : isFumar .cigEletronicoSemNicotina = false := rfl

/-- A hookah product usable in both ways is rolling tobacco. -/
theorem hookah_ambos_enrolar :
    categoriaEfetiva ⟨.tabacoCachimboAgua, false, true, false⟩ = .tabacoEnrolar := by decide

/-! ## Article 4 -/

/-- The alíneas of art. 4 n.º 1 (the text skips `k`, `w` and `y`; the duplicated `l)` of the DB is one alínea). -/
inductive Alinea where
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | v | x | z | aa | bb
  deriving DecidableEq, Repr

/-- Requirements a) to d) of art. 5 n.º 1, and the alternative ventilation of n.º 9. -/
structure Requisitos where
  sinalizado : Bool
  lotacaoIndicada : Bool
  compartimentado : Bool
  ventilacaoPressaoNegativa : Bool
  /-- n.º 9: ventilation or extraction to the outside that keeps the smoke from adjacent areas -/
  ventilacaoExtracaoExterior : Bool

def Requisitos.aAteD (r : Requisitos) : Bool :=
  r.sinalizado && r.lotacaoIndicada && r.compartimentado && r.ventilacaoPressaoNegativa

def Requisitos.aAteC (r : Requisitos) : Bool := r.sinalizado && r.lotacaoIndicada && r.compartimentado

/-- A smoking space of art. 5 n.º 5. -/
structure EspacoReservado where
  req : Requisitos
  /-- bar, restaurant or any other service -/
  temServico : Bool
  emAreaDeClientes : Bool
  areaClientes : Nat
  areaEspaco : Nat
  areaSalasJogo : Nat

/-- Reserved rooms or floors in a hotel, art. 5 n.º 9. -/
structure QuartosFumadores where
  req : Requisitos
  unidadesReservadas : Nat
  unidadesTotal : Nat
  /-- occupying contiguous areas or the whole of one or more floors -/
  contiguosOuAndares : Bool

/-- A room for patients, art. 5 n.º 1. -/
structure SalaPacientes where
  /-- hospitals and psychiatric services, treatment and rehabilitation centres, units for drug addicts and alcoholics, old
  people's homes and assisted residences -/
  localElegivel : Bool
  req : Requisitos

/-- Where within the place the person is smoking. -/
inductive Espaco where
  | nenhum
  | salaPacientes (s : SalaPacientes)
  | alojamentoPrisional (req : Requisitos)
  | reservado (e : EspacoReservado)
  | quartos (q : QuartosFumadores)

/-- A place and the spot in it. -/
structure Cenario where
  alineas : List Alinea
  veiculoTransporte : Bool := false
  ensinoSuperior : Bool := false
  aoArLivre : Bool := false
  zonaAbastecimento : Bool := false
  estabelecimentoPrisional : Bool := false
  jogosFortunaOuAzar : Bool := false
  barcoCarreiraMaritimaOuFluvial : Bool := false
  areaDescoberta : Bool := false
  /-- the carrier's rules or the harbour master's rules forbid smoking there -/
  regulamentoProibeFumar : Bool := false
  espaco : Espaco := .nenhum

/-- Source: Lei 37/2007 [decreto] art. 4 n.º 1 a) a bb), n.º 2 (vigor 2018-01-01). Smoking is forbidden in any place that falls in
one of the alíneas of n.º 1 and in public transport vehicles of n.º 2. -/
def localProibido (c : Cenario) : Bool := !c.alineas.isEmpty || c.veiculoTransporte

/-- Source: Lei 37/2007 [decreto] art. 4 n.º 1, 2 e 3 (vigor 2018-01-01). The ban applies to smoking in the sense of art. 2 s). -/
def proibidoFumar (c : Cenario) (u : Consumo) : Bool := isFumar u && localProibido c

/-- Source: Lei 37/2007 [decreto] art. 4 n.º 3 (vigor 2018-01-01). The ban extends to new combustion-free tobacco products with
inhalable aerosols and to e-cigarettes with nicotine. -/
def art4n3Abrange : Consumo → Bool
  | .novoSemCombustaoInalavel | .cigEletronicoComNicotina => true
  | _ => false

theorem art4n3_incluido_em_fumar (u : Consumo) (h : art4n3Abrange u = true) : isFumar u = true := by
  cases u <;> simp_all [art4n3Abrange, isFumar]

/-! ## Article 5 -/

/-- True when the place has alíneas and every one of them satisfies `p`. -/
def todasAlineas (c : Cenario) (p : Alinea → Bool) : Bool := !c.alineas.isEmpty && c.alineas.all p

/-- n.º 3: alíneas a), b), c), d), e), h), i), j), l), n), o), p), q), r), t). -/
def alineasN3 : List Alinea := [.a, .b, .c, .d, .e, .h, .i, .j, .l, .n, .o, .p, .q, .r, .t]

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 3 (vigor 2018-01-01). Outdoors smoking is allowed in the listed places and in
alínea g) establishments that are part of higher education (reading: every alínea of the place must qualify). -/
def excecaoN3 (c : Cenario) : Bool :=
  !c.veiculoTransporte && c.aoArLivre &&
    todasAlineas c (fun al => alineasN3.contains al || (al == .g && c.ensinoSuperior))

/-- The reading "some alínea qualifies", kept to compare. -/
def excecaoN3Alguma (c : Cenario) : Bool :=
  !c.veiculoTransporte && c.aoArLivre &&
    c.alineas.any (fun al => alineasN3.contains al || (al == .g && c.ensinoSuperior))

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 4 (vigor 2018-01-01). At fuel stations (alínea s) outdoors smoking is allowed except
where vehicles are refuelled. -/
def excecaoN4 (c : Cenario) : Bool :=
  c.aoArLivre && !c.zonaAbastecimento && todasAlineas c (fun al => al == .s)

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 10 (vigor 2018-01-01). On the uncovered areas of vessels on regular sea or river lines
smoking is allowed, subject to the carrier's and harbour master's rules. -/
def excecaoN10 (c : Cenario) : Bool :=
  c.veiculoTransporte && c.barcoCarreiraMaritimaOuFluvial && c.areaDescoberta && !c.regulamentoProibeFumar

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 1 (vigor 2018-01-01). A smokers' room for patients in the listed establishments needs a)
sign, b) maximum capacity at the entrance, c) physical separation or full compartmentation, d) negative-pressure ventilation. -/
def salaPacientesOk (s : SalaPacientes) : Bool := s.localElegivel && s.req.aAteD

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 2 (vigor 2018-01-01). In prisons, smoking units in cells or dormitories need the
requirements c) and d) of n.º 1; the open-air areas are also allowed. -/
def alojamentoPrisionalOk (r : Requisitos) : Bool := r.compartimentado && r.ventilacaoPressaoNegativa

/-- n.º 5: alíneas j), l), n), o), p), q), t). -/
def alineasN5 : List Alinea := [.j, .l, .n, .o, .p, .q, .t]

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 5, 7, 8 (vigor 2018-01-01). Reserved smoking spaces in the n.º 5 places need a) to d) of
n.º 1 and no service; in restaurants and drink places (alínea q) only inside the clients' area, if that area is larger than the
limit set by portaria (`limiteArea`); in gambling places (alínea l with games) at most 40 % of the game rooms. -/
def espacoReservadoOk (limiteArea : Nat) (c : Cenario) (e : EspacoReservado) : Bool :=
  todasAlineas c (fun al => alineasN5.contains al) && e.req.aAteD && !e.temServico &&
    (!c.alineas.contains .q || (e.emAreaDeClientes && decide (limiteArea < e.areaClientes))) &&
    (!(c.alineas.contains .l && c.jogosFortunaOuAzar) || decide (e.areaEspaco * 100 ≤ 40 * e.areaSalasJogo))

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 6 (vigor 2018-01-01). Access to the reserved spaces of n.º 5 is only for persons over
18 (maiores de 18 anos: at least 18 completed years). -/
def acessoEspacoReservado (idadeAnos : Nat) : Bool := decide (18 ≤ idadeAnos)

/-- Source: Lei 37/2007 [decreto] art. 5 n.º 9 (vigor 2018-01-01). In hotels (alínea p) floors, units or rooms for smokers: at most
40 % of the total, contiguous or whole floors, requirements a) to c) of n.º 1 and ventilation or extraction to the outside. -/
def quartosFumadoresOk (c : Cenario) (q : QuartosFumadores) : Bool :=
  c.alineas.contains .p && decide (q.unidadesReservadas * 100 ≤ 40 * q.unidadesTotal) && q.contiguosOuAndares &&
    q.req.aAteC && q.req.ventilacaoExtracaoExterior

/-- Whether the exceptions of art. 5 apply at the spot of the scenario. -/
def excecaoAplicavel (limiteArea : Nat) (c : Cenario) : Bool :=
  excecaoN3 c || excecaoN4 c || excecaoN10 c ||
  (c.estabelecimentoPrisional && c.aoArLivre) ||
  match c.espaco with
  | .nenhum => false
  | .salaPacientes s => salaPacientesOk s
  | .alojamentoPrisional r => c.estabelecimentoPrisional && alojamentoPrisionalOk r
  | .reservado e => espacoReservadoOk limiteArea c e
  | .quartos q => quartosFumadoresOk c q

/-- Source: Lei 37/2007 [decreto] art. 4 n.º 1 a 3 e art. 5 n.º 1 a 10 (vigor 2018-01-01). Smoking is lawful where there is no ban
or an exception applies. -/
def podeFumar (limiteArea : Nat) (c : Cenario) (u : Consumo) : Bool :=
  !proibidoFumar c u || excecaoAplicavel limiteArea c

theorem leitura_alguma_esvazia_g :
    let c : Cenario := { alineas := [.b, .g], aoArLivre := true }
    excecaoN3 c = false ∧ excecaoN3Alguma c = true := by decide

theorem escola_nao_superior_so_g_proibida :
    podeFumar 0 { alineas := [.g], aoArLivre := true } .tabacoParaFumar = false := by decide

theorem ensino_superior_ao_ar_livre :
    podeFumar 0 { alineas := [.g], aoArLivre := true, ensinoSuperior := true } .tabacoParaFumar = true := by decide

theorem abastecimento_nao_permite_na_zona :
    podeFumar 0 { alineas := [.s], aoArLivre := true, zonaAbastecimento := true } .tabacoParaFumar = false := by decide

/-- The reserved spaces of n.º 5 are only for adults. -/
theorem espaco5_so_adultos (i : Nat) (h : i < 18) : acessoEspacoReservado i = false := by
  unfold acessoEspacoReservado; simp; omega

/-- Hotel rooms (n.º 9) do not need the negative-pressure system that n.º 5 and n.º 1 d) demand of smoking spaces. -/
theorem quarto9_dispensa_pressao_negativa :
    let r : Requisitos := ⟨true, true, true, false, true⟩
    let q : QuartosFumadores := ⟨r, 4, 10, true⟩
    quartosFumadoresOk { alineas := [.p] } q = true ∧ r.aAteD = false := by decide

/-- Smoking in a hotel is more permissive for rooms than for common spaces: forty percent exactly passes, forty-one does not. -/
theorem quartos_limite_40 :
    let r : Requisitos := ⟨true, true, true, false, true⟩
    quartosFumadoresOk { alineas := [.p] } ⟨r, 40, 100, true⟩ = true ∧
    quartosFumadoresOk { alineas := [.p] } ⟨r, 41, 100, true⟩ = false := by decide

/-! ## Article 6 -/

inductive Cor where | vermelho | azul | outra deriving DecidableEq, Repr
inductive Modelo where | A | B deriving DecidableEq, Repr

/-- A sign (dístico). Lengths in mm. -/
structure Distico where
  fundo : Cor
  modelo : Modelo
  tracoLegendaCruzBrancos : Bool
  comprimentoMm : Nat
  alturaMm : Nat
  legendaIdentificaLei : Bool
  /-- maximum coima for smokers shown on the sign -/
  coimaMaximaIndicada : Option Cents
  visivelDoExterior : Bool
  dificilmenteAmovivel : Bool

/-- Source: Lei 37/2007 [decreto] art. 6 n.º 1, 3, 4 (vigor 2018-01-01). A sign of interdiction or conditioning: red background,
model A, white stroke, legend and cross, at least 160 mm x 55 mm, with the legend identifying the law and the maximum coima for
smokers (`coimaFumadores`, set by another article). -/
def disticoProibicaoOk (coimaFumadores : Cents) (d : Distico) : Bool :=
  d.fundo == .vermelho && d.modelo == .A && d.tracoLegendaCruzBrancos &&
    decide (160 ≤ d.comprimentoMm) && decide (55 ≤ d.alturaMm) && d.legendaIdentificaLei &&
    d.coimaMaximaIndicada == some coimaFumadores

/-- Source: Lei 37/2007 [decreto] art. 6 n.º 2, 3 (vigor 2018-01-01). A sign for areas where smoking is allowed: blue background,
model B, with the other characteristics of n.º 1 and the legend identifying the law. -/
def disticoPermissaoOk (d : Distico) : Bool :=
  d.fundo == .azul && d.modelo == .B && d.tracoLegendaCruzBrancos &&
    decide (160 ≤ d.comprimentoMm) && decide (55 ≤ d.alturaMm) && d.legendaIdentificaLei

/-- Source: Lei 37/2007 [decreto] art. 6 n.º 5 (vigor 2018-01-01). Signs are fixed or glued so as to be hard to remove and are visible
from outside the establishments. -/
def disticoFixacaoOk (d : Distico) : Bool := d.dificilmenteAmovivel && d.visivelDoExterior

theorem distico_160x55_limite (coima : Cents) :
    disticoProibicaoOk coima ⟨.vermelho, .A, true, 160, 55, true, some coima, true, true⟩ = true ∧
    disticoProibicaoOk coima ⟨.vermelho, .A, true, 159, 55, true, some coima, true, true⟩ = false ∧
    disticoProibicaoOk coima ⟨.vermelho, .A, true, 160, 54, true, some coima, true, true⟩ = false := by
  simp [disticoProibicaoOk]

/-! ## Article 8 and 9 -/

/-- Emissions of a cigarette in micrograms (10 mg = 10000). -/
structure EmissoesCigarro where
  alcatraoUg : Nat
  nicotinaUg : Nat
  monoxidoCarbonoUg : Nat

/-- Source: Lei 37/2007 [decreto] art. 8 n.º 1 (vigor 2016-01-01). Cigarettes marketed or manufactured in Portugal emit at most
10 mg of tar, 1 mg of nicotine and 10 mg of carbon monoxide per cigarette. -/
def cigarroDentroDosNiveis (e : EmissoesCigarro) : Bool :=
  decide (e.alcatraoUg ≤ 10000) && decide (e.nicotinaUg ≤ 1000) && decide (e.monoxidoCarbonoUg ≤ 10000)

/-- Source: Lei 37/2007 [decreto] art. 8 n.º 2 (vigor 2016-01-01). The Government may set by portaria maximum levels for other
emissions and for products other than cigarettes: each measured value (value, level) must not exceed the level set. -/
def respeitaNiveisPortaria (medidos : List (Nat × Nat)) : Bool := medidos.all (fun p => decide (p.1 ≤ p.2))

/-- Substances measured. -/
inductive Substancia where | alcatrao | nicotina | monoxidoCarbono deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 9 n.º 1, 2 (vigor 2016-01-01). The standards: ISO 4387 (tar), ISO 10315 (nicotine), ISO 8454
(carbon monoxide); accuracy per ISO 8243. -/
def normaMedicao : Substancia → Nat
  | .alcatrao => 4387
  | .nicotina => 10315
  | .monoxidoCarbono => 8454

def normaExatidao : Nat := 8243

/-- A testing laboratory. -/
structure Laboratorio where
  acreditadoIPACOuOutroEstadoMembro : Bool
  detidoOuControladoPelaIndustriaTabaqueira : Bool

/-- Source: Lei 37/2007 [decreto] art. 9 n.º 3 (vigor 2016-01-01). The verification is made by laboratories accredited by the IPAC
(or the authorities of another Member State) that are not owned or controlled, directly or indirectly, by the tobacco industry. -/
def laboratorioValido (l : Laboratorio) : Bool :=
  l.acreditadoIPACOuOutroEstadoMembro && !l.detidoOuControladoPelaIndustriaTabaqueira

/-- Source: Lei 37/2007 [decreto] art. 9 n.º 4 (vigor 2016-01-01). The IPAC list is communicated to the DGS by 31 January of each
year (the day itself is in time) and whenever it changes (`mudou`: no day limit stated). -/
def listaComunicadaEmTempo (ano : Nat) (comunicadaEm : Date) : Bool := decide (comunicadaEm ≤ ⟨ano, 1, 31⟩)

/-- Source: Lei 37/2007 [decreto] art. 9 n.º 6 (vigor 2016-01-01). The cost of the measurements is borne by the manufacturer or
importer who submits the cigarettes. -/
def encargosMedicao (submetidoPor : Bool) : Bool := submetidoPor

theorem prazo9n4_fim_de_janeiro :
    listaComunicadaEmTempo 2025 ⟨2025, 1, 31⟩ = true ∧ listaComunicadaEmTempo 2025 ⟨2025, 2, 1⟩ = false := by decide

theorem laboratorio_da_industria_nunca_vale (l : Laboratorio) (h : l.detidoOuControladoPelaIndustriaTabaqueira = true) :
    laboratorioValido l = false := by simp [laboratorioValido, h]

theorem nivel_nicotina_1mg : cigarroDentroDosNiveis ⟨10000, 1000, 10000⟩ = true ∧ cigarroDentroDosNiveis ⟨10000, 1001, 10000⟩ = false := by decide

/-! ## Article 9-A and 10 -/

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 1 (vigor 2016-01-01). The information is given to the DGS before marketing, so the
communication day must be strictly earlier than the first day of marketing. -/
def comunicacaoAntesDaComercializacao (comunicadaEm comercializadoEm : Date) : Bool := decide (comunicadaEm < comercializadoEm)

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 1 a) (vigor 2016-01-01). The ingredients are listed in decreasing order of weight
(weights in the order of the list, ties allowed). -/
def ordemDecrescentePeso : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a) && ordemDecrescentePeso (b :: rest)
  | _ => true

/-- Content of the communication of art. 9-A n.º 1 and 3. -/
structure Comunicacao9A where
  listaIngredientesComQuantidades : Bool
  niveisArtigo8 : Bool
  outrasEmissoesComMetodos : Bool
  estatutoERegistoClassificacao : Bool
  dadosToxicologicos : Bool
  declaracaoRazoesInclusao : Bool
  documentoTecnicoAditivos : Bool

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 3 d) (vigor 2016-01-01). The technical document on additives is required for
cigarettes and rolling tobacco only. -/
def exigeDocumentoTecnico (c : Categoria) : Bool := c == .cigarro || c == .tabacoEnrolar

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 1 a), b), 3 a) a d) (vigor 2016-01-01). The communication of a brand and type is
complete when the list, the art. 8 levels, the status, toxicology and reasons are given, and, for cigarettes and rolling tobacco, the
technical document. Other emissions (c) are given only when they exist (`existemOutrasEmissoes`), with their methods. -/
def comunicacaoCompleta (cat : Categoria) (existemOutrasEmissoes : Bool) (c : Comunicacao9A) : Bool :=
  c.listaIngredientesComQuantidades && c.niveisArtigo8 && c.estatutoERegistoClassificacao && c.dadosToxicologicos &&
    c.declaracaoRazoesInclusao && (!existemOutrasEmissoes || c.outrasEmissoesComMetodos) &&
    (!exigeDocumentoTecnico cat || c.documentoTecnicoAditivos)

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 6 (vigor 2016-01-01). Annual sales volumes are communicated by 30 September of each
year. -/
def volumesVendasEmTempo (ano : Nat) (comunicadoEm : Date) : Bool := decide (comunicadoEm ≤ ⟨ano, 9, 30⟩)

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 10 (vigor 2016-01-01). For tobacco products already on the market on the date of
entry into force of the law, the communication is due by 20 November 2016. -/
def comunicacaoTransitoriaEmTempo (comunicadaEm : Date) : Bool := decide (comunicadaEm ≤ ⟨2016, 11, 20⟩)

/-- Source: Lei 37/2007 [decreto] art. 9-A n.º 1 e 10 (vigor 2016-01-01). The communication is in time: before marketing for a
new product, by 20 Nov 2016 for one already on the market when the law entered into force. -/
def comunicacao9AEmTempo (jaComercializadoNaEntradaEmVigor : Bool) (comunicadaEm comercializadoEm : Date) : Bool :=
  if jaComercializadoNaEntradaEmVigor then comunicacaoTransitoriaEmTempo comunicadaEm
  else comunicacaoAntesDaComercializacao comunicadaEm comercializadoEm

/-- Source: Lei 37/2007 [decreto] art. 10 n.º 1, 2 (vigor 2018-01-01). The reinforced duty (studies) falls on manufacturers and
importers of cigarettes and rolling tobacco containing an additive on the priority list. -/
def obrigadoAEstudos (c : Categoria) (contemAditivoDaListaPrioritaria : Bool) : Bool :=
  (c == .cigarro || c == .tabacoEnrolar) && contemAditivoDaListaPrioritaria

/-- Source: Lei 37/2007 [decreto] art. 10 n.º 7 (vigor 2018-01-01). Small and medium enterprises are exempt from the duties of the
article if the report on the additive is made by another manufacturer or importer. -/
def isentoPME (pme relatorioElaboradoPorOutro : Bool) : Bool := pme && relatorioElaboradoPorOutro

/-- Source: Lei 37/2007 [decreto] art. 10 n.º 2, 7 (vigor 2018-01-01). The duty applies when the product is covered and no
exemption applies. -/
def temDeFazerEstudos (c : Categoria) (aditivoNaLista pme relatorioPorOutro : Bool) : Bool :=
  obrigadoAEstudos c aditivoNaLista && !isentoPME pme relatorioPorOutro

/-- Source: Lei 37/2007 [decreto] art. 10 n.º 4 (vigor 2018-01-01). The report is due 18 months after the additive was placed on the
priority list (CC 279 c): the last day is the corresponding day. -/
def prazoRelatorio (inclusaoNaLista : Date) : Date := Prazos.addMonths inclusaoNaLista 18

def relatorioEmTempo (inclusaoNaLista entregueEm : Date) : Bool := decide (entregueEm ≤ prazoRelatorio inclusaoNaLista)

theorem prazo9A_transitorio : comunicacao9AEmTempo true ⟨2016, 11, 20⟩ ⟨2016, 6, 1⟩ = true ∧
    comunicacao9AEmTempo true ⟨2016, 11, 21⟩ ⟨2016, 6, 1⟩ = false := by decide

theorem pme_nao_se_isenta_sozinha (c : Categoria) : temDeFazerEstudos c true true false = obrigadoAEstudos c true := by
  simp [temDeFazerEstudos, isentoPME]

theorem relatorio_18_meses_exemplo : prazoRelatorio ⟨2020, 8, 31⟩ = ⟨2022, 2, 28⟩ := by decide

theorem comunicacao_ordenada_exemplo : ordemDecrescentePeso [9, 5, 5, 1] = true ∧ ordemDecrescentePeso [5, 9] = false := by decide

/-! ## Articles 11-A to 11-D -/

/-- Source: Lei 37/2007 [decreto] art. 11-A n.º 1, 2 (vigor 2018-01-01). The general warning and the informative message of smoking
tobacco packs. -/
def advertenciaGeral : String := "Fumar mata - deixe já."
def mensagemInformativa : String := "O fumo do tabaco contém mais de 70 substâncias causadoras de cancro."

/-- Source: Lei 37/2007 [decreto] art. 11-A n.º 3 c), 6 (vigor 2018-01-01). The general warning and the message each cover 50 % of the
surface where they are printed (areas in mm^2). -/
def cobre50 (areaAdvertencia areaSuperficie : Nat) : Bool := areaAdvertencia * 100 == 50 * areaSuperficie

/-- Formatting of art. 11-A n.º 3 a), b). -/
structure FormatoTexto where
  helveticaNegritoSobreBranco : Bool
  minusculasExcetoPrimeiraLetra : Bool
  maiorTamanhoPossivel : Bool
  centrado : Bool
  /-- on boxes and outer packs: parallel to the lateral edge -/
  paraleloAoBordo : Bool

/-- Source: Lei 37/2007 [decreto] art. 11-A n.º 3 a), b) (vigor 2018-01-01). Typeface, case, size and placement of the warnings. -/
def formatoOk (f : FormatoTexto) : Bool :=
  f.helveticaNegritoSobreBranco && f.minusculasExcetoPrimeiraLetra && f.maiorTamanhoPossivel && f.centrado && f.paraleloAoBordo

/-- Source: Lei 37/2007 [decreto] art. 11-A n.º 4, 5 (vigor 2018-01-01). On rectangular cigarette and rolling tobacco packs the
warnings are at least 20 mm wide; on hinged-lid boxes the lateral surfaces are at least 16 mm high. -/
def dimensoes11A (paralelepipedica caixaTampaArticulada : Bool) (larguraAdvertenciaMm alturaLateralMm : Nat) : Bool :=
  (!paralelepipedica || decide (20 ≤ larguraAdvertenciaMm)) && (!caixaTampaArticulada || decide (16 ≤ alturaLateralMm))

/-- Share of 30 %. -/
def cobre30 (areaAdvertencia areaSuperficie : Nat) : Bool := areaAdvertencia * 100 == 30 * areaSuperficie

/-- Where the general warning and the message go in a cylindrical rolling-tobacco pack. -/
inductive Superficie where | exteriorDaTampa | interiorDaTampa | outra deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 11-A n.º 6 b) (vigor 2018-01-01). Cylindrical rolling tobacco packs: the general warning on
the outside of the lid, the informative message on the inside. -/
def posicaoEnrolarCilindrica (geral : Bool) : Superficie := if geral then .exteriorDaTampa else .interiorDaTampa

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 3 (vigor 2024-01-16). Three series in annual rotation; `deslocamento` (not in the
text) fixes which series starts. -/
def serieDoAno (deslocamento ano : Nat) : Nat := (ano + deslocamento) % 3

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 3 (vigor 2024-01-16). Each combined warning available in a year appears in equal
number on each brand: the counts of the warnings on a brand are all equal. -/
def igualNumeroPorMarca (contagens : List Nat) : Bool :=
  match contagens with
  | [] => true
  | x :: xs => xs.all (· == x)

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 4 (vigor 2024-01-16). The same text and the same photograph on both sides. -/
def mesmoTextoEFotoNosDoisLados (textoFrente textoVerso fotoFrente fotoVerso : Nat) : Bool :=
  textoFrente == textoVerso && fotoFrente == fotoVerso

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 5 (vigor 2024-01-16). The combined warning covers 65 % of each of the front and
back faces; a cylindrical pack shows two warnings, each covering 65 % of its half of the curved surface. -/
def cobre65 (areaAdvertencia areaFaceOuMetade : Nat) : Bool := areaAdvertencia * 100 == 65 * areaFaceOuMetade

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 6 (vigor 2024-01-16). On cigarette packs the combined warnings are at least 44 mm
high and 52 mm wide. -/
def dimensoesMinimas11B (alturaMm larguraMm : Nat) : Bool := decide (44 ≤ alturaMm) && decide (52 ≤ larguraMm)

/-- Source: Lei 37/2007 [decreto] art. 11-B n.º 1 (vigor 2024-01-16). The obligation: smoking tobacco products (cigarettes, rolling
tobacco, water-pipe tobacco and heated tobacco in so far as it is for smoking) carry combined warnings. -/
def exigeAdvertenciaCombinada (p : Produto) : Bool :=
  paraFumar p && (match categoriaEfetiva p with
    | .cigarro | .tabacoEnrolar | .tabacoCachimboAgua => true
    | .outro => p.aquecido
    | _ => false)

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 1 (vigor 2024-01-16). Smoking tobacco products other than cigarettes, rolling
tobacco, water-pipe tobacco and heated tobacco (cigars, cigarillos, pipe tobacco) are exempt from the informative message and from
the combined warnings. -/
def isentoDeMensagemECombinada (p : Produto) : Bool :=
  paraFumar p && !exigeAdvertenciaCombinada p

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 2 (vigor 2024-01-16). The exempt products carry, besides the general warning, one
of the text warnings of annex II. -/
def exigeAdvertenciaTexto (p : Produto) : Bool := isentoDeMensagemECombinada p

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 7, 8, 9 (vigor 2024-01-16). Area (mm^2) a warning must cover on a surface of the
given area: a percentage (30 for the general warning, 40 for the text warning), but 45 cm^2 = 4500 mm^2 if the surface is above
150 cm^2 = 15000 mm^2 (reading: replacement). The percentage is exact only when the surface is a multiple of 100/pct mm^2, so the
value is given in hundredths of mm^2 (`area * 100`). -/
def areaExigida11C (pct superficieMm2 : Nat) : Nat :=
  if 15000 < superficieMm2 then 4500 * 100 else pct * superficieMm2

/-- The alternative reading of n.º 9: 45 cm^2 as a minimum. -/
def area45Minimo (pct superficieMm2 : Nat) : Nat :=
  if 15000 < superficieMm2 then max (4500 * 100) (pct * superficieMm2) else pct * superficieMm2

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 7, 8 (vigor 2024-01-16). The general warning covers 30 % of the most visible
surface, the text warning 40 % of the relevant surface. -/
def geral11C (superficieMaisVisivelMm2 : Nat) : Nat := areaExigida11C 30 superficieMaisVisivelMm2
def texto11C (superficieRelevanteMm2 : Nat) : Nat := areaExigida11C 40 superficieRelevanteMm2

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 12 (vigor 2024-01-16). The black border is at least 3 mm and at most 4 mm wide and
lies outside the surface reserved for the warnings. -/
def molduraOk (larguraMm : Nat) (foraDaSuperficieReservada : Bool) : Bool :=
  decide (3 ≤ larguraMm) && decide (larguraMm ≤ 4) && foraDaSuperficieReservada

/-- Source: Lei 37/2007 [decreto] art. 11-C n.º 3, 4, 5, 6, 11 (vigor 2024-01-16). The general warning refers to quitting services and
is on the most visible surface; the text warning goes on the next most visible one (on hinged-lid packs, the one visible when the
pack is opened) and is parallel to the main text; text warnings are in equal number per brand where possible
(`igualNumeroPorMarca`). -/
def disposicao11C (geralRefereServicosDeApoio geralNaSuperficieMaisVisivel textoNaSeguinteMaisVisivel paraleloAoTextoPrincipal : Bool) : Bool :=
  geralRefereServicosDeApoio && geralNaSuperficieMaisVisivel && textoNaSeguinteMaisVisivel && paraleloAoTextoPrincipal

/-- Source: Lei 37/2007 [decreto] art. 11-D n.º 1 (vigor 2016-01-01). The warning on combustion-free tobacco products. -/
def advertenciaSemCombustao : String := "Este produto do tabaco prejudica a sua saúde e cria dependência."

/-- Source: Lei 37/2007 [decreto] art. 11-D n.º 2, 3 (vigor 2016-01-01). The warning covers 30 % of the surfaces, appears on the two
largest surfaces of the individual and of any outer pack, parallel to the main text, with the format of art. 11-A n.º 3 a), b); the
50 % of 11-A n.º 3 c) is not required here (it cannot be, see `art11D_n2_n3_conflito`). -/
def semCombustaoOk (areaAdvertencia areaSuperficie : Nat) (nasDuasMaioresSuperficies paraleloAoTextoPrincipal : Bool) (f : FormatoTexto) : Bool :=
  areaAdvertencia * 100 == 30 * areaSuperficie && nasDuasMaioresSuperficies && paraleloAoTextoPrincipal &&
    f.helveticaNegritoSobreBranco && f.minusculasExcetoPrimeiraLetra && f.maiorTamanhoPossivel && f.centrado

/-- Three consecutive years use the three series. -/
theorem rotacao_tres_anos_cobre_series (off ano : Nat) :
    serieDoAno off ano ≠ serieDoAno off (ano + 1) ∧ serieDoAno off ano ≠ serieDoAno off (ano + 2) ∧
    serieDoAno off (ano + 1) ≠ serieDoAno off (ano + 2) := by
  unfold serieDoAno; omega

/-- A product both smoked and combustion-free does not exist: the three classes of 11-B/11-C/11-D partition the products. -/
theorem classes_de_rotulagem_disjuntas (p : Produto) : ¬ (exigeAdvertenciaCombinada p = true ∧ semCombustao p = true) := by
  intro ⟨h1, h2⟩
  simp [exigeAdvertenciaCombinada, paraFumar, h2] at h1

theorem cigarro_e_combinada (p : Produto) (h : p.categoria = .cigarro) :
    exigeAdvertenciaCombinada p = true := by
  simp [exigeAdvertenciaCombinada, paraFumar, semCombustao, categoriaEfetiva, h]

theorem charuto_isento (p : Produto) (h : p.categoria = .charuto) :
    exigeAdvertenciaTexto p = true := by
  simp [exigeAdvertenciaTexto, isentoDeMensagemECombinada, exigeAdvertenciaCombinada, paraFumar, semCombustao,
    categoriaEfetiva, h]

/-- Finding that depends on the reading. If 45 cm^2 replaces the percentage, a text warning covers
60 cm^2 on a 150 cm^2 surface and only 45 cm^2 on a 151 cm^2 one: a step, but a rule with effect. -/
theorem art11C_n9_degrau : texto11C 15000 > texto11C 15100 := by decide

/-- A general warning on a surface just above 150 cm^2 (45 cm^2) covers less than 30 % of 15100 mm^2 (45,3 cm^2). -/
theorem art11C_n9_geral_menos_de_30 : geral11C 15100 < 30 * 15100 := by decide

/-- Finding that depends on the reading. If 45 cm^2 is a minimum, n.º 9 never changes the area,
since 30 % of anything above 150 cm^2 is already above 45 cm^2. Not so if it is a fixed area. -/
theorem art11C_n9_leitura_minimo_inutil (s : Nat) :
    area45Minimo 30 s = 30 * s ∧ area45Minimo 40 s = 40 * s := by
  unfold area45Minimo
  split <;> omega

/-- Under the replacement reading, the required text-warning area is not monotone in the size of the surface. -/
theorem art11C_n9_nao_monotona : ¬ (∀ a b : Nat, a ≤ b → texto11C a ≤ texto11C b) := by
  intro h
  have := h 15000 15100 (by omega)
  revert this; decide

/-- Finding, if the reference of art. 11-D n.º 2 to "os requisitos previstos no n.º 3 do artigo
11.º-A" includes alínea c) ("Cobrir 50 % das superfícies"): n.º 3 of 11-D says 30 %, and no area
satisfies both on a surface that is not empty. If the 30 % is the special rule, there is no
conflict. -/
theorem art11D_n2_n3_conflito (adv sup : Nat) (h : 0 < sup) : ¬ (cobre50 adv sup = true ∧ cobre30 adv sup = true) := by
  intro ⟨h1, h2⟩
  simp [cobre50, cobre30] at h1 h2
  omega

/-- Finding, in the same reading: art. 11-C n.º 10 ("cumprem os requisitos previstos no n.º 3 do
artigo 11.º-A"), with alínea c), against n.º 7 (general warning, 30 %): no area satisfies both. -/
theorem art11C_n7_n10_conflito (adv sup : Nat) (h : 0 < sup) : ¬ (cobre50 adv sup = true ∧ cobre30 adv sup = true) :=
  art11D_n2_n3_conflito adv sup h

/-! ## Article 12 -/

inductive Forma where | paralelepipedica | cilindrica | bolsa | outra deriving DecidableEq, Repr

/-- Source: Lei 37/2007 [decreto] art. 12 n.º 1, 3 (vigor 2016-01-01). A pack of cigarettes is a parallelepiped and holds at least
20 cigarettes. -/
def embalagemCigarrosOk (f : Forma) (numeroCigarros : Nat) : Bool := f == .paralelepipedica && decide (20 ≤ numeroCigarros)

/-- Source: Lei 37/2007 [decreto] art. 12 n.º 2, 4 (vigor 2016-01-01). A pack of rolling tobacco is a parallelepiped, a cylinder or
a pouch, and holds at least 30 g. -/
def embalagemEnrolarOk (f : Forma) (pesoGramas : Nat) : Bool :=
  (f == .paralelepipedica || f == .cilindrica || f == .bolsa) && decide (30 ≤ pesoGramas)

/-- Source: Lei 37/2007 [decreto] art. 12 n.º 5 (vigor 2016-01-01). A cigarette pack may be of cardboard or soft material, but its
opening may not be reclosed or sealed after first opened, except the hinged flap and the hinged-lid box, whose flap or lid is hinged
on the back only. -/
def abertura12Ok (cartaoOuMaterialMacio reabrivelOuFechavelDepois abaMacia caixaTampaArticulada articuladaApenasNaParteTraseira : Bool) : Bool :=
  cartaoOuMaterialMacio && (!reabrivelOuFechavelDepois || ((abaMacia || caixaTampaArticulada) && articuladaApenasNaParteTraseira))

theorem cigarros_20 : embalagemCigarrosOk .paralelepipedica 19 = false ∧ embalagemCigarrosOk .paralelepipedica 20 = true := by decide

theorem enrolar_bolsa_30g : embalagemEnrolarOk .bolsa 30 = true ∧ embalagemEnrolarOk .bolsa 29 = false ∧
    embalagemEnrolarOk .outra 100 = false := by decide

/-! ## Article 14-B and 14-C -/

/-- Source: Lei 37/2007 [decreto] art. 14-B n.º 1 (vigor 2018-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. A new tobacco product is notified to the DGS at least six
months before marketing. -/
def notificacaoEmTempo (notificadaEm comercializacaoPrevistaEm : Date) : Bool :=
  decide (notificadaEm ≤ mesesAntes comercializacaoPrevistaEm 6)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : notificacaoEmTempo ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 37/2007 [decreto] art. 14-B n.º 3 (vigor 2018-01-01). A claim of lower harm or reduced risk needs scientific proof of
both a) (reduces disease risk in current consumers without increasing attractiveness, toxicity, addictiveness or carcinogenic,
mutagenic or reproductive-toxic properties) and b) (a benefit to the health of the population as a whole). -/
def fundamentacaoMenorNocividadeOk (provaA provaB : Bool) : Bool := provaA && provaB

/-- Source: Lei 37/2007 [decreto] art. 14-B n.º 1, 3, 6 (vigor 2018-01-01). A new tobacco product may be marketed only when it was
notified in time, authorised by the DGAE after the DGS opinion, and, if it claims lower harm, the proof of n.º 3 exists. -/
def podeComercializarNovoProduto (notificadoEmTempo autorizadoPelaDGAE alegaMenorNocividade provaA provaB : Bool) : Bool :=
  notificadoEmTempo && autorizadoPelaDGAE && (!alegaMenorNocividade || fundamentacaoMenorNocividadeOk provaA provaB)

/-- Source: Lei 37/2007 [decreto] art. 14-B n.º 8 (vigor 2018-01-01). A marketed new tobacco product follows the rules of the combustion-free
products or of smoking products according to its class. -/
def regimeNovoProduto (p : Produto) : String := if semCombustao p then "sem combustão" else "para fumar"

/-- Source: Lei 37/2007 [decreto] art. 14-C n.º 1, 2 (vigor 2016-01-01). Only e-cigarettes and refills meeting the law are marketed
(except those under the medicinal-product regimes cited), and they must be child-safe, tamper-proof, break-proof and leak-proof, with
a leak-free filling mechanism. -/
def cigEletronicoComercializavel (sujeitoARegimeDoMedicamento cumpreRequisitosDaLei seguroParaCriancas inviolavel inquebravel provaDeDerrame mecanismoEnchimentoSemDerrame : Bool) : Bool :=
  sujeitoARegimeDoMedicamento ||
    (cumpreRequisitosDaLei && seguroParaCriancas && inviolavel && inquebravel && provaDeDerrame && mecanismoEnchimentoSemDerrame)

/-- Source: Lei 37/2007 [decreto] art. 14-C n.º 3 (vigor 2016-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. E-cigarettes and refills are notified to the DGS at least six
months before marketing. -/
def notificacaoCigEletronicoEmTempo (notificadaEm comercializacaoPrevistaEm : Date) : Bool :=
  decide (notificadaEm ≤ mesesAntes comercializacaoPrevistaEm 6)

/-- Source: Lei 37/2007 [decreto] art. 14-C n.º 4 a) a g) (vigor 2016-01-01). The notification contains all seven items. -/
structure Notificacao14C where
  contactos : Bool
  ingredientesEEmissoes : Bool
  dadosToxicologicos : Bool
  dosesEAbsorcaoNicotina : Bool
  descricaoComponentes : Bool
  descricaoProcessoProducaoEDeclaracao : Bool
  declaracaoResponsabilidade : Bool

def Notificacao14C.completa (n : Notificacao14C) : Bool :=
  n.contactos && n.ingredientesEEmissoes && n.dadosToxicologicos && n.dosesEAbsorcaoNicotina &&
    n.descricaoComponentes && n.descricaoProcessoProducaoEDeclaracao && n.declaracaoResponsabilidade

/-- Source: Lei 37/2007 [decreto] art. 14-C n.º 6 (vigor 2016-01-01). A new notification is due for each substantial change. -/
def exigeNovaNotificacao (alteracaoSubstancial : Bool) : Bool := alteracaoSubstancial

/-- Source: Lei 37/2007 [decreto] art. 14-C n.º 8 (vigor 2016-01-01). For e-cigarettes and refills already on the market on
20 May 2016 the notification is due within six months from that date. -/
def prazoTransitorio14C : Date := Prazos.addMonths ⟨2016, 5, 20⟩ 6

def notificacaoTransitoriaEmTempo (notificadaEm : Date) : Bool := decide (notificadaEm ≤ prazoTransitorio14C)

theorem transitorio14C_data : prazoTransitorio14C = ⟨2016, 11, 20⟩ := by decide

theorem seis_meses_notificacao :
    notificacaoEmTempo ⟨2024, 1, 31⟩ ⟨2024, 7, 31⟩ = true ∧ notificacaoEmTempo ⟨2024, 1, 31⟩ ⟨2024, 7, 30⟩ = false := by decide

theorem menor_nocividade_exige_as_duas_provas :
    podeComercializarNovoProduto true true true true false = false ∧ podeComercializarNovoProduto true true false false false = true := by
  decide

theorem notificacao_incompleta (n : Notificacao14C) (h : n.declaracaoResponsabilidade = false) : n.completa = false := by
  simp [Notificacao14C.completa, h]

end Law.Acts.Lei_37_2007.P001
