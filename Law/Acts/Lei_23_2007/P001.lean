import Law.Common
import Law.Prazos.Counting
import Law.Estrangeiros.Lei23_2007

/-!
# Lei n.º 23/2007 (entry, stay, exit and removal of foreigners) — batch 001

## Formalized
Arts. 3 (definitions with a quantity: temporary activity, investment activity, high qualifications, legal resident,
seasonal visas, long-term mobility; and the two definitions of "centro de investigação"), 14 (declaration of entry), 15
(lodging forms), 16 (reporting of lodging), 19 (travel document for refugees), 28 (travel documents issued by foreign
missions), 31 (minors), 31-A (exit bans), 33 and 33-A (alerts), 38 (refusal of entry), 40-D (border return), 40-I
(screening), 42 and 43 (passenger data).

## Modelling choices
* Days are day numbers (`Date.toDays`); hours are counted on any common clock. `C` is any calendar (`Law.Prazos.Cal`).
* Counting of periods. Only arts. 14 and 16 say «dias úteis», and the law has no rule of its own.
  The same rule is used in the four modules of the law:
  - Steps of a procedure (decisions, opinions, documents asked for, the appeal of art. 166): working
    days, `cpaEnd C false`. CPA (DL 4/2015) art. 2 n.º 5 («aplicam-se subsidiariamente aos
    procedimentos administrativos especiais») and art. 87 b), c) and f). Periods in months end on
    the corresponding day (CC art. 279 c)), and only that end moves: `roll C.opn`.
  - Trial for judicial expulsion (arts. 154 and 155): continuous days, also in court holidays, and
    the end moves to a day the court is open, `cpcEnd C true` (art. 156; CPP arts. 103 n.º 2 d) and
    104; CPC art. 138 n.ºs 1 and 2).
  - Duties of the person outside a procedure: continuous days, and an end on a Sunday or a holiday
    moves, `ccEnd` (CC arts. 279 b), c), e) and 296). Weak point: an end on a Saturday does not
    move, although the service is closed.
  - Durations (visas, stays, absences, reflection, entry bans) and limits on liberty: continuous
    days, and the end never moves. They are not periods for an act, and moving the end of a limit
    on liberty would lengthen the restriction.
  - Minimum notices: counted back in continuous days, and the limit does not move.
  - Periods between States or for the legislature, and fixed dates: as written.
  The other reading counts all of them in continuous days, because arts. 14 and 16 say «dias úteis»
  and the other articles do not.
  Here, the copy of art. 31-A n.º 7 is a duty outside a procedure; its 90 days are the duration of
  the registration. Limits on liberty: detention, arts. 40-D and 40-I, and the 48 hours and 15 days
  of art. 31-A n.º 4, which limit a restriction decided without a judge. Art. 28 says only «três
  dias»; both counts are given (`art28_cc_antes_de_cpa`: CC art. 279 never ends later than the CPA).
* Minor = has not completed 18 years (CC 122). Emancipation is not modelled.
* Matters of judgment or of fact outside the text are named `Bool` inputs.
* The coimas for breach are in other articles (196, 197, 199, 203) and are only named in the docstrings.

## Readings
* Art. 3 n.º 1 d): the five years of the opening words apply to the activity; the three years of ix) to the jobs. The
  words "por um período mínimo de três anos" close the limb on an existing company; whether they also cover the jobs of a
  new company is the parameter `tresAnosNova`. "Em regra" is not given any weight.
* Art. 15 n.º 3 dispenses with personal completion and signature, not with the form of each person (n.º 2).
* Art. 15 n.º 5: the day after the report of departure is the first day of the year of conservation.
* Art. 16 n.º 1 does not say what starts the three days; the start of the lodging is used.
* Art. 31 n.º 1 joins by "ou" the minor without a parent and the absence in Portugal of an authorised person. Taken
  literally, a minor who arrives with both parents is refused if nobody in Portugal was authorised, and an unaccompanied
  minor is refused even if an authorised person is waiting; reading "ou" as "e" removes this. This is an ambiguity of
  drafting, not a proven defect: both readings are encoded (`recusa31_leituras_iff` gives the exact cases where they differ).
* Art. 31-A n.º 7: the 30 days and the 90 days run from the registration; without the copy of the court request the
  registration is taken to lapse with the period to deliver it, so that there is no day without
  protection while the copy can still be delivered (the text does not say it expressly).
* Art. 33 n.º 3: two readings of the first limb (`indicacaoFacultativa`).
* Art. 42 n.º 4: "48 horas antes da chegada" is a latest time, like "até duas horas antes da saída".

## Findings
* `centro_definicoes_divergem_iff`, `centro_nao_reconhecido`: art. 3 n.º 1 defines «Centro de investigação» twice. F)
  requires that it "seja reconhecido oficialmente", pp) does not. Arts. 57 and 91-B repeat the requirement in their own
  text, but arts. 61 n.º 1 e) and 62 n.º 2 do not, so there the choice of definition decides. Art. 62 n.º 3 speaks of a centre "oficialmente reconhecido", which would be
  redundant under f).
* `imobiliario_so_pela_sociedade`, `imobiliario_exemplo`: the ban on real-estate investment of art. 3 n.º 5 covers the
  "subalíneas referidas no número anterior", that is ii) and v) to viii). Ix) (500 000 € in a company, with jobs) is left
  out, so capital put into a real-estate company with five permanent jobs is not caught. Whether
  this is a defect depends on the reading: it is if leaving out ix) is a slip, since jobs created in
  real estate are barred under ii); it is not if it is a choice, since ix) already requires a
  company with jobs and n.º 4 leaves it out too. The text does not show which.

## Other results
* `art43_janela_vazia_iff`: under art. 43 n.º 3 the authority erases the data after the passengers enter but within 24 hours
  of transmission; no such moment exists if they enter more than 24 hours after transmission. Not a finding: data still
  needed for border control are excepted.
* `saldo_minimo`: border return uses up at most 126 of the 180 days of arts. 146 n.º 3 and 160 n.º 3 a).

## Left out
Art. 3: definitions that only identify persons, bodies, systems or documents without a quantity. Art. 14 n.º 2 (portaria).
Art. 15 n.ºs 1 and 4, art. 16 n.º 3 (purpose, registration as user and form of transmission). Art. 19 n.º 3 (effect of
the document). Art. 31-A n.º 2 (examples), n.ºs 3, 8 and 9 (contacts between authorities, Regulation (EU) 2018/1862).
Art. 33-A n.º 4 still names the "Sistema Integrado de Informação do SEF", which n.ºs 1 and 5 call SII UCFE; it is
treated as the same system. Art. 40-I n.ºs 1, 2 and 5. Art. 42 n.º 3, art. 43 n.ºs 2 and 5.
-/

