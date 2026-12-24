import Law.Common

/-!
# Segurança privada (Lei 34/2013): fees, criminal and contraordenação sanctions, liability for labour debts, transitional rules

## Articles formalized
54 (fees and who receives them), 57 (illegal exercise: criminal frames), 59 (contraordenações: gravity table of the breached
provisions, coima frames, legal persons and individuals, organ acting for the entity, economic benefit, halving), 60 (accessory
sanctions and crime/contraordenação concurrence), 60-B (joint liability of the client, caução, retention), 61 (competence,
distribution of the coimas, caução answers for the coima), 61-A (livro de reclamações: competence
and distribution, by reference to art. 61), 64 (transitional equivalences and validities), 65 and
66 (deadlines of the Government), 68 (production of effects, deadlines), 69 (entry into force).

## Modelling choices and readings
* Money is in cents. Shares of revenue are in milli-percent and applied exactly (`Law.scaled`, units of 10^-5 cent); the statute does not
  say how to round, so no rounding is done. Prison terms are in months, multa in days (as in the statute).
* 54: "constitui receita do Estado, revertendo 50 % para a PSP" is read as: 50 % of the fee goes to the PSP and the remaining 50 %
  stays with the State. The amounts of the fees come from a portaria (n.º 3) and are inputs.
* 57: "se pena mais grave lhe não couber" is the input `maisGrave`. It is written in n.º 1 and n.º 2; n.º 3 and n.º 4 apply "a pena
  prevista no número anterior" / "a pena prevista no n.º 2" and are read as carrying that clause. n.º 5 and n.º 6 do not have it
  (`subsidiariedade_so_n1_n2_n3_n4`). Where the statute gives no minimum (all but n.º 1 prison) the minimum is 0, and where it says only
  "ou com pena de multa" (n.º 6, 7) the cap in days is not stated and is `none`. The n.º 4 knowledge ("sabendo") covers the three facts as one input.
* 59: the table `tabela` lists the provisions that the paragraphs 1 to 3 declare to be breached by contraordenação of each gravity,
  one row per provision cited, expanded to alíneas. Items that describe the conduct and cite the
  article broken are rows of that article: n.º 1 a) arts. 5 and 5-A, d) art. 18, e) art. 19
  n.º 1 to 5 (the conditions of a revista; n.º 6 has its own items, n.º 7 is left to the residual),
  g) art. 19-A; n.º 2 a) art. 4-A, l) art. 33, m) art. 34 n.º 4 (the means it bars). Items citing
  no article (n.º 1 h), o), s); n.º 2 f), h), p)) are left out. The residual leve of n.º 3 d)
  is the input `residual`. n.º 7: "pode elevar-se" is the input `eleva`; the Regime Geral (DL 433/82 art. 18 n.º 2) caps the raise at
  one third of the legal maximum, and this statute does not; the module follows this statute alone. n.º 9 halves minimum and maximum
  (exact: all frames are even in cents, `reducao_exata`). The order of n.º 7 and n.º 9 when both apply is not given; they are separate
  functions. n.º 8 (tentativa e negligência puníveis) is not a computation and is not encoded.
* 60 n.º 1: the three suspensions of at most "dois anos" are 24 months. n.º 2 is encoded as: a fact that is also a crime is punished
  by the crime, and the accessory sanctions of the contraordenação remain available.
* 60-B n.º 4: "Nos casos em que não se verifique a prestação de caução" is read literally (also when no caução was due, i.e. price at
  most 200 000 €), `retencaoPermitida`; the strict reading (only when it was due) is `retencaoPermitidaEstrita`; they differ exactly
  for contracts at most 200 000 € (`leituras_60B_diferem`). "Até 5 %" and "até 10 %" are checked without rounding (x * 100 <= y * 5).
* 61 n.º 5: "responde por esta a caução" is read as: at most the amount of the caução can be taken for the coima.
* 69: "30 dias após a data da sua publicação" is publication date plus 30 days (day of publication not counted). Publication: 2013-05-16.
* 64 and 68: months are added keeping the day (`maisMeses`), and a term "no prazo de" ends on that date inclusive. "Um ano a contar" in 64 n.º 10 is
  read as ending on the anniversary date inclusive. The old alvarás/licenças are identified by the alínea of art. 2 n.º 1 of DL 35/2004.
* 68 n.º 4 and 5: renewal date is "dia e mês da data da sua emissão" in 2013 (n.º 4: the title reaches five years or more in 2013,
  i.e. emitted in 2008 or before) or in the year it completes five years (n.º 5: emitted later).
* 59 n.º 1 f) and n.º 2 e) both cite art. 19 n.º 6, which binds "a entidade responsável pela gestão
  do espaço ou do evento"; f) names only "o promotor do evento". For the promoter both apply, and
  the text does not say which prevails. `gravidade19n6` is a reading, not a rule of the article: f)
  is the special rule, so muito grave for the promoter and grave for the manager of a space. The
  overlap (`gravidade_19_n6`) is reading-dependent, resolved by specialty, and not listed below.
* 68 n.º 6: before 1 January 2015 the training is not required; an equivalence that the PSP
  recognised "até à referida data" (read inclusive) stands in for it afterwards.

## Findings
* 59 n.º 3 a) lists "o n.º 2 do artigo 37.º" as leve, but n.º 1 q) already makes alínea b) of that paragraph muito grave and n.º 2 n)
  makes alíneas a), c) to g) grave: every alínea of art. 37 n.º 2 has two gravities (`gravidade_37_n2`), so n.º 3 a) either
  contradicts those lists or has no case of its own. Depends on reading n.º 3 a) as the whole n.º 2, as written.
