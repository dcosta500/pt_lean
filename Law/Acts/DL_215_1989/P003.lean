import Law.Common
import Law.EBF.Beneficios
import Law.Prazos.Counting

/-!
# EBF (DL 215/1989, annex), arts. 60, 64, 66, 66-A, 69, 70, 71-A, 74-A

## Articles formalized
* 60: reorganisation of entities: which operations and agreements count (n.ºs 3–4), which entities
  (n.ºs 1, 2, 14, 15), clearance by the Competition Authority (n.º 5), tax-driven operations and the
  15 % surcharge (n.º 6), the three exemptions (n.º 1), the file (n.º 8).
* 64: free supplies by a donee to its donor, outside VAT up to 25 % of the donation.
* 66: receipt, register, yearly return and means of payment of donations.
* 66-A: cooperatives: IRC, waiver, 120 % of education costs, IMT, IMI, stamp duty.
* 69: business location areas (ALE): IMT, ten years of IMI, late request.
* 70: 120 % deduction of fuel costs, and its place in CIRC art. 92.º.
* 71-A: 10 % rate on units of affordable-rent funds, exempt rents, exempt sales to public bodies.
* 74-A: rents of dwellings moved from local lodging to permanent housing.

## Triaged
67, 68, 72, 73: expressly revoked by later budget laws, although the consolidated text still prints them.

## Modelling choices and readings
* Where the article gives no benefit the functions return `none` / `false`: the general regime applies
  and is not computed here. Amounts are in `scaled` units (10⁻⁵ cent).
* Art. 60 n.º 2 does not say whether every entity in the operation, or only the one that claims the
  exemption, must be in an admitted territory: `Territorio60`. The four purposes in n.º 4 a) ii) are
  read as cumulative. The file of n.º 8 is proof, so it is kept apart from the conditions.
* Art. 64: "no seu conjunto" adds up the free supplies that directly benefit the donor; above the limit nothing is
  left out of VAT (the article excludes the supplies "quando" the total fits, not "na parte em que").
* Art. 66-A n.º 2: "75 %" is read as "at least 75 %". Art. 66-A n.º 3 takes pupils and their guardians out
  of both sides of the proportion in b).
* Art. 66-A n.ºs 1, 2 and 4: `Excecoes66A.literal` applies the exceptions of n.ºs 1 and 4 only to the
  cooperatives of n.º 1; `Excecoes66A.comuns` extends them to those of n.º 2.
* Art. 69 n.º 2 does not say in which year the ten years start: `inicio` is a parameter. The 90 days
  follow CC art. 279.º (`Law.Prazos.ccEnd`; LGT art. 57.º n.º 3).
* Art. 74-A n.º 1 b): "estivesse afeto a esse fim até 31 de dezembro de 2022" may ask for use on that
  day or for any use by that day: `Afetacao74A`.
* Arts. 64 and 70 are in force until 31 December 2026 (Lei 73-A/2025 art. 260.º n.º 3; Lei 84/2021
  art. 3.º, printed in the DB inside its art. 2.º); lapse under EBF art. 3.º is the subject of `Law.EBF.Sunset`.

## Findings
* `englobamento_conflito`: art. 71-A n.º 3 adds exempt rents to income for the IRS rate only "quando o
  sujeito passivo opte pelo englobamento dos rendimentos prediais"; n.º 8 adds "os rendimentos isentos nos
  termos dos números anteriores" always. Under the letter of n.º 8 the option in n.º 3 has no effect.
  Treating n.º 3 as the special rule (as DL 68/2019 art. 20.º n.º 2 does) removes the conflict.
* `remissao_codigo_cooperativo`: art. 66-A n.º 7 gives 120 % for the education reserve "prevista no artigo
  70.º" of the Código Cooperativo. In the code in force (Lei 119/2015) art. 70.º is about the auditor and
  the reserve is in art. 97.º; that law has no rule converting references.
* `remissao_donativo`: art. 66 n.º 1 a) refers to "artigo 60.º" for donations without consideration; art. 60.º
  is about reorganisations and the notion of donation is art. 61.º. The provision was first written with the
  right number (art. 56.º-C, Lei 53-A/2006 art. 83.º), so this is a slip of the 2008 renumbering, which
  DL 108/2008 art. 3.º n.º 3 (references follow the renumbering) helps to correct by interpretation.

## Observations (not claimed as errors)
* `excecoes_so_no_n1`: read literally, cooperatives under art. 66-A n.º 2 are exempt also on operations with
  third parties, outside activities and income under withholding. For worker cooperatives the first is
  natural. On withholding, Lei 85/1998 art. 13.º n.º 4 covered both groups; the present n.º 4 covers one.
* Art. 66-A n.º 6 b) says "cooperativas associadas e cooperativas de grau superior"; Lei 85/1998 art. 7.º
  n.º 6 said "associadas a cooperativas de grau superior".
* `precipicio_25`: one cent above 25 % brings all the free supplies of art. 64 back into VAT.
* `tardio_perde`, `isencao_ate_2025`: a request one day late costs at least one of the ten years of art. 69.
* `so_art70_cumpre_92`: art. 70 n.º 5 matters once the fuel uplift exceeds 10 % of taxable profit.

## Left out
* 60 n.º 14 "com as necessárias adaptações"; 71-A n.º 5 (general reference to DL 68/2019); the content of
  art. 46.º and CIMI art. 11.º-A for 66-A n.º 10 (inputs); general rules of EBF arts. 12.º–14.º.
-/

namespace Law.Acts.DL_215_1989.P003
open Law Law.Date

/-! ## Art. 60 — reorganisation of entities -/

/-- Source: DL 215/1989 [anexo] art. 60 n.º 4 b) (vigor 2020-04-01). A set of elements; it is a "ramo de
atividade" when it is, organisationally, an autonomous economic unit able to work by its own means. It may
include the debts contracted for its organisation or operation, which do not change the answer. -/
structure Conjunto where
  unidadeEconomicaAutonoma : Bool
  dividasDoRamo : Cents := 0

def Conjunto.ehRamo (c : Conjunto) : Bool := c.unidadeEconomicaAutonoma

/-- Operations that may be presented as a restructuring. -/
inductive Operacao
  /-- merger of companies, public enterprises, cooperatives or other entities -/
  | fusao
  /-- one entity takes in the whole, or the listed parts, of the activity of another -/
  | incorporacao (totalidade : Bool) (partes : List Conjunto)
  /-- the entity detaches parts and keeps others; `destino`: the detached parts constitute other entities
  or are merged with existing ones -/
  | cisaoDestaque (destacados mantidos : List Conjunto) (destino : Bool)
  /-- the entity is dissolved and its assets divided; each part is a list of sets of elements; `destino`:
  each part is meant to form a new entity or to be merged with existing entities, or with parts of other
  entities split by the same process and for the same purpose -/
  | cisaoDissolucao (partes : List (List Conjunto)) (destino : Bool)
  | outra