namespace Law.Acts.Lei_23_2007.P001

open Law Law.Date Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 c) (vigor 2026-09-11). Temporary professional activity: seasonal or not
lasting, of at most six months unless carried out under an investment contract. -/
def atividadeTemporaria (sazonalOuNaoDuradoura contratoInvestimento : Bool) (inicio fim : Date) : Bool :=
  sazonalOuNaoDuradoura && (contratoInvestimento || decide (fim ≤ addMonths inicio 6))

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 t) (vigor 2026-09-11). High professional qualifications: a higher-education
diploma, or at least five years (here in months) of experience of comparable level that is relevant to the profession or sector of the
contract or promise of contract. -/
def qualificacoesElevadas (diploma : Bool) (mesesExperiencia : Nat) (nivelComparavel pertinente : Bool) : Bool :=
  diploma || (decide (60 ≤ mesesExperiencia) && nivelComparavel && pertinente)

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 v) (vigor 2026-09-11). Legal resident: holder of a residence title in Portugal
valid for one year or more. `validade` is the first day of the title and the day on which it ends. -/
def residenteLegal (validade : Option (Date × Date)) : Bool :=
  match validade with
  | some (de, ate) => decide (addMonths de 12 ≤ ate)
  | none => false

inductive VistoSazonal | curtaDuracao | longaDuracao
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 ee) and ff) (vigor 2026-09-11). Visa for seasonal work by length of stay in
days: short-stay visa (art. 51-A) up to 90 days, long-stay visa (art. 56-A) above 90. -/
def vistoSazonal (dias : Nat) : VistoSazonal := if dias ≤ 90 then .curtaDuracao else .longaDuracao

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 kk) (vigor 2026-09-11). «Autorização de residência ICT móvel»: for a worker
transferred within the company, by mobility granted by another Member State, to live and work here for more than 90
days. -/
def ictMovel (trabalhadorTransferido mobilidadeOutroEstado : Bool) (dias : Nat) : Bool :=
  trabalhadorTransferido && mobilidadeOutroEstado && decide (90 < dias)

/-! ### The two definitions of research centre -/

structure Centro where
  /-- It is a body ("organismo"), public or private. -/
  organismo : Bool
  /-- It is a research and development unit, public or private. -/
  unidadeID : Bool
  efetuaInvestigacao : Bool
  reconhecido : Bool

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 f) (vigor 2026-09-11). «Centro de investigação», first definition: a body or a
research and development unit that does research "e seja reconhecido oficialmente". -/
def centroF (c : Centro) : Bool := (c.organismo || c.unidadeID) && c.efetuaInvestigacao && c.reconhecido

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 pp) (vigor 2026-09-11). «Centro de investigação», second definition: "um
organismo público ou privado que efetua investigação". -/
def centroPP (c : Centro) : Bool := c.organismo && c.efetuaInvestigacao

/-- **Finding.** The two definitions give different answers exactly for a research body without official recognition and
for a recognised research unit that is not itself a body. -/
theorem centro_definicoes_divergem_iff (c : Centro) :
    centroF c ≠ centroPP c ↔
      c.efetuaInvestigacao = true ∧
        ((c.organismo = true ∧ c.reconhecido = false) ∨
         (c.organismo = false ∧ c.unidadeID = true ∧ c.reconhecido = true)) := by
  obtain ⟨a, b, d, e⟩ := c
  cases a <;> cases b <;> cases d <;> cases e <;> decide

/-- **Finding.** A research body without official recognition is always a research centre under pp) and never under f). -/
theorem centro_nao_reconhecido (c : Centro) (ho : c.organismo = true) (hi : c.efetuaInvestigacao = true)
    (hr : c.reconhecido = false) : centroPP c = true ∧ centroF c = false := by
  simp [centroPP, centroF, ho, hi, hr]

/-! ### Investment activity -/

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-- How a company is funded under ix). -/
inductive Sociedade
  /-- New company, with the number of permanent jobs created. -/
  | nova (permanentesCriados : Nat)
  /-- More capital for an existing company: permanent jobs created; jobs kept and, among them, the permanent ones. -/
  | reforco (permanentesCriados mantidos permanentesMantidos : Nat)

/-- The situations of art. 3 n.º 1 d) in force. Amounts in cents. -/
inductive Situacao
  /-- ii) jobs created. -/
  | emprego (postos : Nat)
  /-- v) capital applied in research by institutions integrated in the national scientific and technological system. -/
  | investigacao (capital : Cents) (instituicaoIntegrada : Bool)
  /-- vi) capital applied in artistic production or cultural heritage through one of the listed entities. -/
  | cultura (capital : Cents) (atravesDeEntidadeListada : Bool)
  /-- vii) units of investment or venture-capital funds aimed at the capitalisation of companies: maturity in months when
  the investment is made, total of the fund's investments, and the part placed in companies with their seat in Portugal. -/
  | fundo (capital : Cents) (capitalizacaoEmpresas leiPortuguesa : Bool) (maturidade : Nat) (total emPortugal : Cents)
  /-- viii) parts of collective investment undertakings that are not real-estate ones; same data. -/
  | oic (capital : Cents) (naoImobiliario leiPortuguesa : Bool) (maturidade : Nat) (total emPortugal : Cents)
  /-- ix) a company with its seat in Portugal, and the months for which the jobs are kept. -/
  | sociedade (capital : Cents) (sedeEmPortugal : Bool) (forma : Sociedade) (mesesPostos : Nat)

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 3 (vigor 2026-09-11). Low-density territory: listed in Portaria 208/2017, and with
fewer than 100 inhabitants per km² or a GDP per head below 75 % of the national average. -/
def baixaDensidade (naPortaria : Bool) (habitantes km2 pibPerCapita mediaNacional : Nat) : Bool :=
  naPortaria && (decide (habitantes < 100 * km2) || decide (100 * pibPerCapita < 75 * mediaNacional))

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 2 (vigor 2026-09-11). Minimum `x` of ii), v) or vi), which may be 20 % lower when the
activity is carried out in a low-density territory (`bd`). -/
def minimo (bd : Bool) (x : Int) : Int := if bd then x * 80 / 100 else x