* 68 n.º 4: for a title emitted in 2008 or before on a day and month earlier than 15 June, "até ao dia e mês da data da sua emissão" in
  2013 is a date before the law entered into force (`prazo_68n4_antes_da_vigencia`). Depends on reading the deadline as a hard date.

## Left out
54 n.º 3 amounts, competence details of the entities of art. 55 (input), 61 n.º 6 (register),
61-A n.º 1 (the Direção Nacional da PSP as the market-control entity that receives and handles the
complaints about private security), 59 n.º 8, the content of art. 5,
the articles cited by 59 as breached (their duties), 64 n.º 1 and 2 effects on the type of title beyond the letter, and revoked paragraphs.
-/

namespace Law.Acts.Lei_34_2013.P002

open Law (Cents Rate Date)

/-! ## Art. 54: fees -/

/-- Acts of n.º 1 (alvará, licence, authorisation and their annotations). -/
inductive Ato1
  | alvara | licenca | autorizacao | averbamento
  deriving DecidableEq, Repr

/-- Acts of n.º 2 a) to k). -/
inductive Ato2
  | cartaoProfissional | examesAuditoriasProvas | cursosDiretorCoordenador | acreditacaoCoordenadorFormador
  | revistasPessoais | reinspecao | pareceres | avaliacaoRiscoATM | registoVideovigilancia
  | registoPrevioAverbamento | falsoAlarme
  deriving DecidableEq, Repr

/-- Split of one fee, in units of 10^-5 cent. -/
structure Receita where
  estado : Int
  psp : Int
  forca : Int
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 54 n.º 1 (vigor 2019-09-06). A fee of n.º 1 is State revenue and 50 % of it reverts to the PSP. -/
def receitaN1 (taxa : Cents) : Receita :=
  ⟨Law.scaled taxa 50000, Law.scaled taxa 50000, 0⟩

/-- Source: Lei 34/2013 [decreto] art. 54 n.º 2 (vigor 2019-09-06). A fee of n.º 2 is entirely revenue of the competent security force. -/
def receitaN2 (taxa : Cents) : Receita :=
  ⟨0, 0, Law.scaled taxa 100000⟩

/-- Source: Lei 34/2013 [decreto] art. 54 n.º 1 (vigor 2019-09-06). Every act of n.º 1 uses the n.º 1 split. -/
def receitaAto1 (_ : Ato1) (taxa : Cents) : Receita := receitaN1 taxa

/-- Source: Lei 34/2013 [decreto] art. 54 n.º 2 (vigor 2019-09-06). Every act of n.º 2 a) to k) uses the n.º 2 split. -/
def receitaAto2 (_ : Ato2) (taxa : Cents) : Receita := receitaN2 taxa

/-- Total of a split. -/
def Receita.total (r : Receita) : Int := r.estado + r.psp + r.forca

/-- The PSP's part is part of the State's revenue in n.º 1 and the whole fee is accounted for: nothing is lost or created. -/
theorem receitaN1_soma (t : Cents) : (receitaN1 t).estado + (receitaN1 t).psp = Law.scaled t 100000 := by
  simp [receitaN1, Law.scaled]; omega

theorem receitaN2_soma (t : Cents) : (receitaN2 t).forca = Law.scaled t 100000 := by
  simp [receitaN2]

/-- The total of a n.º 1 split is the whole fee, the PSP's 50 % included. -/
theorem receitaN1_total (t : Cents) : (receitaN1 t).total = Law.scaled t 100000 := by
  simp [receitaN1, Receita.total, Law.scaled]
  omega

/-! ## Art. 57: criminal penalties -/

/-- A penalty frame: prison in months (min, max) or a fine in days; `multaMax = none` when the text gives no cap. -/
structure Pena where
  prisaoMin : Nat
  prisaoMax : Nat
  multaMax : Option Nat
  deriving DecidableEq, Repr

/-- Facts for art. 57. -/
structure Facto57 where
  /-- exerce a atividade sem alvará -/
  semAlvara : Bool
  /-- adota medidas de autoproteção do art. 3 n.º 1 a), b), d) ou e) sem licença -/
  autoprotecaoSemLicenca : Bool
  /-- exerce funções de segurança privado -/
  exerceFuncoes : Bool
  semCartao : Bool
  semVinculoLaboral : Bool
  suspenso : Bool
  /-- utiliza os serviços de quem as presta -/
  utilizaServicos : Bool
  /-- sabe que os serviços são sem alvará, ou por quem não tem cartão ou está suspenso -/
  sabe : Bool
  servicosSemAlvara : Bool
  servicosSemCartaoOuSuspenso : Bool
  /-- pratica atos do art. 5 n.º 1 -/
  atosArt5n1 : Bool
  /-- pratica atos da alínea a) do n.º 4 do art. 5 -/
  atosArt5n4a : Bool
  /-- realiza revistas intrusivas em violação do art. 19 -/
  revistaIntrusivaIlegal : Bool
  /-- "se pena mais grave lhe não couber por força de outra disposição legal" -/
  maisGrave : Bool

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 1 (vigor 2019-09-06). Prison 1 to 5 years or multa up to 600 days, for exercising without alvará or self-protection without licence, unless a graver penalty applies. -/
def penaN1 (f : Facto57) : Option Pena :=
  if (f.semAlvara || f.autoprotecaoSemLicenca) && !f.maisGrave then some ⟨12, 60, some 600⟩ else none