/-- Source: DL 215/1989 [anexo] art. 60 n.º 3 (vigor 2020-04-01). The closed list ("apenas") of
restructuring operations: merger, taking in of an activity or of branches, and the two kinds of division. -/
def ehReestruturacao : Operacao → Bool
  | .fusao => true
  | .incorporacao tot ps => tot || (!ps.isEmpty && ps.all Conjunto.ehRamo)
  | .cisaoDestaque d m dest => !d.isEmpty && d.all Conjunto.ehRamo && m.any Conjunto.ehRamo && dest
  | .cisaoDissolucao ps dest => decide (2 ≤ ps.length) && ps.all (·.any Conjunto.ehRamo) && dest
  | .outra => false

/-- Number of branches of activity in a list of sets. -/
def nRamos (l : List Conjunto) : Nat := l.countP Conjunto.ehRamo

/-- An entity with a single branch of activity cannot make a qualifying division that detaches branches:
at least two are needed, one to leave and one to stay. -/
theorem destaque_exige_dois_ramos (d m : List Conjunto) (x : Bool)
    (h : ehReestruturacao (.cisaoDestaque d m x) = true) : 2 ≤ nRamos (d ++ m) := by
  simp only [ehReestruturacao, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨⟨⟨hd, hall⟩, hm⟩, -⟩ := h
  have h1 : 0 < d.countP Conjunto.ehRamo := by
    cases d with
    | nil => simp at hd
    | cons a t =>
      rw [List.countP_pos_iff]
      exact ⟨a, by simp, by simp at hall; exact hall.1⟩
  have h2 : 0 < m.countP Conjunto.ehRamo := by
    rw [List.countP_pos_iff]; simpa using hm
  simp only [nRamos, List.countP_append]; omega

/-- Cooperation agreements. -/
inductive Acordo
  /-- complementary group of companies (ACE) or European economic interest grouping (AEIE);
  `finalidade`: common services, joint purchase or sale, specialisation, market studies, sales promotion,
  know-how, new techniques, training, specific works, or other common purposes of a relevant nature -/
  | agrupamento (nosTermosDaLei finalidade : Bool)
  /-- private-law non-profit legal person formed by public enterprises, companies with wholly or mainly
  public capital, companies and other private-law persons, with the four purposes for their sector -/
  | pessoaColetiva (direitoPrivadoSemFimLucrativo associadosPrevistos : Bool)
      (assistenciaTecnica sistemaInformacao normalizacaoQualidadeTecnologia estudoDoSector : Bool)
  /-- consortium, or association in participation -/
  | consorcioOuParticipacao (nosTermosDaLei desenvolvimentoDiretoProdutivo naturezaImobiliaria : Bool)
  | outro

/-- Source: DL 215/1989 [anexo] art. 60 n.º 4 a) (vigor 2020-04-01). What counts as a cooperation
agreement; contributions to real-estate activities never do in a consortium or association. -/
def ehCooperacao : Acordo → Bool
  | .agrupamento lei fim => lei && fim
  | .pessoaColetiva pj assoc a b c d => pj && assoc && a && b && c && d
  | .consorcioOuParticipacao lei prod imob => lei && prod && !imob
  | .outro => false

/-- What the entity is. -/
inductive Tipo60
  /-- agricultural, commercial, industrial or service activity, carried on directly / as main activity -/
  | atividadeEconomica (diretamente tituloPrincipal : Bool)
  | confederacaoOuAssociacaoPatronalOuSindical
  /-- n.º 15: `objetoPrincipal` = its main object is to represent, promote, foster and support the firms of a
  given area or economic activity -/
  | associacaoEmpresarialOuSetorial (objetoPrincipal : Bool)
  | outro

/-- Where the entity has its seat, effective management or domicile. -/
inductive Pais
  | portugal | outroEstadoMembroUE | estadoComConvencaoCDT | outro
  deriving DecidableEq, Repr

structure Entidade60 where
  tipo : Tipo60
  pais : Pais
  /-- domiciled in a country, territory or region on the list of clearly more favourable regimes -/
  listaRegimeFavoravel : Bool

/-- Source: DL 215/1989 [anexo] art. 60 n.º 2 (vigor 2020-04-01). Portugal, another EU State or a State
with a double-taxation convention in force, except entities domiciled in a listed territory. -/
def territorioAdmitido (e : Entidade60) : Bool := (e.pais != .outro) && !e.listaRegimeFavoravel

/-- Who must meet n.º 2: every entity in the operation, or only the one claiming the benefit. -/
inductive Territorio60 | todas | soBeneficiaria
  deriving DecidableEq, Repr

inductive Via60
  | reestruturacao (o : Operacao)
  | cooperacao (a : Acordo)

structure Caso60 where
  beneficiaria : Entidade60
  outras : List Entidade60
  via : Via60
  /-- the entity reorganises itself as a result of the operation or agreement -/
  reorganizacaoResultante : Bool
  /-- the operation must be notified under Lei 19/2012 -/
  notificavelAdC : Bool
  /-- a favourable decision of the Competition Authority was issued -/
  decisaoFavoravelAdC : Bool
  /-- it is concluded that a tax advantage was the main object, or one of the main objects -/
  objetivoFiscalPrincipal : Bool

/-- Source: DL 215/1989 [anexo] art. 60 n.º 1, n.º 14 and n.º 15 (vigor 2020-04-01). Entities with an economic
activity, direct and main, benefit from restructurings and cooperation agreements; employers' and trade-union
confederations and associations, and business or sector associations, only from mergers and divisions. -/
def ambito60 (t : Tipo60) (v : Via60) : Bool :=
  match t, v with
  | .atividadeEconomica dir princ, .reestruturacao o => dir && princ && ehReestruturacao o
  | .atividadeEconomica dir princ, .cooperacao a => dir && princ && ehCooperacao a
  | .confederacaoOuAssociacaoPatronalOuSindical, .reestruturacao o => fusaoOuCisao o
  | .associacaoEmpresarialOuSetorial obj, .reestruturacao o => obj && fusaoOuCisao o
  | _, _ => false
where
  fusaoOuCisao (o : Operacao) : Bool :=
    match o with
    | .incorporacao .. => false
    | o => ehReestruturacao o

def territorio60 (l : Territorio60) (c : Caso60) : Bool :=
  match l with
  | .todas => territorioAdmitido c.beneficiaria && c.outras.all territorioAdmitido
  | .soBeneficiaria => territorioAdmitido c.beneficiaria

/-- Source: DL 215/1989 [anexo] art. 60 n.ºs 1, 2, 5, 6 and 14 (vigor 2020-04-01). When the regime applies:
scope, territory, a favourable decision where the operation must be notified, and no main tax purpose. -/
def aplicavel60 (l : Territorio60) (c : Caso60) : Bool :=
  ambito60 c.beneficiaria.tipo c.via && c.reorganizacaoResultante && territorio60 l c
    && (!c.notificavelAdC || c.decisaoFavoravelAdC) && !c.objetivoFiscalPrincipal