/-- Jobs of ix). New company: five permanent jobs. Existing company: at least five permanent jobs created, or at least ten
jobs kept of which at least five permanent. In both limbs of the existing company, for at least three years; `tresAnosNova` says whether the
three years also apply to a new company. -/
def postosSociedade (tresAnosNova : Bool) (meses : Nat) : Sociedade → Bool
  | .nova p => decide (5 ≤ p) && (!tresAnosNova || decide (36 ≤ meses))
  | .reforco p m mp => (decide (5 ≤ p) || (decide (10 ≤ m) && decide (5 ≤ mp))) && decide (36 ≤ meses)

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 1 d) ii), v) to ix) (vigor 2026-09-11). The situation meets its own minimum: 10 jobs;
500 000 € in research; 250 000 € in culture; 500 000 € in funds or undertakings under Portuguese law with a maturity of
five years and 60 % of the investments in companies with seat in Portugal; 500 000 € in a company with seat in Portugal, with jobs. -/
def situacaoCumprida (tresAnosNova bd : Bool) : Situacao → Bool
  | .emprego n => decide (minimo bd 10 ≤ (n : Int))
  | .investigacao c i => decide (minimo bd (eur 500000) ≤ c) && i
  | .cultura c e => decide (minimo bd (eur 250000) ≤ c) && e
  | .fundo c ce lp mat t p =>
      decide (eur 500000 ≤ c) && ce && lp && decide (60 ≤ mat) && decide (60 * t ≤ 100 * p)
  | .oic c ni lp mat t p =>
      decide (eur 500000 ≤ c) && ni && lp && decide (60 ≤ mat) && decide (60 * t ≤ 100 * p)
  | .sociedade c s f m => decide (eur 500000 ≤ c) && s && postosSociedade tresAnosNova m f

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 4 (vigor 2026-09-11). Subparagraphs whose impact is assessed every two years: ii) and
v) to viii). Ix) is not among them. -/
def avaliacaoBienal : Situacao → Bool
  | .sociedade .. => false
  | _ => true

/-- Source: Lei 23/2007 [corpo] art. 3 n.º 5 (vigor 2026-09-11). Investments "previstas nas subalíneas referidas no número
anterior" may not be intended, directly or indirectly, for real estate. -/
def proibidoImobiliario (s : Situacao) (imobiliario : Bool) : Bool := avaliacaoBienal s && imobiliario

/-- Source: Lei 23/2007 [corpo] art. 3 n.ºs 1 d), 2 and 5 (vigor 2026-09-11). Investment activity: carried out personally or through
a company, leading to one of the situations in Portugal for at least five years (`meses`), and not barred by n.º 5. -/
def atividadeInvestimento (tresAnosNova bd imobiliario : Bool) (meses : Nat) (s : Situacao) : Bool :=
  situacaoCumprida tresAnosNova bd s && decide (60 ≤ meses) && !proibidoImobiliario s imobiliario

/-- A low-density territory never hurts, and it changes nothing for vii), viii) and ix). -/
theorem baixaDensidade_efeito (r : Bool) (s : Situacao) :
    (situacaoCumprida r false s = true → situacaoCumprida r true s = true) ∧
    ((∃ c a b m t p, s = .fundo c a b m t p ∨ s = .oic c a b m t p) ∨ (∃ c a f m, s = .sociedade c a f m) →
      situacaoCumprida r true s = situacaoCumprida r false s) := by
  constructor
  · cases s <;> simp [situacaoCumprida, minimo, eur] <;> (try intro h) <;> (try simp_all) <;> omega
  · rintro (⟨c, a, b, m, t, p, rfl | rfl⟩ | ⟨c, a, f, m, rfl⟩) <;> rfl

/-- **Finding, if the omission of ix) is a slip.** An investment intended for real estate can
qualify only through ix), the company route. -/
theorem imobiliario_so_pela_sociedade (r bd : Bool) (meses : Nat) (s : Situacao)
    (h : atividadeInvestimento r bd true meses s = true) : ∃ c a f m, s = .sociedade c a f m := by
  cases s <;> simp_all [atividadeInvestimento, proibidoImobiliario, avaliacaoBienal]

/-- **Same finding.** And it does qualify there on the same terms as any other investment: whether a
company investment is accepted does not depend on its being intended for real estate. -/
theorem imobiliario_indiferente_na_sociedade (r bd i : Bool) (meses : Nat) (c : Cents) (a : Bool) (f : Sociedade)
    (m : Nat) : atividadeInvestimento r bd i meses (.sociedade c a f m) =
      atividadeInvestimento r bd false meses (.sociedade c a f m) := by
  simp [atividadeInvestimento, proibidoImobiliario, avaliacaoBienal]

/-- **Same finding.** Example: 500 000 € in a new real-estate company with ten permanent jobs
qualifies under ix), while the creation of the same ten jobs in real estate is barred under ii). -/
theorem imobiliario_exemplo :
    atividadeInvestimento true false true 60 (.sociedade (eur 500000) true (.nova 10) 60) = true ∧
    atividadeInvestimento true false true 60 (.emprego 10) = false := by decide

/-- If the jobs of ix) had to last as long as the activity itself (five years), the three years would never matter. -/
theorem tres_anos_sem_efeito (r bd i : Bool) (meses m : Nat) (c : Cents) (a : Bool) (p : Nat) (hm : meses ≤ m)
    (h : atividadeInvestimento false bd i meses (.sociedade c a (.nova p) m) = true) :
    atividadeInvestimento r bd i meses (.sociedade c a (.nova p) m) = true := by
  simp [atividadeInvestimento, situacaoCumprida, postosSociedade, proibidoImobiliario, avaliacaoBienal] at h ⊢
  refine ⟨⟨h.1.1, h.1.2, Or.inr ?_⟩, h.2⟩
  omega

/-! ## Arts. 14 to 16 — declaration of entry and lodging -/

/-- Whoever provides the lodging. -/
structure Alojamento where
  /-- Operator of a hotel establishment, complementary tourist lodging or tourist complex. -/
  empresaTuristica : Bool
  /-- Lodging provided for consideration. -/
  oneroso : Bool

/-- Source: Lei 23/2007 [corpo] art. 16 n.º 1 (vigor 2023-10-29). Who must report the lodging of a foreign citizen: the tourist
operators listed, and everyone else who provides lodging for consideration. -/
def obrigadoComunicar (a : Alojamento) : Bool := a.empresaTuristica || a.oneroso

/-- Last day of three working days after day `s` (CPA 87). -/
def tresDiasUteis (C : Cal) (s : Nat) : Nat := cpaEnd C false s 3