/-- The penalty «até 4 anos ou com pena de multa até 480 dias». -/
def pena4 : Pena := ⟨0, 48, some 480⟩

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 2 (vigor 2019-09-06). Prison up to 4 years or multa up to 480 days for performing security functions without professional card, unless a graver penalty applies. -/
def penaN2 (f : Facto57) : Option Pena :=
  if f.exerceFuncoes && f.semCartao && !f.maisGrave then some pena4 else none

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 3 (vigor 2019-09-06). The n.º 2 penalty also applies to performing functions without employment link to an entitled entity, or while suspended. -/
def penaN3 (f : Facto57) : Option Pena :=
  if f.exerceFuncoes && (f.semVinculoLaboral || f.suspenso) && !f.maisGrave then some pena4 else none

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 4 (vigor 2019-09-06). The n.º 2 penalty applies to whoever uses such services knowing the lack of alvará, card or the suspension. -/
def penaN4 (f : Facto57) : Option Pena :=
  if f.utilizaServicos && f.sabe && (f.servicosSemAlvara || f.servicosSemCartaoOuSuspenso) && !f.maisGrave then some pena4 else none

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 5 (vigor 2019-09-06). Prison up to 4 years or multa up to 480 days for the acts of art. 5 n.º 1; no clause about a graver penalty. -/
def penaN5 (f : Facto57) : Option Pena :=
  if f.atosArt5n1 then some pena4 else none

/-- The penalty "até 3 anos ou com pena de multa" (no cap in days stated). -/
def pena3 : Pena := ⟨0, 36, none⟩

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 6 (vigor 2019-09-06). Prison up to 3 years or multa (no cap stated) for the acts of art. 5 n.º 4 a). -/
def penaN6 (f : Facto57) : Option Pena :=
  if f.atosArt5n4a then some pena3 else none

/-- Source: Lei 34/2013 [decreto] art. 57 n.º 7 (vigor 2019-09-06). The n.º 6 penalty applies to intrusive searches in breach of art. 19. -/
def penaN7 (f : Facto57) : Option Pena :=
  if f.revistaIntrusivaIlegal then some pena3 else none

/-- All penalties of art. 57 that apply, with the paragraph that gives each. -/
def penas (f : Facto57) : List (Nat × Pena) :=
  [(1, penaN1 f), (2, penaN2 f), (3, penaN3 f), (4, penaN4 f), (5, penaN5 f), (6, penaN6 f), (7, penaN7 f)].filterMap
    fun (n, p) => p.map fun q => (n, q)

/-- A graver penalty elsewhere switches off n.º 1 to 4 but not n.º 5, 6, 7: the "pena mais grave" clause is in the first two
paragraphs only (and inherited by the two that point to n.º 2). -/
theorem subsidiariedade_so_n1_n2_n3_n4 (f : Facto57) (h : f.maisGrave = true) :
    penaN1 f = none ∧ penaN2 f = none ∧ penaN3 f = none ∧ penaN4 f = none ∧
    (f.atosArt5n1 = true → penaN5 f ≠ none) ∧ (f.atosArt5n4a = true → penaN6 f ≠ none) := by
  simp [penaN1, penaN2, penaN3, penaN4, penaN5, penaN6, h]

/-- The frames are ordered: n.º 1 (5 years, 600 days) is above n.º 2 (4 years, 480 days) which is above n.º 6 (3 years). -/
theorem molduras_ordenadas :
    (36 < pena4.prisaoMax ∧ pena4.prisaoMax < 60) ∧ (pena4.multaMax = some 480) ∧ (pena3.multaMax = none) := by
  decide

/-! ## Art. 59: contraordenações -/

inductive Gravidade
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Pessoa
  | coletiva | singular
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Euros to a frame in cents. -/
def eur (a b : Int) : Coima := ⟨a * 100, b * 100⟩

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 4 (vigor 2019-09-06). Frames for legal persons: leve 1 500 to 7 500, grave 7 500 to 37 500, muito grave 15 000 to 44 500 euro. -/
def coimaColetiva : Gravidade → Coima
  | .leve => eur 1500 7500
  | .grave => eur 7500 37500
  | .muitoGrave => eur 15000 44500

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 5 (vigor 2019-09-06). Frames for individuals: leve 150 to 750, grave 300 to 1 500, muito grave 600 to 3 000 euro. -/
def coimaSingular : Gravidade → Coima
  | .leve => eur 150 750
  | .grave => eur 300 1500
  | .muitoGrave => eur 600 3000

/-- The frame by kind of person and gravity (n.º 4 and 5). -/
def coima : Pessoa → Gravidade → Coima
  | .coletiva => coimaColetiva
  | .singular => coimaSingular

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 9 (vigor 2019-09-06). Minimum and maximum are halved (cumplicidade, tentativa, atenuação especial). -/
def reduzida (c : Coima) : Coima := ⟨c.min / 2, c.max / 2⟩

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 9 (vigor 2019-09-06). The frame, halved when there is cumplicidade, tentativa or atenuação especial. -/
def enquadramento (p : Pessoa) (g : Gravidade) (cumplicidade tentativa atenuacaoEspecial : Bool) : Coima :=
  if cumplicidade || tentativa || atenuacaoEspecial then reduzida (coima p g) else coima p g

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 7 (vigor 2019-09-06). The maximum can be raised up to a calculable economic benefit above it, if there is no other way to remove it. -/
def maximoElevado (c : Coima) (beneficio : Option Cents) (semOutrosMeios eleva : Bool) : Cents :=
  match beneficio with
  | some b => if b > c.max && semOutrosMeios && eleva then b else c.max
  | none => c.max

/-- Who answers when an organ acts: the represented entity gets the frame of a legal person; the agent keeps his own (individual) one. -/
structure Responsaveis where
  representado : Option Coima
  agente : Option Coima
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 6 (vigor 2019-09-06). If the organ acted in its functions and in the interest of the represented, that entity gets the corresponding coima, without prejudice to the agent's own liability. -/
def responsaveis (g : Gravidade) (orgaoNoExercicioEInteresse : Bool) : Responsaveis :=
  ⟨if orgaoNoExercicioEInteresse then some (coimaColetiva g) else none, some (coimaSingular g)⟩