structure Imovel60 where
  habitacional : Bool
  afetoAtividadePrincipal : Bool
  necessario : Bool  -- needed for the restructuring or the agreement

/-- Source: DL 215/1989 [anexo] art. 60 n.º 1 a) (vigor 2020-04-01). IMT exemption: needed immovables, if not
residential or, being residential, if assigned to the main activity. -/
def isentoIMT60 (l : Territorio60) (c : Caso60) (i : Imovel60) : Bool :=
  aplicavel60 l c && i.necessario && (!i.habitacional || i.afetoAtividadePrincipal)

inductive Bem60
  | imovel (i : Imovel60)
  /-- commercial, industrial or agricultural establishment -/
  | estabelecimento (necessario : Bool)

/-- Source: DL 215/1989 [anexo] art. 60 n.º 1 b) (vigor 2020-04-01). Stamp duty exemption on the transfer of
the same immovables, or of a needed commercial, industrial or agricultural establishment. -/
def isentoSelo60 (l : Territorio60) (c : Caso60) : Bem60 → Bool
  | .imovel i => isentoIMT60 l c i
  | .estabelecimento nec => aplicavel60 l c && nec

/-- Source: DL 215/1989 [anexo] art. 60 n.º 1 c) (vigor 2020-04-01). Exemption from registry and notarial fees and
other legal charges due for acts that are part of the process. -/
def isentoEmolumentos60 (l : Territorio60) (c : Caso60) (atoInseridoNoProcesso : Bool) : Bool :=
  aplicavel60 l c && atoInseridoNoProcesso

/-- Source: DL 215/1989 [anexo] art. 60 n.º 6 (vigor 2020-04-01). Additional assessment when the operation had
a tax advantage as a main object: the tax not paid, plus 15 %. `none`: n.º 6 does not operate. -/
def liquidacaoAdicional60 (c : Caso60) (impostoNaoPago : Cents) : Option Int :=
  if c.objetivoFiscalPrincipal then some (scaled impostoNaoPago 115000) else none

structure Dossier60 where
  descricaoDaOperacao : Bool
  projetoFusaoOuCisao : Bool
  estudoVantagensEconomicas : Bool
  decisaoAdC : Bool

/-- Source: DL 215/1989 [anexo] art. 60 n.º 8 (vigor 2020-04-01). What the tax file (CIRC art. 130.º) must hold;
the project only when the companies code requires it, the decision only when the operation is notifiable. -/
def dossierCompleto60 (c : Caso60) (projetoExigidoCSC : Bool) (d : Dossier60) : Bool :=
  d.descricaoDaOperacao && (!projetoExigidoCSC || d.projetoFusaoOuCisao)
    && d.estudoVantagensEconomicas && (!c.notificavelAdC || d.decisaoAdC)

/-- The two readings of n.º 2 differ exactly when the claimant qualifies and another party does not. -/
theorem leituras_territorio (c : Caso60) :
    aplicavel60 .todas c ≠ aplicavel60 .soBeneficiaria c ↔
      aplicavel60 .soBeneficiaria c = true ∧ c.outras.all territorioAdmitido = false := by
  unfold aplicavel60 territorio60
  cases ambito60 c.beneficiaria.tipo c.via <;> cases c.reorganizacaoResultante <;>
    cases territorioAdmitido c.beneficiaria <;> cases c.outras.all territorioAdmitido <;>
    cases c.notificavelAdC <;> cases c.decisaoFavoravelAdC <;> cases c.objetivoFiscalPrincipal <;> simp

/-! ## Art. 64 — free supplies to the donor -/

/-- A supply of goods or services made by the entity that received the donation. -/
structure Prestacao64 where
  valor : Cents
  aTituloGratuito : Bool
  emBeneficioDiretoDoMecenas : Bool

/-- The supplies the article is about: free of charge and to the direct benefit of the donor. -/
def Prestacao64.abrangida (p : Prestacao64) : Bool := p.aTituloGratuito && p.emBeneficioDiretoDoMecenas

def total64 (ps : List Prestacao64) : Cents := (ps.map (·.valor)).sum

/-- Source: DL 215/1989 [anexo] art. 64 (vigor 2022-06-28). Is supply `p` outside VAT? `ps`: all supplies by the donee
to the donor for this donation. The donation is covered by the Estatuto, `p` is free and directly benefits the donor,
and all supplies of that kind together are worth no more than 25 % of the donation received. -/
def foraDoIVA64 (donativoAbrangido : Bool) (donativo : Cents) (ps : List Prestacao64) (p : Prestacao64) : Bool :=
  donativoAbrangido && p.abrangida
    && decide (100 * total64 (ps.filter Prestacao64.abrangida) ≤ 25 * donativo)

/-- Value of the supplies `ps` that art. 64 does not take out of VAT. -/
def valorNaoExcluido64 (abr : Bool) (donativo : Cents) (ps : List Prestacao64) : Cents :=
  total64 (ps.filter fun p => !foraDoIVA64 abr donativo ps p)

/-- Cliff: for a covered donation of `4 * k` cents, a free benefit of `k` leaves nothing in VAT, and a benefit
one cent larger leaves all of it. -/
theorem precipicio_25 (k : Cents) :
    valorNaoExcluido64 true (4 * k) [⟨k, true, true⟩] = 0 ∧
    valorNaoExcluido64 true (4 * k) [⟨k + 1, true, true⟩] = k + 1 := by
  constructor
  · have h : 100 * k ≤ 25 * (4 * k) := by simp only [Cents] at *; omega
    simp [valorNaoExcluido64, foraDoIVA64, total64, Prestacao64.abrangida, h]
  · have h : ¬ (100 * (k + 1) ≤ 25 * (4 * k)) := by simp only [Cents] at *; omega
    simp [valorNaoExcluido64, foraDoIVA64, total64, Prestacao64.abrangida, h]

/-- Benefits in kind within the 5 % of art. 61.º n.º 3 a), which do not count as consideration, always fit in
the 25 % of art. 64.º. -/
theorem regalias_de_5_fora_do_IVA (donativo r : Cents) (hd : 0 ≤ donativo)
    (h : Law.EBF.Beneficios.art61_regalias_ok r donativo) :
    foraDoIVA64 true donativo [⟨r, true, true⟩] ⟨r, true, true⟩ = true := by
  unfold Law.EBF.Beneficios.art61_regalias_ok at h
  simp [foraDoIVA64, total64, Prestacao64.abrangida]; simp only [Cents] at *; omega

/-! ## Art. 66 — duties of the donee -/

inductive MeioPagamento
  | transferenciaBancaria | chequeNominativo | debitoDireto
  /-- other means; `identificaMecenas`: it allows the donor to be identified -/
  | outro (identificaMecenas : Bool)

def MeioPagamento.identifica : MeioPagamento → Bool
  | .outro b => b
  | _ => true

inductive FormaDonativo
  | dinheiro (meio : MeioPagamento)
  | especie