structure Entrada where
  dia : Date
  fronteiraSemControlo : Bool
  vindoDeEstadoMembro : Bool
  residente : Bool
  /-- First day of an authorised stay and the day on which it ends (CC 279 c)), if any. -/
  permanenciaAutorizada : Option (Date × Date)
  /-- Where the person settles "logo após a entrada", if in lodging provided by someone else. -/
  alojamentoImediato : Option Alojamento
  /-- Covered by the Community regime or an equivalent one. -/
  regimeComunitario : Bool

/-- Source: Lei 23/2007 [corpo] art. 14 n.º 3 (vigor 2023-10-29). Exempt: residents and persons authorised to stay for more than
six months; those who settle at once in a hotel or other lodging subject to art. 16 n.º 1; the Community regime. -/
def dispensado14 (e : Entrada) : Bool :=
  e.residente ||
  (match e.permanenciaAutorizada with
   | some (de, ate) => decide (addMonths de 6 < ate)
   | none => false) ||
  (match e.alojamentoImediato with
   | some a => obrigadoComunicar a
   | none => false) ||
  e.regimeComunitario

/-- Source: Lei 23/2007 [corpo] art. 14 n.ºs 1 and 3 (vigor 2023-10-29). Who must declare the entry: a foreign citizen who comes
from another Member State through a border without control and is not exempt. -/
def deveDeclarar (e : Entrada) : Bool :=
  e.fronteiraSemControlo && e.vindoDeEstadoMembro && !dispensado14 e

/-- Source: Lei 23/2007 [corpo] art. 14 n.ºs 1 and 2 (vigor 2023-10-29). On day `hoje` the duty is breached: the three working days
from the date of entry are over and no declaration was made in time to the competent security force. The coima is in
art. 197. -/
def infracao14 (C : Cal) (e : Entrada) (declaracao : Option Nat) (hoje : Nat) : Bool :=
  deveDeclarar e && decide (tresDiasUteis C e.dia.toDays < hoje) &&
  !(match declaracao with
    | some d => decide (d ≤ tresDiasUteis C e.dia.toDays)
    | none => false)

/-- Whoever settles at once in lodging subject to art. 16 n.º 1 need not declare: the duty to report falls on the lodging
provider instead. Someone who stays free of charge with a private person has to declare. -/
theorem declarar_ou_comunicar (e : Entrada) (a : Alojamento) (h : e.alojamentoImediato = some a)
    (hd : deveDeclarar e = true) : obrigadoComunicar a = false := by
  simp [deveDeclarar, dispensado14, h] at hd
  simp [hd]

/-- A person lodged. `familia` groups spouses and the minors who accompany them; `grupo` groups a travel group. -/
structure Hospede where
  id : Nat
  /-- Foreign citizen, nationals of other Member States included. -/
  estrangeiro : Bool
  familia : Option Nat
  conjuge : Bool
  grupo : Option Nat

/-- Source: Lei 23/2007 [corpo] art. 15 n.ºs 2 and 3 (vigor 2023-10-29). Who may complete and sign the form of `h`: the person
himself; one of the spouses, for the couple and the minors with them; a member of the travel group, for all members. -/
def podeAssinar (s h : Hospede) : Bool :=
  s.id == h.id || (h.familia.isSome && s.familia == h.familia && s.conjuge) ||
  (h.grupo.isSome && s.grupo == h.grupo)

/-- Source: Lei 23/2007 [corpo] art. 15 n.º 2 (vigor 2023-10-29). Number of lodging forms: one for each foreign citizen. -/
def boletinsDevidos (hs : List Hospede) : Nat := (hs.filter (·.estrangeiro)).length

/-- Source: Lei 23/2007 [corpo] art. 15 n.ºs 2 and 3 (vigor 2023-10-29). The persons `assinantes` are enough to sign the forms of
all the foreign guests. -/
def assinaturasBastam (assinantes hs : List Hospede) : Bool :=
  hs.all fun h => !h.estrangeiro || assinantes.any fun s => podeAssinar s h

/-- Source: Lei 23/2007 [corpo] art. 15 n.º 5 (vigor 2023-10-29). Last day on which forms, duplicates and substitute media are kept:
one year counted from the day after the report of departure. `none`: departure not reported, so the year has not
started. -/
def conservacaoAte (comunicacaoSaida : Option Date) : Option Date :=
  comunicacaoSaida.map fun d => addMonths d 12

/-- A reportable fact (start of lodging or departure): the day it happened and the day it was reported to the GNR or PSP. -/
structure Facto where
  dia : Nat
  comunicado : Option Nat

/-- Reported within three working days. -/
def comunicadoATempo (C : Cal) (f : Facto) : Bool :=
  match f.comunicado with
  | some d => decide (d ≤ tresDiasUteis C f.dia)
  | none => false

/-- Source: Lei 23/2007 [corpo] art. 16 n.ºs 1 and 2 (vigor 2023-10-29). On day `hoje` the lodging provider is in breach: the
lodging, or the departure once it happened, was not reported by lodging form to the GNR or PSP within three working
days. The coima is in art. 203. -/
def infracao16 (C : Cal) (a : Alojamento) (inicio : Facto) (saida : Option Facto) (hoje : Nat) : Bool :=
  obrigadoComunicar a &&
  ((decide (tresDiasUteis C inicio.dia < hoje) && !comunicadoATempo C inicio) ||
   (match saida with
    | some s => decide (tresDiasUteis C s.dia < hoje) && !comunicadoATempo C s
    | none => false))

/-! ## Arts. 19 and 28 — travel documents -/

/-- Completed `anos` years of age on day `t`. -/
def completou (anos : Nat) (nasc t : Date) : Bool := decide (addMonths nasc (12 * anos) ≤ t)

/-- Source: Lei 23/2007 [corpo] art. 19 n.º 1 (vigor 2023-10-29). Who may obtain the travel document: foreign citizens resident as
refugees under the asylum law, and refugees covered by § 11 of the annex to the 1951 Geneva Convention. -/
def podeObterTitulo (residenteRefugiado paragrafo11 : Bool) : Bool := residenteRefugiado || paragrafo11

/-- Source: Lei 23/2007 [corpo] art. 19 n.º 2 (vigor 2023-10-29). Last day of validity: five years from issue. -/
def tituloValidoAte (emissao : Date) : Date := addMonths emissao 60

/-- Source: Lei 23/2007 [corpo] art. 19 n.º 2 (vigor 2023-10-29). The document is renewed only in association with a renewal of the residence
title. The text gives no length for the renewal. -/
def tituloRenovavel (residenciaRenovada : Bool) : Bool := residenciaRenovada