/-- A reference to a provision: article, paragraph number (0 = whole article), alínea ("" = whole paragraph). -/
structure Prov where
  art : String
  n : Nat
  al : String
  deriving DecidableEq, Repr

def p (art : String) (n : Nat := 0) (al : String := "") : Prov := ⟨art, n, al⟩

/-- A table row covers a provision if it names the article, and the paragraph and alínea when it gives them. -/
def covers (e p : Prov) : Bool :=
  e.art == p.art && (e.n == 0 || (e.n == p.n && (e.al == "" || e.al == p.al)))

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 1 (vigor 2019-09-06). Provisions whose breach is
muito grave (alíneas a, c to g, i to n, p to r; e) as the conditions of art. 19 n.º 1 to 5). -/
def muitoGraves : List Prov :=
  [p "5", p "5-A", p "5" 3, p "18", p "19" 1, p "19" 2, p "19" 3, p "19" 4, p "19" 5, p "19" 6,
   p "19-A", p "21", p "22", p "22" 1, p "25" 3, p "28" 1, p "28" 2, p "32", p "31" 1, p "31" 2,
   p "31" 8, p "35", p "36" 2, p "37" 1 "b", p "37" 2 "b", p "37" 4, p "38" 1, p "38" 2, p "38" 3,
   p "38" 4]

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 2 (vigor 2019-09-06). Provisions whose breach is
grave (alíneas a to e, g, i to o; m) as the means barred by art. 34 n.º 4). -/
def graves : List Prov :=
  [p "4-A", p "7" 1, p "8" 1 "e", p "8", p "9", p "10", p "11" 3, p "19" 6, p "27" 4,
   p "29" 1 "b", p "29" 3, p "30", p "31" 4, p "31" 5, p "31" 6, p "31" 9, p "33", p "34" 4,
   p "37" 1 "a", p "37" 1 "c", p "37" 1 "d", p "37" 1 "e", p "37" 1 "f", p "37" 1 "g",
   p "37" 2 "a", p "37" 2 "c", p "37" 2 "d", p "37" 2 "e", p "37" 2 "f", p "37" 2 "g", p "37" 5,
   p "38" 2, p "38" 3, p "38" 5]

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 3 (vigor 2019-09-06). Provisions whose breach is leve (alíneas a to c). -/
def leves : List Prov :=
  [p "25" 4, p "37" 2, p "25" 5, p "37" 3, p "38" 1, p "38" 2]

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 1 a n.º 3 (vigor 2019-09-06). The gravities the statute gives to the breach of a provision (a provision may be listed in more than one class). -/
def gravidades (q : Prov) : List Gravidade :=
  (if muitoGraves.any (covers · q) then [Gravidade.muitoGrave] else []) ++
  (if graves.any (covers · q) then [Gravidade.grave] else []) ++
  (if leves.any (covers · q) then [Gravidade.leve] else [])

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 3 d) (vigor 2019-09-06). A breach of an obligation of the law or regulation that is not in the lists above is leve. -/
def gravidadeFinal (q : Prov) (residual : Bool) : List Gravidade :=
  match gravidades q with
  | [] => if residual then [Gravidade.leve] else []
  | l => l

/-- Art. 19 n.º 6 is cited as muito grave (n.º 1 f) and as grave (n.º 2 e); `gravidade19n6`
splits the two by who breaches it. -/
theorem gravidade_19_n6 : gravidades (p "19" 6) = [Gravidade.muitoGrave, Gravidade.grave] := by decide

/-- Source: Lei 34/2013 [decreto] art. 59 n.º 1 f) e n.º 2 e) (vigor 2019-09-06). Art. 19 n.º 6
binds "a entidade responsável pela gestão do espaço ou do evento"; n.º 1 f) names only "o promotor
do evento" and, as the special rule, prevails for him; n.º 2 e) keeps the manager of a space. -/
def gravidade19n6 (promotorDoEvento : Bool) : Gravidade :=
  if promotorDoEvento then .muitoGrave else .grave

/-- The split picks, for each subject, one of the gravities that the lists give. -/
theorem gravidade19n6_na_tabela (promotorDoEvento : Bool) :
    gravidade19n6 promotorDoEvento ∈ gravidades (p "19" 6) := by
  cases promotorDoEvento <;> decide

/-- Breaches that n.º 1 a), d), e), g) and n.º 2 l), m) describe by conduct and the article broken
are no longer left to the residual leve of n.º 3 d). -/
theorem gravidade_condutas_citadas :
    gravidadeFinal (p "33" 4) true = [.grave] ∧ gravidadeFinal (p "34" 4) true = [.grave] ∧
    gravidadeFinal (p "5-A" 2 "b") true = [.muitoGrave] ∧
    gravidadeFinal (p "5" 4 "a") true = [.muitoGrave] ∧
    gravidadeFinal (p "18" 1) true = [.muitoGrave] ∧
    gravidadeFinal (p "19" 5) true = [.muitoGrave] ∧
    gravidadeFinal (p "19-A" 1) true = [.muitoGrave] := by
  decide

/-- FINDING: every alínea of art. 37 n.º 2 is leve (n.º 3 a) and also grave or muito grave. -/
theorem gravidade_37_n2 :
    gravidades (p "37" 2 "a") = [.grave, .leve] ∧ gravidades (p "37" 2 "b") = [.muitoGrave, .leve] ∧
    gravidades (p "37" 2 "c") = [.grave, .leve] ∧ gravidades (p "37" 2 "d") = [.grave, .leve] ∧
    gravidades (p "37" 2 "e") = [.grave, .leve] ∧ gravidades (p "37" 2 "f") = [.grave, .leve] ∧
    gravidades (p "37" 2 "g") = [.grave, .leve] := by decide