structure Donativo66 where
  mecenas : String
  nif : Nat
  data : Date
  valor : Cents
  forma : FormaDonativo

/-- Source: DL 215/1989 [anexo] art. 66 n.º 3 (vigor 1900-01-01). Donations in money above 200 € must be made by a
means of payment that identifies the donor, such as bank transfer, nominative cheque or direct debit. -/
def meioAdmitido66 (d : Donativo66) : Bool :=
  match d.forma with
  | .dinheiro m => decide (d.valor ≤ 20000) || m.identifica
  | .especie => true

structure Documento66 where
  montante : Cents
  enquadramentoNoCapitulo : Bool
  mencaoSemContrapartidas : Bool
  qualidadeJuridicaDaBeneficiaria : Bool
  normativoLegal : Bool
  despachoIdentificado : Bool
  montanteEmDinheiro : Option Cents
  bensIdentificados : Bool

/-- Source: DL 215/1989 [anexo] art. 66 n.º 1 a) and n.º 2 (vigor 1900-01-01). What the receipt must state: amount,
classification under the chapter, that nothing was given in return, legal status of the donee, legal basis and, if
recognition is needed, the order; the amount if in money, the goods if in kind. -/
def documentoConforme66 (d : Donativo66) (despachoNecessario : Bool) (x : Documento66) : Bool :=
  decide (x.montante = d.valor) && x.enquadramentoNoCapitulo && x.mencaoSemContrapartidas
    && x.qualidadeJuridicaDaBeneficiaria && x.normativoLegal
    && (!despachoNecessario || x.despachoIdentificado)
    && (match d.forma with
        | .dinheiro _ => decide (x.montanteEmDinheiro = some d.valor)
        | .especie => x.bensIdentificados)

structure Registo66 where
  nome : String
  nif : Nat
  data : Date
  valor : Cents
  deriving DecidableEq

/-- Source: DL 215/1989 [anexo] art. 66 n.º 1 b) (vigor 1900-01-01). The register has, for each donation, the name
and tax number of the donor, the date and the value. -/
def registoConforme66 (ds : List Donativo66) (r : List Registo66) : Bool :=
  ds.all fun d => r.contains ⟨d.mecenas, d.nif, d.data, d.valor⟩

/-- Source: DL 215/1989 [anexo] art. 66 n.º 1 c) (vigor 1900-01-01). Last day to deliver the return on the
donations received in year `ano`: the end of February of the next year. -/
def prazoDeclaracao66 (ano : Nat) : Date := ⟨ano + 1, 2, daysInMonth (ano + 1) 2⟩

/-- Source: DL 215/1989 [anexo] art. 66 n.º 1 c) (vigor 1900-01-01). The return for year `ano` is in time;
`none` = not delivered, which is no failure only if no donation was received in that year. -/
def declaracaoConforme66 (ds : List Donativo66) (ano : Nat) (entrega : Option Date) : Bool :=
  !(ds.any (·.data.y == ano)) || (match entrega with
    | some t => decide (t ≤ prazoDeclaracao66 ano)
    | none => false)

/-- The threshold is per donation: any sum between 200 € and 400 € that would need an identifying means of
payment needs none if given in two halves. -/
theorem fracionar_evita_identificacao (m n : String) (nif : Nat) (t : Date) (v : Cents)
    (h1 : 20000 < v) (h2 : v ≤ 40000) :
    meioAdmitido66 ⟨m, nif, t, v, .dinheiro (.outro false)⟩ = false ∧
    meioAdmitido66 ⟨n, nif, t, v / 2, .dinheiro (.outro false)⟩ = true ∧
    meioAdmitido66 ⟨n, nif, t, v - v / 2, .dinheiro (.outro false)⟩ = true := by
  simp [meioAdmitido66, MeioPagamento.identifica]; simp only [Cents] at *; omega

inductive MateriaEBF | reorganizacaoDeEntidades | nocaoDeDonativo | outra
  deriving DecidableEq, Repr

/-- Subject of the EBF articles that matter for the reference in art. 66.º n.º 1 a). -/
def materiaEBF : Nat → MateriaEBF
  | 60 => .reorganizacaoDeEntidades
  | 61 => .nocaoDeDonativo
  | _ => .outra

/-- Source: DL 215/1989 [anexo] art. 66 n.º 1 a) (vigor 1900-01-01). The article cited for donations "sem
contrapartidas": "de acordo com o previsto no artigo 60.º". -/
def artigoCitadoEm66 : Nat := 60

/-- FINDING. The article cited in art. 66.º n.º 1 a) does not define donations; the next one does. -/
theorem remissao_donativo :
    materiaEBF artigoCitadoEm66 ≠ .nocaoDeDonativo ∧
    materiaEBF (artigoCitadoEm66 + 1) = .nocaoDeDonativo := by decide

/-! ## Art. 66-A — cooperatives -/

/-- Branches of the cooperative sector (Código Cooperativo, Lei 119/2015 art. 4.º n.º 1). -/
inductive Ramo
  | agricola | artesanato | comercializacao | consumidores | credito | cultura | ensino
  | habitacaoConstrucao | pescas | producaoOperaria | servicos | solidariedadeSocial
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 1 a)–e) (vigor 2022-06-28). The branches exempt as such. -/
def ramoDoN1 : Ramo → Bool
  | .agricola | .cultura | .consumidores | .habitacaoConstrucao | .solidariedadeSocial => true
  | _ => false

structure Cooperativa where
  ramo : Ramo
  /-- persons with income from dependent work in the cooperative, and those of them who are members -/
  trabalhadores : Nat
  trabalhadoresMembros : Nat
  /-- members, and those of them who effectively work for it -/
  membros : Nat
  membrosComServico : Nat
  /-- mixed cooperative of the education branch -/
  ensinoMista : Bool
  /-- members who are pupils or their guardians, and those of them counted in `membrosComServico` -/
  alunosEncarregados : Nat
  alunosEncarregadosComServico : Nat
  /-- credit institution, financial company, insurer, reinsurer or entity legally equivalent -/
  financeiraOuSeguradora : Bool
  /-- constituted, registered and working under the Código Cooperativo and complementary law -/
  regular : Bool

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 14 and n.º 16 (vigor 2022-06-28). The article applies to regular
cooperatives of any degree and to "régies cooperativas", but not to financial or insurance entities. -/
def abrangida66A (c : Cooperativa) : Bool := c.regular && !c.financeiraOuSeguradora

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 2 and n.º 3 (vigor 2022-06-28). Both proportions: 75 % of the
employees are members, and 75 % of the members work there (in mixed education cooperatives, without counting
pupils and their guardians). -/
def proporcoes66A (c : Cooperativa) : Bool :=
  let fora := if c.ramo = .ensino ∧ c.ensinoMista = true then c.alunosEncarregados else 0
  let foraServ := if c.ramo = .ensino ∧ c.ensinoMista = true then c.alunosEncarregadosComServico else 0
  decide (75 * c.trabalhadores ≤ 100 * c.trabalhadoresMembros)
    && decide (75 * (c.membros - fora) ≤ 100 * (c.membrosComServico - foraServ))