/-- Source: Lei 23/2007 [corpo] art. 19 n.º 5 (vigor 2023-10-29). Persons the document may include: one person, or the holder and
children or adopted children under 10. `outros`: date of birth and whether a child or adopted child of the holder. -/
def titularesAdmitidos (emissao : Date) (outros : List (Date × Bool)) : Bool :=
  outros.all fun (nasc, filho) => filho && !completou 10 nasc emissao

/-- Source: Lei 23/2007 [corpo] art. 28 (vigor 2023-10-29). Who must present the document to the AIMA for a visa: non-resident
foreign citizens with travel documents issued in Portugal by diplomatic missions or consular posts or sections. -/
def deveApresentar (residente emitidoEmPortugal porMissaoOuConsulado : Bool) : Bool :=
  !residente && emitidoEmPortugal && porMissaoOuConsulado

/-- Source: Lei 23/2007 [corpo] art. 28 (vigor 2023-10-29). Last day to present it: three days after the date of issue, counted in
working days (CPA 87) or continuously (CC 279). Failure is punished by art. 199. -/
def prazo28 (C : Cal) (diasUteis : Bool) (emissao : Nat) : Nat :=
  if diasUteis then cpaEnd C false emissao 3 else ccEnd C emissao 3

/-- The continuous count never ends after the working-day count. -/
theorem art28_cc_antes_de_cpa (C : Cal) (s : Nat) : prazo28 C false s ≤ prazo28 C true s := by
  have h1 : ∀ z, C.opn z = true → ccOpen C z = true := by
    intro z hz
    simp [Cal.opn, Cal.biz] at hz
    simp [ccOpen, isSun, hz.1.2]
    omega
  have h2 := roll_sub C.opn (ccOpen C) h1 (s + 3)
  have h3 := roll_mono C.opn (addC_ge C.biz s 3)
  simp only [prazo28, cpaEnd, ccEnd, Bool.false_eq_true, ↓reduceIte]
  have h4 : ccEff 3 = 3 := rfl
  rw [h4]
  omega

/-! ## Art. 31 — minors -/

/-- Under 18 on day `t`. -/
def menor (nasc t : Date) : Bool := !completou 18 nasc t

structure EntradaMenor where
  nasc : Date
  dia : Date
  /-- Accompanied by whoever exercises parental power. -/
  acompanhado : Bool
  /-- There is in Portugal a person duly authorised by the legal representative who takes charge of the stay. -/
  responsavelEmPortugal : Bool
  /-- Youth tourism or exchange. -/
  turismoOuIntercambio : Bool

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 1 (vigor 2022-08-26). Refusal of entry to a foreign minor under 18. `literal`: either
ground is enough ("ou"); otherwise both are required. Youth tourism and exchange are reserved. -/
def recusa31 (literal : Bool) (m : EntradaMenor) : Bool :=
  menor m.nasc m.dia && !m.turismoOuIntercambio &&
  (if literal then !m.acompanhado || !m.responsavelEmPortugal
   else !m.acompanhado && !m.responsavelEmPortugal)

/-- The readings of n.º 1 differ exactly when one ground is met and the other is not: the minor who comes with
the parents and has no authorised person in Portugal, and the minor who comes alone and has one. The literal text
refuses both. -/
theorem recusa31_leituras_iff (m : EntradaMenor) :
    recusa31 true m ≠ recusa31 false m ↔
      menor m.nasc m.dia = true ∧ m.turismoOuIntercambio = false ∧ m.acompanhado ≠ m.responsavelEmPortugal := by
  unfold recusa31
  cases menor m.nasc m.dia <;> cases m.turismoOuIntercambio <;> cases m.acompanhado <;>
    cases m.responsavelEmPortugal <;> decide

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 2 (vigor 2022-08-26). The entry of a foreign minor is not authorised when the person with
parental responsibilities, or the one to whom the minor is formally entrusted, is not admitted, save in exceptional and duly justified cases. -/
def recusaPorAcompanhante (responsavelNaoAdmitido casoExcecional : Bool) : Bool :=
  responsavelNaoAdmitido && !casoExcecional

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 3 (vigor 2022-08-26). If the minor is not admitted, entry is also refused to the person to
whom the minor was entrusted. A parent is not mentioned here. -/
def recusaAQuemFoiConfiado (menorAdmitido : Bool) : Bool := !menorAdmitido

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 4 (vigor 2022-08-26). Refusal of exit: minor, Portuguese or resident foreigner,
travelling without whoever exercises parental responsibilities and without that person's legally certified
authorisation. -/
def recusaSaida (nasc dia : Date) (nacional estrangeiroResidente acompanhado autorizacaoCertificada : Bool) : Bool :=
  menor nasc dia && (nacional || estrangeiroResidente) && !acompanhado && !autorizacaoCertificada

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 5 (vigor 2022-08-26). Material support and assistance (food, hygiene, lodging, medical care) are due to an
unaccompanied minor awaiting a decision on admission or repatriation. -/
def apoioDevido (menorDesacompanhado aguardaAdmissao aguardaRepatriamento : Bool) : Bool :=
  menorDesacompanhado && (aguardaAdmissao || aguardaRepatriamento)

/-- Source: Lei 23/2007 [corpo] art. 31 n.º 6 (vigor 2022-08-26). An unaccompanied minor may be repatriated only to the country of origin or
to a third country willing to receive him, and only with guarantees of adequate reception and assistance on arrival. -/
def repatriamentoPermitido (paisDeOrigem terceiroDisposto garantias : Bool) : Bool :=
  (paisDeOrigem || terceiroDisposto) && garantias

/-! ## Art. 31-A — exit bans -/

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 1 (vigor 2023-10-29). Exit is refused to whoever was barred from travelling or from
leaving the country by a court. -/
def recusaSaidaJudicial (impedido decretadoJudicialmente : Bool) : Bool := impedido && decretadoJudicialmente

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 4 (vigor 2023-10-29). The criminal police or health authority competent in the matter
may issue the alert itself only in an exceptional, manifestly and demonstrably urgent situation in which the court cannot be reached in time. -/
def emissaoSemJuiz (autoridadeCompetente excecional urgenciaFundamentada juizInacessivel : Bool) : Bool :=
  autoridadeCompetente && excecional && urgenciaFundamentada && juizInacessivel

/-- Categories of alert: points a) to e) of art. 32 n.º 1 of Regulation (EU) 2018/1862. -/
inductive Alinea32 | a | b | c | d | e
  deriving DecidableEq