/-- The reading-dependent overlap on art. 38 n.º 2 and 3 ("não existência" in n.º 1 r), "incumprimento" in n.º 2 o)). -/
theorem gravidade_38_n2_n3 :
    gravidades (p "38" 2) = [.muitoGrave, .grave, .leve] ∧ gravidades (p "38" 3) = [.muitoGrave, .grave] := by decide

/-- Sanity: art. 37 n.º 1 is split between grave (alíneas a, c to g) and muito grave (alínea b) without overlap. -/
theorem gravidade_37_n1_sem_sobreposicao :
    gravidades (p "37" 1 "a") = [.grave] ∧ gravidades (p "37" 1 "b") = [.muitoGrave] ∧ gravidades (p "37" 1 "c") = [.grave] := by
  decide

/-- Frames grow with gravity, for both kinds of person, in minimum and in maximum. -/
theorem molduras_monotonas (ps : Pessoa) :
    (coima ps .leve).min ≤ (coima ps .grave).min ∧ (coima ps .grave).min ≤ (coima ps .muitoGrave).min ∧
    (coima ps .leve).max ≤ (coima ps .grave).max ∧ (coima ps .grave).max ≤ (coima ps .muitoGrave).max := by
  cases ps <;> decide

/-- The frames overlap: a grave coima of a legal person can exceed the minimum of a muito grave one (20 000 euro is in both). -/
theorem molduras_sobrepoem : 2000000 ∈ [(coimaColetiva .grave).min, 2000000] ∧
    (coimaColetiva .muitoGrave).min ≤ 2000000 ∧ 2000000 ≤ (coimaColetiva .grave).max := by
  decide

/-- Halving loses no cent: every bound of every frame is even, so `reduzida` is exact. -/
theorem reducao_exata (ps : Pessoa) (g : Gravidade) :
    (coima ps g).min % 2 = 0 ∧ (coima ps g).max % 2 = 0 := by
  cases ps <;> cases g <;> decide

/-- Halved frames stay ordered (min <= max). -/
theorem reduzida_bem_formada (ps : Pessoa) (g : Gravidade) :
    (reduzida (coima ps g)).min ≤ (reduzida (coima ps g)).max := by
  cases ps <;> cases g <;> decide

/-- Raising the maximum never lowers it. -/
theorem maximo_elevado_ge (c : Coima) (b : Option Cents) (s e : Bool) : c.max ≤ maximoElevado c b s e := by
  unfold maximoElevado
  cases b with
  | none => exact Int.le_refl _
  | some b =>
    simp only []
    split
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      exact Int.le_of_lt h.1.1
    · exact Int.le_refl _

/-! ## Art. 60: accessory sanctions -/

inductive SancaoAcessoria
  | perdaObjetos | encerramento | suspensaoTitulo | interdicao | publicidade
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 60 n.º 1 (vigor 1900-01-01). Encerramento, suspensão of the title and interdição last at most two years (24 months); perda and publicidade have no duration. -/
def sancaoValida (s : SancaoAcessoria) (meses : Nat) : Bool :=
  match s with
  | .encerramento | .suspensaoTitulo | .interdicao => meses ≤ 24
  | .perdaObjetos | .publicidade => true

/-- Source: Lei 34/2013 [decreto] art. 60 n.º 2 (vigor 1900-01-01). What is applied when the same fact is a crime and a contraordenação: the crime only (no coima), with the accessory sanctions of the contraordenação still available. -/
structure Punicao where
  coima : Bool
  crime : Bool
  sancoesDaContraordenacao : Bool
  deriving DecidableEq, Repr

def concurso (crime contraordenacao : Bool) : Punicao :=
  if crime && contraordenacao then ⟨false, true, true⟩ else ⟨contraordenacao, crime, contraordenacao⟩

/-- Source: Lei 34/2013 [decreto] art. 60 n.º 3 (vigor 1900-01-01). The accessory sanctions of the article also apply to the crimes of arts. 57 and 58. -/
def sancoesAplicaveisACrime (artigoDoCrime : Nat) : Bool := artigoDoCrime == 57 || artigoDoCrime == 58

theorem concurso_so_crime : (concurso true true).coima = false ∧ (concurso true true).sancoesDaContraordenacao = true := by decide

/-! ## Art. 60-B: client's liability, caução, retention -/

/-- The kinds of debt of n.º 1. -/
inductive Divida
  | pagamentoTrabalhador | contribuicaoFiscalOuSS | outra
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 60-B n.º 1 (vigor 2019-09-06). The client is jointly liable with the contractor for payments to the workers who perform the service and for their tax and social-security contributions. -/
def clienteResponde (d : Divida) (trabalhadorExecutaOServico : Bool) : Bool :=
  trabalhadorExecutaOServico && (d == .pagamentoTrabalhador || d == .contribuicaoFiscalOuSS)

/-- Source: Lei 34/2013 [decreto] art. 60-B n.º 2 (vigor 2019-09-06). The contractor must give a caução to the client when the contract price is above 200 000 euro. -/
def caucaoDevida (preco : Cents) : Bool := preco > 20000000

/-- Source: Lei 34/2013 [decreto] art. 60-B n.º 3 (vigor 2019-09-06). The caução is at most 5 % of the contract price. -/
def caucaoValida (preco caucao : Cents) : Bool := caucao * 100 ≤ preco * 5