inductive Isencao66A | n1 | n2 | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 66-A n.ºs 1, 2, 14 and 16 (vigor 2022-06-28). Which IRC exemption a
cooperative has. -/
def isencao66A (c : Cooperativa) : Isencao66A :=
  if !abrangida66A c then .nenhuma
  else if ramoDoN1 c.ramo then .n1
  else if proporcoes66A c then .n2
  else .nenhuma

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 5 (vigor 2022-06-28). Waiver stated in the return for tax period `p`:
the general IRC regime applies from period `p + 1`, for at least five periods. `regresso` is the first period in which
the cooperative wants to be exempt again, if any. Says whether period `t` is under the general regime. -/
def regimeGeralPorRenuncia (p : Nat) (regresso : Option Nat) (t : Nat) : Bool :=
  decide (p + 1 ≤ t) && (match regresso with
    | none => true
    | some r => decide (t ≤ p + 5) || decide (t < r))

/-- Results and income of a cooperative in a period. -/
structure Rendimentos66A where
  comMembros : Cents
  operacoesComTerceiros : Cents
  atividadesAlheias : Cents
  sujeitosARetencao : Cents
  /-- State support as compensation for functions of public interest delegated by the State -/
  apoiosDoEstado : Cents
  /-- fees paid by associated cooperatives (and "cooperativas de grau superior") -/
  quotas : Cents

/-- Do the exceptions of n.ºs 1 and 4 reach only the cooperatives of n.º 1, or also those of n.º 2? -/
inductive Excecoes66A | literal | comuns
  deriving DecidableEq, Repr

def excetuados (r : Rendimentos66A) : Cents :=
  r.operacoesComTerceiros + r.atividadesAlheias + r.sujeitosARetencao

/-- Source: DL 215/1989 [anexo] art. 66-A n.ºs 1, 2, 4, 5, 6, 14 and 16 (vigor 2022-06-28). Income of the cooperative
not covered by an IRC exemption. Under n.º 1: operations with third parties, activities outside its purposes and
income under withholding. After a waiver, or without exemption: everything but the income of n.º 6. Entities
outside the article have none of its exemptions. -/
def naoIsento66A (l : Excecoes66A) (c : Cooperativa) (renunciou : Bool) (r : Rendimentos66A) : Cents :=
  if !abrangida66A c then r.comMembros + excetuados r + r.apoiosDoEstado + r.quotas
  else if renunciou then r.comMembros + excetuados r
  else match isencao66A c, l with
    | .n1, _ => excetuados r
    | .n2, .literal => 0
    | .n2, .comuns => excetuados r
    | .nenhuma, _ => r.comMembros + excetuados r

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 4 (vigor 2022-06-28). For a cooperative exempt under n.º 1, the
withholding is final when it has no other income subject to tax. -/
def retencaoDefinitiva66A (c : Cooperativa) (renunciou : Bool) (r : Rendimentos66A) : Bool :=
  decide (isencao66A c = .n1) && !renunciou
    && decide (r.operacoesComTerceiros = 0) && decide (r.atividadesAlheias = 0)

/-- Whatever return date is asked for, a waiver lasts five periods, and a sixth is exempt if so wanted. -/
theorem renuncia_cinco_periodos (p t : Nat) (regresso : Option Nat) (h1 : p + 1 ≤ t) (h2 : t ≤ p + 5) :
    regimeGeralPorRenuncia p regresso t = true ∧
    regimeGeralPorRenuncia p (some (p + 6)) (p + 6) = false := by
  constructor
  · unfold regimeGeralPorRenuncia; cases regresso <;> simp <;> omega
  · simp [regimeGeralPorRenuncia]

/-- With no employees, condition a) of n.º 2 asks for nothing: only the share of working members counts. -/
theorem sem_trabalhadores (c : Cooperativa) (h : c.trabalhadores = 0) (he : c.ramo ≠ .ensino) :
    proporcoes66A c = decide (75 * c.membros ≤ 100 * c.membrosComServico) := by
  simp [proporcoes66A, h, he]

/-- Read literally, a cooperative under n.º 2 is exempt on the income that n.ºs 1 and 4 keep taxed for the
branches of n.º 1; the two readings differ by exactly that income. -/
theorem excecoes_so_no_n1 (c : Cooperativa) (r : Rendimentos66A) (h : isencao66A c = .n2) :
    naoIsento66A .literal c false r = 0 ∧ naoIsento66A .comuns c false r = excetuados r := by
  have ha : abrangida66A c = true := by
    cases hb : abrangida66A c
    · simp [isencao66A, hb] at h
    · rfl
  simp [naoIsento66A, ha, h]

/-- Subject of the articles of the Código Cooperativo in force (Lei 119/2015) that matter for n.º 7. -/
inductive MateriaCodCoop | revisorOficialDeContas | reservaEducacaoFormacao | outra
  deriving DecidableEq, Repr

def materiaCodCoop : Nat → MateriaCodCoop
  | 70 => .revisorOficialDeContas
  | 97 => .reservaEducacaoFormacao
  | _ => .outra

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 7 (vigor 2022-06-28). Costs met by applying the education and
training reserve, respecting the fifth cooperative principle, may be deducted for 120 % of their amount in the period
in which they are borne. `artigo`: the article of the Código Cooperativo taken as the source of the reserve (the text
says 70). `none`: no uplift. -/
def gastoEducacao66A (artigo : Nat) (c : Cooperativa) (aplicacaoDaReserva quintoPrincipio : Bool)
    (despesa : Cents) : Option Int :=
  if abrangida66A c && aplicacaoDaReserva && quintoPrincipio
      && decide (materiaCodCoop artigo = .reservaEducacaoFormacao)
  then some (scaled despesa 120000) else none

/-- FINDING. With the article number printed in n.º 7 no cost ever qualifies under the code in force; with
art. 97.º, where the reserve now is, the 120 % applies. -/
theorem remissao_codigo_cooperativo (c : Cooperativa) (d : Cents) :
    (∀ a q, gastoEducacao66A 70 c a q d = none) ∧
    (abrangida66A c = true → gastoEducacao66A 97 c true true d = some (d * 120000)) := by
  constructor
  · intro a q; simp [gastoEducacao66A, materiaCodCoop]
  · intro h; simp [gastoEducacao66A, materiaCodCoop, h, scaled]

/-- Source: DL 215/1989 [anexo] art. 66-A n.ºs 8, 9 and 12 (vigor 2022-06-28). Share of IMT (acquiring any right over the
immovable) and of IMI from which the cooperative is exempt, for immovables meant for the seat and the activities of
the corporate object. Only a decision of the municipal assembly of the place changes it: `deliberacao` is the measure
it fixed (`some 0` = revoked); `none`, no decision, leaves the full exemption, whatever any other body decided. -/
def medidaIsencaoIMTeIMI66A (c : Cooperativa) (sedeEAtividadesDoObjeto : Bool) (deliberacao : Option Rate) : Rate :=
  if abrangida66A c && sedeEAtividadesDoObjeto then deliberacao.getD 100000 else 0