/-- A period expressed in hours or in days. -/
inductive Prazo
  | horas (n : Nat)
  | dias (n : Nat)
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 4 (vigor 2023-10-29). Maximum period for the court to validate an alert issued
without it: 48 hours for points c), d) and e); 15 days for point a). None for point b): it is about
missing persons who need no protection, so there is no travel ban to validate. -/
def prazoValidacao : Alinea32 → Option Prazo
  | .c | .d | .e => some (.horas 48)
  | .a => some (.dias 15)
  | .b => none

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 4 (vigor 2023-10-29). The validation at hour `validacao` is in time, counted from the
report to the judicial authority at hour `comunicacao` (same clock, from midnight of a first day). A
limit on a restriction of liberty: the end does not move to a working day. -/
def validadaATempo (k : Alinea32) (comunicacao validacao : Nat) : Bool :=
  match prazoValidacao k with
  | some (.horas n) => decide (validacao ≤ comunicacao + n)
  | some (.dias n) => decide (validacao / 24 ≤ comunicacao / 24 + n)
  | none => true

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 5 (vigor 2023-10-29). An exit ban on a minor decreted in proceedings on parental
responsibilities or on protection is in force on day `t`: until the decision is changed or the minor comes of age. -/
def interdicaoMenorVigora (nasc decretada : Date) (alterada : Option Date) (t : Date) : Bool :=
  decide (decretada ≤ t) && menor nasc t &&
  (match alterada with
   | some a => decide (t < a)
   | none => true)

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 6 (vigor 2023-10-29). Exceptional opposition to the exit of a minor, stated to the
security force: court protection cannot be had in time, and the declarant invokes and proves standing under the Civil Code. -/
def oposicaoAdmitida (tutelaJudicialATempo legitimidadeComprovada : Bool) : Bool :=
  !tutelaJudicialATempo && legitimidadeComprovada

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 7 (vigor 2023-10-29); DL 47344/1966 [anexo] arts. 279
b) and e) and 296 (vigor 1900-01-01). The copy of the court request reached the security force in
the first 30 days; an end on a Sunday or a holiday moves. -/
def copiaATempo (C : Cal) (inscricao : Nat) (copia : Option Nat) : Bool :=
  match copia with
  | some d => decide (d ≤ ccEnd C inscricao 30)
  | none => false

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 7 (vigor 2023-10-29). Last possible day of the
registered opposition: 90 days, a duration, if the copy of the request for court confirmation
arrives in time; otherwise the last day to deliver it. -/
def oposicaoAte (C : Cal) (inscricao : Nat) (copia : Option Nat) : Nat :=
  if copiaATempo C inscricao copia then inscricao + 90 else ccEnd C inscricao 30

/-- Registered on Friday 9 October 2026: the 30th day is Sunday 8 November, so a copy of Monday the
9th is in time and one of the 10th is not. Without a copy the registration lasts until the 9th. -/
theorem copia_ao_domingo_passa :
    copiaATempo pt (Date.toDays ⟨2026, 10, 9⟩) (some (Date.toDays ⟨2026, 11, 9⟩)) = true ∧
    copiaATempo pt (Date.toDays ⟨2026, 10, 9⟩) (some (Date.toDays ⟨2026, 11, 10⟩)) = false ∧
    oposicaoAte pt (Date.toDays ⟨2026, 10, 9⟩) none = Date.toDays ⟨2026, 11, 9⟩ := by
  decide +kernel

/-- Source: Lei 23/2007 [corpo] art. 31-A n.º 7 (vigor 2023-10-29). The opposition goes to the SIRENE office and into the SIS only if the copy
arrived in time and the security force considers it necessary in the interests of the minor. -/
def oposicaoParaSIS (C : Cal) (inscricao : Nat) (copia : Option Nat) (necessaria : Bool) : Bool :=
  copiaATempo C inscricao copia && necessaria

/-! ## Arts. 33 and 33-A — alerts -/

/-- Source: Lei 23/2007 [corpo] art. 33 n.º 1 (vigor 2025-02-14). Alert in the SII UCFE for refusal of entry and stay, mandatory on
any of the grounds a) to e). -/
def indicacaoObrigatoria (afastamentoOuExpulsao reenvioPorReadmissao indiciosFactosGraves ameacaOuIntencaoGrave
    conduzidoAFronteira : Bool) : Bool :=
  afastamentoOuExpulsao || reenvioPorReadmissao || indiciosFactosGraves || ameacaOuIntencaoGrave || conduzidoAFronteira

/-- Source: Lei 23/2007 [corpo] art. 33 n.º 2 (vigor 2025-02-14). Alert on a beneficiary of support for voluntary return, removed in the
case of art. 139 n.º 3 (the amounts received were repaid with legal interest). -/
def indicacaoRegressoVoluntario (beneficiario restituiuComJuros : Bool) : Bool := beneficiario && !restituiuComJuros

/-- A conviction to a custodial sentence. -/
structure Condenacao where
  transitada : Bool
  meses : Nat
  suspensa : Bool

/-- Final convictions to a custodial sentence of one year or more. -/
def relevantes (cs : List Condenacao) : List Condenacao := cs.filter fun c => c.transitada && decide (12 ≤ c.meses)

/-- Source: Lei 23/2007 [corpo] art. 33 n.º 3 (vigor 2025-02-14). The alert may be entered for a final custodial sentence of at least
one year, even if not served, or for more than one such conviction, even if suspended. `unicaSuspensaConta`: a single
suspended sentence is already covered by "ainda que esta não tenha sido cumprida". -/
def indicacaoFacultativa (unicaSuspensaConta : Bool) (cs : List Condenacao) : Bool :=
  (relevantes cs).any (fun c => unicaSuspensaConta || !c.suspensa) || decide (2 ≤ (relevantes cs).length)

/-- If a single suspended sentence is enough, the second limb of n.º 3 (more than one conviction) adds nothing. -/
theorem segunda_parte_inutil (cs : List Condenacao) :
    indicacaoFacultativa true cs = (relevantes cs).any (fun _ => true) := by
  unfold indicacaoFacultativa
  cases relevantes cs <;> simp

/-- The two readings of n.º 3 differ exactly for a person with a single relevant conviction, and that one suspended. -/
theorem indicacaoFacultativa_leituras_iff (cs : List Condenacao) :
    indicacaoFacultativa true cs ≠ indicacaoFacultativa false cs ↔ ∃ c, relevantes cs = [c] ∧ c.suspensa = true := by
  unfold indicacaoFacultativa
  match relevantes cs with
  | [] => simp
  | [c] => cases h : c.suspensa <;> simp [h]
  | a :: b :: l => simp