/-- Source: Lei 34/2013 [decreto] art. 60-B n.º 4 (vigor 2019-09-06). Without caução, the client may retain up to 10 % of the payments, if the contract provides it (literal reading: whether or not a caução was due). -/
def retencaoPermitida (caucaoPrestada previstaNoContrato : Bool) (pagamento retido : Cents) : Bool :=
  !caucaoPrestada && previstaNoContrato && retido * 100 ≤ pagamento * 10

/-- Source: Lei 34/2013 [decreto] art. 60-B n.º 4 (vigor 2019-09-06). Strict reading: retention only where a caução was due and not given. -/
def retencaoPermitidaEstrita (preco : Cents) (caucaoPrestada previstaNoContrato : Bool) (pagamento retido : Cents) : Bool :=
  caucaoDevida preco && retencaoPermitida caucaoPrestada previstaNoContrato pagamento retido

/-- The two readings of n.º 4 differ exactly when no caução was due (price at most 200 000 euro) and the literal reading allows the retention. -/
theorem leituras_60B_diferem (preco pagamento retido : Cents) (prev : Bool) :
    retencaoPermitida false prev pagamento retido ≠ retencaoPermitidaEstrita preco false prev pagamento retido ↔
      (caucaoDevida preco = false ∧ retencaoPermitida false prev pagamento retido = true) := by
  unfold retencaoPermitidaEstrita
  cases h : caucaoDevida preco <;> cases hr : retencaoPermitida false prev pagamento retido <;> simp

/-- If the whole price is paid in instalments, retention can reach 10 % of the price, twice the maximum caução of n.º 3. -/
theorem retencao_pode_dobrar_caucao (preco : Int) (h : 100 ≤ preco) :
    ∃ retido, retencaoPermitida false true preco retido = true ∧ caucaoValida preco retido = false := by
  refine ⟨preco / 10, ?_, ?_⟩
  · simp [retencaoPermitida]; change (preco / 10 * 100 : Int) ≤ preco * 10; omega
  · simp [caucaoValida]; omega

/-! ## Art. 61: competence, distribution, caução -/

inductive Entidade
  | gnr | psp | secretarioGeralMAI | outra
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 61 n.º 1 (vigor 2019-09-06). Whoever may draw up the auto: the entities of art. 55 (input). -/
def competenteAuto (daListaDoArt55 : Bool) : Bool := daListaDoArt55

/-- Source: Lei 34/2013 [decreto] art. 61 n.º 2 (vigor 2019-09-06). Instruction of the processes belongs to the GNR and the PSP. -/
def competenteInstrucao (e : Entidade) : Bool := e == .gnr || e == .psp

/-- Source: Lei 34/2013 [decreto] art. 61 n.º 3 (vigor 2019-09-06). Applying coimas and accessory sanctions belongs to the secretário-geral do MAI, who may delegate. -/
def competenteAplicacao (e : Entidade) (delegadoPeloSecretarioGeral : Bool) : Bool :=
  e == .secretarioGeralMAI || delegadoPeloSecretarioGeral

/-- Shares of a coima, in units of 10^-5 cent. -/
structure Distribuicao where
  estado : Int
  entidadeInstrutora : Int
  psp : Int
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 61 n.º 4 (vigor 2019-09-06). The proceeds of coimas go 60 % to the State, 25 % to the investigating entity, 15 % to the PSP. -/
def distribuicao (produto : Cents) : Distribuicao :=
  ⟨Law.scaled produto 60000, Law.scaled produto 25000, Law.scaled produto 15000⟩

/-- The three shares add up to the whole proceeds (60 + 25 + 15 = 100). -/
theorem distribuicao_soma (x : Cents) :
    (distribuicao x).estado + (distribuicao x).entidadeInstrutora + (distribuicao x).psp = Law.scaled x 100000 := by
  simp [distribuicao, Law.scaled]; omega

/-- Source: Lei 34/2013 [decreto] art. 61 n.º 5 (vigor 2019-09-06). In the enforcement of a coima the caução given answers for it: at most the smaller of the coima and the caução. -/
def cobravelDaCaucao (coima caucao : Cents) : Cents := min coima caucao

/-! ## Art. 61-A: livro de reclamações -/

/-- Source: Lei 34/2013 [decreto] art. 61-A n.º 2 (vigor 2019-09-06). A coima process raised
under DL 156/2005 art. 9 n.º 1 is instructed by the GNR or the PSP when it concerns private
security. For any other process `false` means that this law does not assign the competence, not that
the entity lacks it under DL 156/2005. -/
def competenteInstrucaoReclamacao (e : Entidade) (relacionadaSegurancaPrivada : Bool) : Bool :=
  relacionadaSegurancaPrivada && competenteInstrucao e

/-- Source: Lei 34/2013 [decreto] art. 61-A n.º 3 (vigor 2019-09-06). In those processes the
secretário-geral do MAI applies the coimas and accessory sanctions, and may delegate. For any other
process `false` means that this law does not assign the competence, not that the entity lacks it
under DL 156/2005. -/
def competenteAplicacaoReclamacao (e : Entidade)
    (relacionadaSegurancaPrivada delegadoPeloSecretarioGeral : Bool) : Bool :=
  relacionadaSegurancaPrivada && competenteAplicacao e delegadoPeloSecretarioGeral

/-- Source: Lei 34/2013 [decreto] art. 61-A n.º 4 (vigor 2019-09-06). The proceeds of those
coimas follow art. 61 n.º 4; other DL 156/2005 coimas are outside this law (`none`). -/
def distribuicaoReclamacao (produto : Cents) (relacionadaSegurancaPrivada : Bool) :
    Option Distribuicao :=
  if relacionadaSegurancaPrivada then some (distribuicao produto) else none