inductive Proprietaria66A
  | cooperativaHabitacao (c : Cooperativa)
  | associacaoDeMoradores
  | outra

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 11 (vigor 2022-06-28). The yearly request for the state of the
buildings on 31 December of `ano` is made to the tax authority in January of `ano + 1`, and identifies the members
to whom they were then assigned. -/
def pedidoConforme66A (ano : Nat) (apresentado : Date) (identificaCooperantesEm31Dez : Bool) : Bool :=
  apresentado.y == ano + 1 && apresentado.m == 1 && identificaCooperantesEm31Dez

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 10 and n.º 11 (vigor 2022-06-28). Urban residential buildings owned by a
housing cooperative or a residents' association and assigned to members in collective ownership, for their own
permanent home, have the exemptions of CIMI art. 11.º-A and EBF art. 46.º if the terms of one of them are met and
the yearly request was made. -/
def isentoIMIHabitacao66A (p : Proprietaria66A) (urbanoHabitacional cedidoAMembrosPropriedadeColetiva
    habitacaoPropriaPermanente : Bool) (condicoesCIMI11A condicoesEBF46 : Bool) (pedidoConforme : Bool) : Bool :=
  (match p with
    | .cooperativaHabitacao c => abrangida66A c && decide (c.ramo = .habitacaoConstrucao)
    | .associacaoDeMoradores => true
    | .outra => false)
  && urbanoHabitacional && cedidoAMembrosPropriedadeColetiva && habitacaoPropriaPermanente
  && (condicoesCIMI11A || condicoesEBF46) && pedidoConforme

/-- Source: DL 215/1989 [anexo] art. 66-A n.º 13 (vigor 2022-06-28). Stamp duty exemption on acts, contracts,
documents, titles and other facts, free transfers included, when the tax is a charge of the cooperative. -/
def isentoSelo66A (c : Cooperativa) (encargoDaCooperativa : Bool) : Bool :=
  abrangida66A c && encargoDaCooperativa

/-! ## Art. 69 — business location areas -/

inductive Zona69
  | areaLocalizacaoEmpresarial
  /-- business park of the Madeira region under DLR 28/2001/M -/
  | parqueEmpresarialMadeira
  | outra
  deriving DecidableEq, Repr

inductive Sujeito69 | sociedadeGestora | empresaInstalada | outro
  deriving DecidableEq, Repr

structure Caso69 where
  zona : Zona69
  sujeito : Sujeito69
  /-- prior recognition of the municipal interest by the competent body -/
  interesseMunicipal : Bool
  /-- date of acquisition, or of conclusion of the works -/
  evento : Date

/-- Source: DL 215/1989 [anexo] art. 69 n.ºs 3, 6 and 7 (vigor 1900-01-01). Common conditions: the area (or a Madeira
business park), the managing company or a firm installed there, recognised municipal interest, and acquisition or
conclusion by 31 December 2016. -/
def condicoes69 (c : Caso69) : Bool :=
  decide (c.zona ≠ .outra) && decide (c.sujeito ≠ .outro) && c.interesseMunicipal
    && decide (c.evento ≤ ⟨2016, 12, 31⟩)

/-- Source: DL 215/1989 [anexo] art. 69 n.º 1 (vigor 1900-01-01). IMT exemption; only for acquisitions. -/
def isentoIMT69 (c : Caso69) (aquisicao : Bool) : Bool := condicoes69 c && aquisicao

/-- Source: DL 215/1989 [anexo] art. 69 n.º 4 (vigor 1900-01-01). The request is made within 90 days from the
acquisition or the conclusion of the works. -/
def pedidoEmTempo69 (C : Law.Prazos.Cal) (evento pedido : Date) : Bool :=
  decide (pedido.toDays ≤ Law.Prazos.ccEnd C evento.toDays 90)

/-- Source: DL 215/1989 [anexo] art. 69 n.º 2 and n.º 5 (vigor 1900-01-01). First and last exempt year for IMI.
`inicio` is the first year had the request been in time. A late request moves the start to the year after it, but not
the end. -/
def anosIMI69 (emTempo : Bool) (inicio anoPedido : Nat) : Nat × Nat :=
  (if emTempo then inicio else anoPedido + 1, inicio + 9)

/-- Source: DL 215/1989 [anexo] art. 69 n.ºs 2 to 7 (vigor 1900-01-01). Is the building exempt from IMI in year `t`?
`fundamentado`: the request is reasoned and has the proof of municipal interest attached. -/
def isentoIMI69 (C : Law.Prazos.Cal) (c : Caso69) (pedido : Date) (fundamentado : Bool) (inicio t : Nat) : Bool :=
  let a := anosIMI69 (pedidoEmTempo69 C c.evento pedido) inicio pedido.y
  condicoes69 c && fundamentado && decide (a.1 ≤ t) && decide (t ≤ a.2)

/-- Number of exempt years. -/
def duracao69 (emTempo : Bool) (inicio anoPedido : Nat) : Nat :=
  (anosIMI69 emTempo inicio anoPedido).2 + 1 - (anosIMI69 emTempo inicio anoPedido).1

/-- In time: ten years. Late by `k` calendar years: `9 - k`, so a late request in the same year already costs one
year, and from the ninth year on nothing is left. -/
theorem tardio_perde (inicio k : Nat) :
    duracao69 true inicio (inicio + k) = 10 ∧ duracao69 false inicio (inicio + k) = 9 - k := by
  simp [duracao69, anosIMI69]; omega

/-- If the ten years start in the year of the acquisition or works, no IMI exemption reaches 2026. -/
theorem isencao_ate_2025 (C : Law.Prazos.Cal) (c : Caso69) (pedido : Date) (f : Bool) (t : Nat)
    (hm : c.evento.m ≤ 12 ∧ c.evento.d ≤ 31)
    (h : isentoIMI69 C c pedido f c.evento.y t = true) : t ≤ 2025 := by
  simp only [isentoIMI69, condicoes69, anosIMI69, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨-, hd⟩, -⟩, -⟩, ht⟩ := h
  have hk : c.evento.key ≤ (⟨2016, 12, 31⟩ : Date).key := hd
  simp only [Date.key] at hk
  omega

/-! ## Art. 70 — fuel costs -/

inductive Veiculo70
  /-- public passenger transport; fixed tangible asset of an IRC taxpayer; licensed by IMT, I. P. -/
  | passageiros (ativoFixoDeSujeitoIRC licenciadoIMT : Bool)
  /-- road haulage, public or for others; gross weight in kg; asset of an IRC taxpayer, or rented without
  driver by one; licensed by IMT, I. P. -/
  | mercadorias (publicoOuContaDeOutrem : Bool) (pesoBrutoKg : Nat)
      (ativoFixoDeSujeitoIRC alugadoSemCondutorPorSujeitoIRC licenciadoIMT : Bool)
  /-- taxi; fixed tangible asset of an IRS or IRC taxpayer; organised accounts; duly licensed -/
  | taxi (ativoFixoDeSujeitoIRSouIRC contabilidadeOrganizada licenciado : Bool)
  | outro

/-- Source: DL 215/1989 [anexo] art. 70 n.º 4 a)–c) (vigor 1900-01-01). Vehicles whose fuel counts. -/
def veiculoAbrangido70 : Veiculo70 → Bool
  | .passageiros ativo lic => ativo && lic
  | .mercadorias pub peso ativo alug lic => pub && decide (3500 ≤ peso) && (ativo || alug) && lic
  | .taxi ativo cont lic => ativo && cont && lic
  | .outro => false