/-- A removal or judicial expulsion decision. -/
structure Afastamento where
  /-- A period for voluntary departure was fixed under art. 160 n.º 1. -/
  prazoVoluntario : Bool
  /-- Entry ban attached to the decision, in months. -/
  interdicao : Option Nat
  /-- Day of effective departure, once it is proved or known. -/
  saida : Option Date

inductive Indicacao
  /-- Alert for return, in the SIS. -/
  | regresso
  /-- Alert for refusal of entry and stay, in the SII UCFE and the SIS. -/
  | recusaEntrada
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 33-A n.ºs 1, 3 and 4 (vigor 2025-08-21). Alert
in force. An executed decision (including active readmission, conduction to the border and supported
voluntary return) gives an alert for refusal of entry.

If a period for voluntary departure was fixed, there is an alert for return, which stays after that
period ends and until the departure is proved or known (n.º 4); it is then deleted, and replaced by
an alert for refusal of entry if the decision carries an entry ban. -/
def indicacaoVigente (a : Afastamento) : Option Indicacao :=
  match a.saida, a.prazoVoluntario with
  | none, true => some .regresso
  | none, false => none
  | some _, false => some .recusaEntrada
  | some _, true => if a.interdicao.isSome then some .recusaEntrada else none

/-- Source: Lei 23/2007 [corpo] art. 33-A n.º 2 (vigor 2025-08-21). Last day of the entry ban: its length runs only from the effective
departure. `none`: no ban, or the person has not left and the ban has not started to run. -/
def interdicaoAte (a : Afastamento) : Option Date :=
  match a.saida, a.interdicao with
  | some s, some k => some (addMonths s k)
  | _, _ => none

/-- Source: Lei 23/2007 [corpo] art. 33-A n.ºs 5 and 6 (vigor 2025-08-21). Alert after a refusal of entry at the border: the refusal
was based on art. 32 n.º 1 d), the personal circumstances were assessed, the presence is a threat to public order, public security or national security,
and the length fixed by order of the GNR or PSP head (`meses`) is at most five years. -/
def indicacaoNaFronteira (recusaAlineaD avaliacaoPessoal ameaca : Bool) (meses : Nat) : Bool :=
  recusaAlineaD && avaliacaoPessoal && ameaca && decide (meses ≤ 60)

/-! ## Art. 38 — refusal of entry -/

structure RecusaEntrada where
  ouvido : Bool
  comunicadaRepresentacao : Bool
  linguaCompreensivel : Bool
  comFundamentos : Bool
  indicaImpugnacaoEPrazo : Bool
  transportadoraNotificada : Bool

/-- Source: Lei 23/2007 [corpo] art. 38 n.ºs 1 to 3 (vigor 2025-02-14). Formalities of a refusal of entry: prior hearing; immediate report
to the diplomatic or consular representation; notification in a language the person presumably understands, with the grounds, the right to go to court and the time limit; notification of the carrier. -/
def recusaRegular (r : RecusaEntrada) : Bool :=
  r.ouvido && r.comunicadaRepresentacao && r.linguaCompreensivel && r.comFundamentos &&
  r.indicaImpugnacaoEPrazo && r.transportadoraNotificada

/-- Source: Lei 23/2007 [corpo] art. 38 n.º 4 (vigor 2025-02-14). The judge must be told, so as to decide on keeping the person in a
temporary installation centre or equivalent space, when re-embarkation is not possible within 48 hours of the refusal.
`reembarque`: first hour at which it is possible, if any. -/
def conhecimentoAoJuiz (recusa : Nat) (reembarque : Option Nat) : Bool :=
  match reembarque with
  | some h => decide (recusa + 48 < h)
  | none => true

/-! ## Art. 40-D — border return procedure -/

/-- Source: Lei 23/2007 [corpo] art. 40-D n.ºs 1 and 2 (vigor 2026-09-11). Longest stay at the designated place, in days: 12 weeks,
extended in a crisis (Regulation (EU) 2024/1359) by the weeks granted, at most six. -/
def maxFronteira (crise : Bool) (semanasProrrogacao : Nat) : Nat :=
  7 * (12 + if crise then min semanasProrrogacao 6 else 0)

/-- Source: Lei 23/2007 [corpo] art. 40-D n.ºs 1 and 2 (vigor 2026-09-11). Last day of the stay, counted from the day on which the
right to remain ceases after the decision not to accept the request for international protection. -/
def fimFronteira (cessaDireito : Nat) (crise : Bool) (semanasProrrogacao : Nat) : Nat :=
  cessaDireito + maxFronteira crise semanasProrrogacao

/-- Source: Lei 23/2007 [corpo] art. 40-D n.º 4 (vigor 2026-09-11). On day `hoje` the person is authorised to enter Portugal, chapter
VIII applies and the border procedure ends: the return decision was not carried out within the maximum period. -/
def entradaAutorizada (cessaDireito : Nat) (crise : Bool) (semanasProrrogacao : Nat) (executada : Option Nat)
    (hoje : Nat) : Bool :=
  decide (fimFronteira cessaDireito crise semanasProrrogacao < hoje) &&
  !(match executada with
    | some d => decide (d ≤ fimFronteira cessaDireito crise semanasProrrogacao)
    | none => false)

/-- The limit on detention from which the border stay is deducted. -/
inductive Limite
  /-- Art. 146 n.º 3, before the removal decision; `prorrogado`: extended by an equal period. -/
  | art146 (prorrogado : Bool)
  /-- Art. 160 n.º 3 a), until the decision is carried out. -/
  | art160

/-- Days of each limit: 180, or 360 with the extension of art. 146 n.º 3. -/
def Limite.dias : Limite → Nat
  | .art146 false => 180
  | .art146 true => Law.Estrangeiros.detentionPre
  | .art160 => Law.Estrangeiros.detentionPost

/-- Source: Lei 23/2007 [corpo] art. 40-D n.º 5 (vigor 2026-09-11). Days of detention still available after the border procedure: the time
already spent counts towards the limit of art. 146 n.º 3 or of art. 160 n.º 3 a). -/
def saldoDetencao (l : Limite) (decorridos : Nat) : Nat := l.dias - decorridos

/-- The border stay never uses up the detention limit: at least 96 days remain without a crisis and 54 with one. -/
theorem saldo_minimo (l : Limite) (crise : Bool) (sem decorridos : Nat) (h : decorridos ≤ maxFronteira crise sem) :
    (if crise then 54 else 96) ≤ saldoDetencao l decorridos := by
  have h1 : 180 ≤ l.dias := by
    cases l with
    | art146 p => cases p <;> decide
    | art160 => decide
  unfold saldoDetencao
  cases crise <;> simp [maxFronteira] at h ⊢ <;> omega