/-! ## Art. 69, 65, 66, 64, 68: entry into force and transitional rules -/

/-- Date of publication in Diário da República (série I, n.º 94/2013). -/
def publicacao : Date := ⟨2013, 5, 16⟩

/-- Source: Lei 34/2013 [decreto] art. 69 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def entradaEmVigor : Date := publicacao.addDays 30

/-- Add months keeping the day of the month. -/
def maisMeses (d : Date) (k : Nat) : Date :=
  let t := d.m - 1 + k
  ⟨d.y + t / 12, t % 12 + 1, d.d⟩

/-- Source: Lei 34/2013 [decreto] art. 65 (vigor 1900-01-01). The regulations are approved within 60 days of entry into force. -/
def prazoRegulamentacao : Date := entradaEmVigor.addDays 60

/-- Source: Lei 34/2013 [decreto] art. 66 (vigor 1900-01-01). The Government promotes the evaluation three years after entry into force. -/
def dataAvaliacao : Date := maisMeses entradaEmVigor 36

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Holders of valid alvarás, licences and authorisations adapt within six months of entry into force. -/
def prazoAdaptacaoTitulares : Date := maisMeses entradaEmVigor 6

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Entities obliged to adopt security measures (arts. 8 and 9) adapt within one year. -/
def prazoAdaptacaoObrigadas : Date := maisMeses entradaEmVigor 12

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 3 (vigor 1900-01-01). The schooling requirement of art. 22 n.º 3 and 4 applies from 1 January 2015. -/
def escolaridadeExigivel (d : Date) : Bool := decide (⟨2015, 1, 1⟩ ≤ d)

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 4 (vigor 1900-01-01). A title with five or more years in 2013 (issued 2008 or earlier) is renewed in 2013 by its issue day and month. -/
def prazoRenovacao2013 (emissao : Date) : Date := ⟨2013, emissao.m, emissao.d⟩

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 4 e n.º 5 (vigor 1900-01-01). Renewal deadline: n.º 4 for titles of five or more years in 2013, otherwise (n.º 5) the day and month of issue in the year it completes five years. -/
def prazoRenovacao (emissao : Date) : Date :=
  if emissao.y + 5 ≤ 2013 then prazoRenovacao2013 emissao else ⟨emissao.y + 5, emissao.m, emissao.d⟩

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 6 (vigor 1900-01-01). The training of art. 8 n.º 1
a) and 2 a) is not required before 1 January 2015; from then on, an equivalence for experience
that the PSP recognised "até à referida data" (inclusive) stands in for it. -/
def formacaoEspecificaSatisfeita (d : Date) (temFormacao : Bool)
    (equivalenciaReconhecidaEm : Option Date) : Bool :=
  decide (d < ⟨2015, 1, 1⟩) || temFormacao ||
    match equivalenciaReconhecidaEm with
    | some r => decide (r ≤ ⟨2015, 1, 1⟩)
    | none => false

/-- Before 2015 nothing is required; after, an equivalence recognised in 2014 still counts, and
one recognised after the date does not. -/
theorem formacao_especifica_equivalencia :
    formacaoEspecificaSatisfeita ⟨2014, 6, 1⟩ false none = true ∧
    formacaoEspecificaSatisfeita ⟨2016, 1, 1⟩ false (some ⟨2014, 6, 1⟩) = true ∧
    formacaoEspecificaSatisfeita ⟨2016, 1, 1⟩ false (some ⟨2015, 3, 1⟩) = false := by
  decide

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 7 (vigor 1900-01-01). The obligations of art. 8 n.º 3 and 4 are enforceable from 1 September 2014. -/
def obrigacoesArt8n3n4Exigiveis (d : Date) : Bool := decide (⟨2014, 9, 1⟩ ≤ d)

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 8 (vigor 1900-01-01). The training of art. 22 n.º 6 for the head of self-protection services is required from 1 January 2015. -/
def formacaoResponsavelAutoprotecaoExigivel (d : Date) : Bool := decide (⟨2015, 1, 1⟩ ≤ d)

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 9 (vigor 1900-01-01). The prior registration of art. 12 n.º 3 is required one year after the regulating portaria enters into force (date is an input). -/
def registoPrevioExigivelDesde (entradaDaPortaria : Date) : Date := maisMeses entradaDaPortaria 12

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 10 (vigor 1900-01-01). The accreditation of the course under Portaria 1142/2009 is valid for five years from the decision. -/
def acreditacaoValidaAte (decisao : Date) : Date := maisMeses decisao 60

/-- Classes of title; the old alínea a) to d) of art. 2 n.º 1 of DL 35/2004 becomes the same letter. -/
inductive Classe
  | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 1 e n.º 2 (vigor 1900-01-01). Old alvarás and licences are valid five years from issue and equated to the title of the same letter (alvará a) to d) = A to D; licença a) to d) = A to D). -/
def titulosAntigos (alinea : Classe) : Classe := alinea

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 1 e n.º 2 (vigor 1900-01-01). Validity of an old alvará or licence: five years from issue. -/
def validadeTituloAntigo (emissao : Date) : Date := maisMeses emissao 60

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Holders of titles under DL 231/98 may ask for renewal within six months of entry into force; the titles lapse after that. -/
def prazoRenovacaoDL231 : Date := maisMeses entradaEmVigor 6

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 3 (vigor 1900-01-01). A DL 231/98 title survives only if renewal is asked within the term. -/
def titulo231Subsiste (pedidoRenovacao : Option Date) : Bool :=
  match pedidoRenovacao with
  | some d => decide (d ≤ prazoRenovacaoDL231)
  | none => false

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 4 (vigor 1900-01-01). Training authorisations remain valid until the portaria of art. 25 n.º 3 enters into force (date given when it exists). -/
def autorizacaoFormacaoValida (d : Date) (entradaPortaria : Option Date) : Bool :=
  match entradaPortaria with
  | some e => decide (d < e)
  | none => true