structure Combustivel70 where
  gasto : Cents
  adquiridoEmPortugal : Bool
  veiculo : Veiculo70
  inicioDoPeriodo : Date
  /-- the fuel benefited from the partial refund for professional diesel -/
  reembolsoGasoleoProfissional : Bool

/-- Source: DL 215/1989 [anexo] art. 70 n.ºs 4, 6 and 7 (vigor 1900-01-01). Fuel bought in Portugal for a covered
vehicle is deducted for 120 % of its cost, in tax periods starting from 1 January 2016; from periods starting on or
after 1 January 2017, not if it had the refund for professional diesel. `none`: no uplift. -/
def deducao70 (g : Combustivel70) : Option Int :=
  if g.adquiridoEmPortugal && veiculoAbrangido70 g.veiculo
      && decide ((⟨2016, 1, 1⟩ : Date) ≤ g.inicioDoPeriodo)
      && !(decide ((⟨2017, 1, 1⟩ : Date) ≤ g.inicioDoPeriodo) && g.reembolsoGasoleoProfissional)
  then some (scaled g.gasto 120000) else none

/-- Source: DL 215/1989 [anexo] art. 70 n.º 5 (vigor 1900-01-01). CIRC art. 92.º n.º 1 requires the IRC assessed to
be at least 90 % of the tax without tax benefits. The art. 70.º uplift is outside that rule, so it stays deducted in
the tax used for comparison. `lucro`: taxable profit without any benefit; `maj70`: the 20 % uplift; `outros`: other
deductions from profit that art. 92.º does count. All at IRC rate `taxa`. -/
def cumpre92 (taxa : Rate) (lucro maj70 outros : Cents) : Prop :=
  90 * (taxa * (lucro - maj70)) ≤ 100 * (taxa * (lucro - maj70 - outros))

/-- The same test if art. 70.º n.º 5 did not exist. -/
def cumpre92SemN5 (taxa : Rate) (lucro maj70 outros : Cents) : Prop :=
  90 * (taxa * lucro) ≤ 100 * (taxa * (lucro - maj70 - outros))

/-- A company whose only benefit is art. 70.º always meets art. 92.º; without n.º 5 it would do so only while the
uplift is at most 10 % of the profit. -/
theorem so_art70_cumpre_92 (taxa : Rate) (lucro maj : Cents) (ht : 0 < taxa) (hm : maj ≤ lucro) :
    cumpre92 taxa lucro maj 0 ∧ (cumpre92SemN5 taxa lucro maj 0 ↔ 10 * maj ≤ lucro) := by
  simp only [cumpre92, cumpre92SemN5, Int.sub_zero, Cents, Rate] at *
  constructor
  · have h0 : 0 ≤ taxa * (lucro - maj) := Int.mul_nonneg (Int.le_of_lt ht) (Int.sub_nonneg_of_le hm)
    exact Int.mul_le_mul_of_nonneg_right (by decide) h0
  · have e1 : 90 * (taxa * lucro) = taxa * (90 * lucro) := Int.mul_left_comm ..
    have e2 : 100 * (taxa * (lucro - maj)) = taxa * (100 * (lucro - maj)) := Int.mul_left_comm ..
    rw [e1, e2, Int.mul_le_mul_left ht]
    omega

/-- Under IRS only a taxi can qualify: a sole trader's bus or lorry, owned and not used by an IRC taxpayer,
never does. -/
theorem irs_so_taxi (lic pub : Bool) (peso : Nat) :
    veiculoAbrangido70 (.passageiros false lic) = false ∧
    veiculoAbrangido70 (.mercadorias pub peso false false lic) = false ∧
    veiculoAbrangido70 (.taxi true true true) = true := by
  simp [veiculoAbrangido70]

/-! ## Art. 71-A — affordable rents and sales to public bodies -/

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 1 (vigor 2024-01-01). Real-estate investment funds and companies under
national law with at least 75 % of their assets in immovables let for housing at affordable cost. -/
def organismoAbrangido71A (fundoOuSociedadeInvestimentoImobiliario legislacaoNacional : Bool)
    (ativos imoveisArrendamentoAcessivel : Cents) : Bool :=
  fundoOuSociedadeInvestimentoImobiliario && legislacaoNacional
    && decide (75 * ativos ≤ 100 * imoveisArrendamentoAcessivel)

inductive Titular71A
  /-- non-resident entity; `isencaoArt27`: EBF art. 27.º exempts it -/
  | naoResidente (isencaoArt27 : Bool)
  /-- resident IRS taxpayer -/
  | residenteIRS (ambitoAtividadeEmpresarial optaEnglobamento : Bool)
  | outro

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 2 (vigor 2024-01-01). Tax of 10 % on the positive balance of gains and
losses from selling units of such a body. `none`: the 10 % rate does not apply to this holder. -/
def imposto71A (organismo : Bool) (t : Titular71A) (maisValias menosValias : Cents) : Option Int :=
  let sujeito := match t with
    | .naoResidente isento => !isento
    | .residenteIRS empresarial opta => !empresarial && !opta
    | .outro => false
  if organismo && sujeito then some (scaled (max 0 (maisValias - menosValias)) 10000) else none

/-- Municipal programmes. `limites`: for each type of dwelling, the general rent limit of the programme and the
ceiling of the ministerial order (Portaria 176/2019, annex I, tables 1 and 2, for housing; the order under DL 68/2019
art. 10.º n.º 1 a) for students). -/
inductive Programa71A
  | habitacional (iniciativaMunicipal : Bool) (prazoMinimoAnos : Nat) (limites : List (Cents × Cents))
  | estudantil (iniciativaMunicipal estudantesDeslocados : Bool) (limites : List (Cents × Cents))
  | outro

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 4 (vigor 2024-01-01). Programmes that count: lettings and sublettings
for housing with a minimum term of five years or more, or to students away from home, in both cases with rent limits
by type within the official ceiling. -/
def programaAbrangido71A : Programa71A → Bool
  | .habitacional mun anos lim => mun && decide (5 ≤ anos) && lim.all (fun x => decide (x.1 ≤ x.2))
  | .estudantil mun desl lim => mun && desl && lim.all (fun x => decide (x.1 ≤ x.2))
  | .outro => false

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 3 and n.º 6 (vigor 2024-01-01). Rents under such a programme are exempt
from IRS and IRC for the duration of the contract, once recognised by the member of the Government responsible for
finance. -/
def rendaIsenta71A (p : Programa71A) (reconhecida : Bool) (inicioContrato fimContrato obtida : Date) : Bool :=
  programaAbrangido71A p && reconhecida && decide (inicioContrato ≤ obtida) && decide (obtida ≤ fimContrato)