/-! ## Art. 40-I — screening -/

inductive LocalTriagem | fronteiraExterna | territorioNacional

/-- Source: Lei 23/2007 [corpo] art. 40-I n.º 3 (vigor 2026-09-11). Maximum length of screening: seven days at the external border,
three days inside Portugal. -/
def maxTriagem : LocalTriagem → Nat
  | .fronteiraExterna => 7
  | .territorioNacional => 3

/-- Source: Lei 23/2007 [corpo] art. 40-I n.º 3 (vigor 2026-09-11). Screening that started on day `inicio` is overdue on day `hoje`,
unless exceptional circumstances are duly justified. The text does not say what starts the period; `inicio` is a parameter. -/
def triagemExcedida (l : LocalTriagem) (inicio hoje : Nat) (excecionalJustificada : Bool) : Bool :=
  decide (inicio + maxTriagem l < hoje) && !excecionalJustificada

/-- Source: Lei 23/2007 [corpo] art. 40-I n.º 4 (vigor 2026-09-11). Duties of the person screened: stay at the disposal of the
authorities, state name, date of birth, sex and nationality, hand over supporting documents and information if available, and allow the taking of
biometric data. -/
def deveresTriagem (aDisposicao indicaIdentidade temDocumentos forneceDocumentos permiteBiometria : Bool) : Bool :=
  aDisposicao && indicaIdentidade && (!temDocumentos || forneceDocumentos) && permiteBiometria

/-- Source: Lei 23/2007 [corpo] art. 40-I n.º 6 (vigor 2026-09-11). The end of screening decides nothing on entry or stay; it fixes the next
procedure, which must be notified in writing with its effects and the means of appeal. -/
def conclusaoRegular (porEscrito indicaEfeitos indicaRecurso : Bool) : Bool :=
  porEscrito && indicaEfeitos && indicaRecurso

/-! ## Arts. 42 and 43 — passenger data -/

/-- The items of art. 42 n.º 2 a) to i). -/
inductive Dado
  | documentoViagem | nacionalidade | nomeCompleto | dataNascimento | pontoPassagem | codigoTransporte
  | horasPartidaChegada | totalPassageiros | embarqueInicial
  deriving DecidableEq

def dados42 : List Dado :=
  [.documentoViagem, .nacionalidade, .nomeCompleto, .dataNascimento, .pontoPassagem, .codigoTransporte,
   .horasPartidaChegada, .totalPassageiros, .embarqueInicial]

/-- Source: Lei 23/2007 [corpo] art. 42 n.ºs 1 and 2 (vigor 2023-10-29). An air carrier asked by the PSP has complied: all the items on
the passengers it brings to a border post of entry were transmitted by the end of check-in. Without a request there is no
duty. Failure is punished by art. 196. -/
def transmissaoCumprida (pedidoPSP : Bool) (transmitidos : List Dado) (transmissao : Option Nat) (fimRegisto : Nat) :
    Bool :=
  !pedidoPSP ||
  (dados42.all (fun d => transmitidos.contains d) &&
   (match transmissao with
    | some t => decide (t ≤ fimRegisto)
    | none => false))

inductive Movimento | chegada | saida

/-- Source: Lei 23/2007 [corpo] art. 42 n.º 4 (vigor 2023-10-29). Latest hour at which shipowners, shipping agents and masters of
fishing vessels in international waters give the GNR the list of crew and passengers and report stowaways: 48 hours before arrival at, and two hours
before departure from, a Portuguese port. `h` + result = hour of the movement. -/
def antecedencia42 : Movimento → Nat
  | .chegada => 48
  | .saida => 2

/-- Source: Lei 23/2007 [corpo] art. 42 n.º 4 (vigor 2023-10-29). The duty is met: a list without erasures, amendments or alterations
given in time, and any stowaways on board reported in time. -/
def listaCumprida (m : Movimento) (movimento : Nat) (lista : Option Nat) (semRasuras haClandestinos : Bool)
    (comunicacaoClandestinos : Option Nat) : Bool :=
  (match lista with
   | some h => decide (h + antecedencia42 m ≤ movimento)
   | none => false) && semRasuras &&
  (!haClandestinos ||
   (match comunicacaoClandestinos with
    | some h => decide (h + antecedencia42 m ≤ movimento)
    | none => false))

/-- On a voyage of less than 48 hours the list for arrival has to be given before the ship leaves the previous port. -/
theorem viagem_curta (partida chegada h : Nat) (hv : chegada < partida + 48) (r : Bool) (cl : Option Nat) (b : Bool)
    (hl : listaCumprida .chegada chegada (some h) r b cl = true) : h < partida := by
  simp [listaCumprida, antecedencia42] at hl
  omega

/-- Source: Lei 23/2007 [corpo] art. 43 n.º 1 (vigor 2023-10-29). Admissible means of transmission to the security force and the UCFE:
electronic, or another appropriate means in case of breakdown. -/
def meioAdmissivel (eletronico avaria meioApropriado : Bool) : Bool := eletronico || (avaria && meioApropriado)

/-- Source: Lei 23/2007 [corpo] art. 43 n.º 3 (vigor 2023-10-29). Erasure by the authority at hour `h` is lawful: after the passengers
enter and within 24 hours of the transmission. Data needed for the legal functions of the external border control
authorities, under the data protection law, are excepted from that term (`necessarios`). -/
def apagamentoAutoridade (transmissao entrada h : Nat) (necessarios : Bool) : Bool :=
  decide (entrada ≤ h) && (necessarios || decide (h ≤ transmissao + 24))

/-- No hour satisfies n.º 3 exactly when the passengers enter more than 24 hours after the transmission and the data are
not covered by the exception. -/
theorem art43_janela_vazia_iff (transmissao entrada : Nat) (nec : Bool) :
    (∀ h, apagamentoAutoridade transmissao entrada h nec = false) ↔ nec = false ∧ transmissao + 24 < entrada := by
  constructor
  · intro h
    have := h entrada
    cases nec <;> simp [apagamentoAutoridade] at this ⊢
    exact this
  · rintro ⟨rfl, h⟩ x
    simp [apagamentoAutoridade]
    omega

/-- Source: Lei 23/2007 [corpo] art. 43 n.º 4 (vigor 2023-10-29). The carrier has deleted the personal data it collected and
transmitted within 24 hours of the arrival of the means of transport. -/
def eliminacaoTransportadora (chegada : Nat) (eliminacao : Option Nat) : Bool :=
  match eliminacao with
  | some h => decide (h ≤ chegada + 24)
  | none => false

end Law.Acts.Lei_23_2007.P001