/-- Categories of Portaria 1084/2009 (n.º 5 a) to h)). -/
inductive Categoria
  | vigilanteOuSeguranca | segurancaPorteiro | assistenteRecintoDesportivo | assistenteRecintosEspetaculos
  | vigilanteProtecaoAcompanhamento | vigilanteTransporteValores | vigilanteSegurancaAeroportuaria | vigilanteOperadorCentralAlarmes
  deriving DecidableEq, Repr

/-- Specialities of art. 17 n.º 3 used here. -/
inductive Especialidade
  | vigilante | segurancaPorteiro | assistenteRecintoDesportivo | assistenteRecintosEspetaculos
  | vigilanteProtecaoAcompanhamento | vigilanteTransporteValores | assistentePortosAeroportosSegurancaAeroportuaria
  | operadorCentralAlarmes
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 5 (vigor 1900-01-01). Each old category is equated to its speciality (a to h). -/
def especialidadeDe : Categoria → Especialidade
  | .vigilanteOuSeguranca => .vigilante
  | .segurancaPorteiro => .segurancaPorteiro
  | .assistenteRecintoDesportivo => .assistenteRecintoDesportivo
  | .assistenteRecintosEspetaculos => .assistenteRecintosEspetaculos
  | .vigilanteProtecaoAcompanhamento => .vigilanteProtecaoAcompanhamento
  | .vigilanteTransporteValores => .vigilanteTransporteValores
  | .vigilanteSegurancaAeroportuaria => .assistentePortosAeroportosSegurancaAeroportuaria
  | .vigilanteOperadorCentralAlarmes => .operadorCentralAlarmes

/-- Old training of n.º 6 a) to d). -/
inductive FormacaoAntiga
  | p1325n3e4 | p1325n3e4e6 | p1325n3e4e7 | p1522B
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 6 (vigor 1900-01-01). Old training counts as initial qualification or update of the speciality: vigilante, segurança-porteiro, vigilante de proteção e acompanhamento pessoal, assistente de recinto desportivo. -/
def formacaoEquiparada : FormacaoAntiga → Especialidade
  | .p1325n3e4 => .vigilante
  | .p1325n3e4e6 => .segurancaPorteiro
  | .p1325n3e4e7 => .vigilanteProtecaoAcompanhamento
  | .p1522B => .assistenteRecintoDesportivo

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 7 (vigor 1900-01-01). Staff holding only the training of n.º 3 and 6 of Portaria 1325/2001 must prove the course of n.º 4 within six months of entry into force to get the equivalence of n.º 6 b). -/
def equiparaSegurancaPorteiro (formacaoCompleta apenasN3eN6 : Bool) (provaN4 : Option Date) : Bool :=
  formacaoCompleta ||
    (apenasN3eN6 && match provaN4 with
      | some d => decide (d ≤ maisMeses entradaEmVigor 6)
      | none => false)

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 8 (vigor 1900-01-01). Professional cards under DL 35/2004 stay valid until the end of their validity and are equated to the new ones. -/
def cartaoAntigoValido (d fimValidade : Date) : Bool := decide (d ≤ fimValidade)

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 9 (vigor 1900-01-01). Titles in the situations of art. 38 n.º 7 and 8 of DL 35/2004 stay valid for 90 days after entry into force. -/
def validoAteArt64n9 : Date := entradaEmVigor.addDays 90

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 9 (vigor 1900-01-01). Within that period there is no criminal or contraordenacional liability for them. -/
def semResponsabilidade64n9 (d : Date) : Bool := decide (d ≤ validoAteArt64n9)

/-- Source: Lei 34/2013 [decreto] art. 64 n.º 10 (vigor 1900-01-01). Notices already posted under DL 35/2004 art. 13 n.º 3 are equated to those of art. 31 n.º 5 for one year from entry into force. -/
def avisoEquiparado (d : Date) : Bool := decide (entradaEmVigor ≤ d ∧ d ≤ maisMeses entradaEmVigor 12)

/-- FINDING: a title issued in 2008 (five years completed in 2013) on a day and month before 15 June has its 2013 renewal date
before the law entered into force. -/
theorem prazo_68n4_antes_da_vigencia :
    ∃ e : Date, e.y = 2008 ∧ prazoRenovacao e < entradaEmVigor := by
  exact ⟨⟨2008, 3, 10⟩, rfl, by decide⟩

/-- The deadline is before the law's entry into force for every title of five years or more whose month is before June. -/
theorem prazo_68n4_antes_geral (e : Date) (h5 : e.y + 5 ≤ 2013) (hm : e.m < 6) (hd : e.d ≤ 31) :
    prazoRenovacao e < entradaEmVigor := by
  have hv : entradaEmVigor = ⟨2013, 6, 15⟩ := by decide +kernel
  rw [hv]
  unfold prazoRenovacao
  rw [if_pos h5]
  show (⟨2013, e.m, e.d⟩ : Date).key < (⟨2013, 6, 15⟩ : Date).key
  simp only [Date.key]
  omega

/-- The adaptation deadlines of n.º 1 and 2 are ordered, and the 2015 requirements come after both. -/
theorem prazos_ordenados :
    entradaEmVigor < prazoAdaptacaoTitulares ∧ prazoAdaptacaoTitulares < prazoAdaptacaoObrigadas ∧
    prazoAdaptacaoObrigadas < ⟨2014, 9, 1⟩ := by decide

end Law.Acts.Lei_34_2013.P002