inductive Comprador71A
  | estado | regiaoAutonoma | entidadePublicaEmpresarialHabitacao | autarquiaLocal | outro
  deriving DecidableEq, Repr

inductive Bem71A | imovelHabitacao | terrenoConstrucao | outro
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 7 (vigor 2024-01-01). Gains from selling dwellings or building land to
the State, the autonomous regions, public housing enterprises or local authorities are exempt from IRS and IRC, except
for sellers domiciled in a listed more favourable territory and sales through a right of preference. -/
def ganhoIsento71A (c : Comprador71A) (b : Bem71A) (vendedorListaRegimeFavoravel exercicioPreferencia : Bool) :
    Bool :=
  decide (c ≠ .outro) && decide (b ≠ .outro) && !vendedorListaRegimeFavoravel && !exercicioPreferencia

/-- Does n.º 8 reach the exempt rents too ("números anteriores"), or does n.º 3 rule them as the special case? -/
inductive Leitura71A | letraDoN8 | n3Especial
  deriving DecidableEq, Repr

inductive Isento71A | renda | ganho
  deriving DecidableEq, Repr

/-- Source: DL 215/1989 [anexo] art. 71-A n.º 3 and n.º 8 (vigor 2024-01-01). Is the exempt income added, in IRS, to
find the rate for the other income? Gains: always (n.º 8). Rents: n.º 3 says only if the taxpayer opts to aggregate
rental income; the letter of n.º 8 says always. -/
def englobado71A (l : Leitura71A) (r : Isento71A) (optaEnglobarPrediais : Bool) : Bool :=
  match r, l with
  | .ganho, _ => true
  | .renda, .letraDoN8 => true
  | .renda, .n3Especial => optaEnglobarPrediais

/-- Rate for the other income, for a rate table `tabela` (a function of the income considered). -/
def taxaRestantes71A (tabela : Cents → Rate) (outros isentos : Cents) (englobado : Bool) : Rate :=
  tabela (if englobado then outros + isentos else outros)

/-- FINDING. The two paragraphs disagree on exempt rents exactly for the taxpayer who does not opt for
aggregation; under the letter of n.º 8 the option makes no difference; and with any non-decreasing table that letter
never lowers the rate on the other income. -/
theorem englobamento_conflito :
    (∀ opta, englobado71A .letraDoN8 .renda opta ≠ englobado71A .n3Especial .renda opta ↔ opta = false) ∧
    (∀ a b, englobado71A .letraDoN8 .renda a = englobado71A .letraDoN8 .renda b) ∧
    (∀ (tabela : Cents → Rate) (outros isentos : Cents) (opta : Bool),
      (∀ x y, x ≤ y → tabela x ≤ tabela y) → 0 ≤ isentos →
      taxaRestantes71A tabela outros isentos (englobado71A .n3Especial .renda opta) ≤
        taxaRestantes71A tabela outros isentos (englobado71A .letraDoN8 .renda opta)) := by
  refine ⟨by decide, by decide, ?_⟩
  intro tab o i opta hmono hi
  cases opta
  · simp only [taxaRestantes71A, englobado71A]; exact hmono _ _ (Int.le_add_of_nonneg_right hi)
  · exact Int.le_refl _

/-! ## Art. 74-A — from local lodging to permanent housing -/

/-- "estivesse afeto a esse fim até 31 de dezembro de 2022": still in use on that day, or in use at some time by then. -/
inductive Afetacao74A | nesseDia | algumaVezAteEntao
  deriving DecidableEq, Repr

structure Caso74A where
  arrendamentoHabitacaoPermanente : Bool
  /-- the rent comes from moving a dwelling used as local lodging to letting for permanent housing -/
  transferidoDeAlojamentoLocal : Bool
  registoAL : Date
  inicioAfetacao : Date
  /-- last day of use as local lodging -/
  fimAfetacao : Date
  celebracao : Date
  inscricaoPortalFinancas : Date

/-- Source: DL 215/1989 [anexo] art. 74-A n.º 1 b) (vigor 1900-01-01). The lodging was registered, and used as such,
until 31 December 2022. -/
def condicaoB74A (l : Afetacao74A) (c : Caso74A) : Bool :=
  decide (c.registoAL ≤ ⟨2022, 12, 31⟩) && decide (c.inicioAfetacao ≤ ⟨2022, 12, 31⟩)
    && (match l with
        | .nesseDia => decide ((⟨2022, 12, 31⟩ : Date) ≤ c.fimAfetacao)
        | .algumaVezAteEntao => true)

/-- Source: DL 215/1989 [anexo] art. 74-A n.º 1 and n.º 2 (vigor 1900-01-01). Rent obtained on day `obtida` is exempt
from IRS and IRC: permanent housing, dwelling moved from local lodging, condition b), contract both signed and
registered in Portal das Finanças by 31 December 2024, and rent obtained by 31 December 2029. -/
def rendaIsenta74A (l : Afetacao74A) (c : Caso74A) (obtida : Date) : Bool :=
  c.arrendamentoHabitacaoPermanente && c.transferidoDeAlojamentoLocal && condicaoB74A l c
    && decide (c.celebracao ≤ ⟨2024, 12, 31⟩) && decide (c.inscricaoPortalFinancas ≤ ⟨2024, 12, 31⟩)
    && decide (obtida ≤ ⟨2029, 12, 31⟩)

/-- The readings of b) differ exactly for a lodging that had stopped before 31 December 2022 and meets every other
condition. -/
theorem leituras_74A (c : Caso74A) (t : Date) :
    rendaIsenta74A .nesseDia c t ≠ rendaIsenta74A .algumaVezAteEntao c t ↔
      rendaIsenta74A .algumaVezAteEntao c t = true ∧ c.fimAfetacao < ⟨2022, 12, 31⟩ := by
  have hlt : (c.fimAfetacao < (⟨2022, 12, 31⟩ : Date)) ↔ ¬ ((⟨2022, 12, 31⟩ : Date) ≤ c.fimAfetacao) := by
    show _ < _ ↔ ¬ (_ ≤ _); exact Nat.not_le.symm
  rw [hlt]
  unfold rendaIsenta74A condicaoB74A
  by_cases h : (⟨2022, 12, 31⟩ : Date) ≤ c.fimAfetacao <;> simp [h, and_assoc]

end Law.Acts.DL_215_1989.P003
