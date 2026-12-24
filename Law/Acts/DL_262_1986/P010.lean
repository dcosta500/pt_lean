import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): crimes, contra-ordenações and transitional rules

## Articles formalized
Crimes: CSC 515 (calling of meetings), 516 (disturbance of a meeting), 517 (fraudulent participation), 518 (refusal of
information), 519 (false information), 519-A (falsified accounts), 520 (misleading notice), 521 (refusal to draw up
minutes), 522 (obstruction of supervision), 523 (loss of half the capital), 526 (irregular issue of securities), 527
(common rules). Contra-ordenações: 528. Transitional rules: 531 (plural votes), 533 (minimum capital), 538 (redeemed
quotas, own shares), 540 (reciprocal holdings), 541 (squeeze-out).

## Modelling choices and readings
* A penalty frame (`Moldura`) holds the maxima only: prison in months, fine in days. Where the text says only "pena de
  multa", the maximum is 360 days (Código Penal 47 n.º 1, subsidiary through CSC 529 n.º 1). The minima are the general
  ones (1 month, 10 days: Código Penal 41 n.º 1 and 47 n.º 1), not repeated here.
* Every crime here requires intent (Código Penal 13); the facts given as inputs are facts committed with intent. Where
  the text asks for more (malice, purpose of causing damage), there is a separate input.
* "Omitir ou fizer omitir por outrem" and similar pairs are one input: acting through another person counts the same.
* `Lesado.socioAlheio` is the partner who "não tenha dado o seu assentimento para o facto" (515, 518) or "não tenha
  conscientemente concorrido" (519). Which persons count differs between articles and is encoded in each.
* "Se pena mais grave não for aplicável por força de outra disposição legal" is an input; the result is then
  `cedeAPenaMaisGrave`. The clause is applied where it is written (517 n.º 1, 518 n.º 1, 520 n.º 1, 521) and to the
  paragraphs that apply "a mesma pena" (517 n.º 2, 520 n.º 2), not to the aggravated frames of 518 n.º 3 and 520 n.º 3,
  which do not repeat it.
* 516 n.ºs 2 and 3: if the author is both a member of a board and an employee who obeyed orders, both changes apply;
  the order does not matter (`ordem516`).
* 527 n.º 2: the attempt gets the specially attenuated penalty (Código Penal 23 n.º 2 and 73 n.º 1 a) and c)) and is not
  punishable in the cases of Código Penal 23 n.º 3. 527 n.º 4 and 519 n.º 5 give a power to the judge, so the
  requirements of Código Penal 74 n.º 1 a) to c) also apply (Código Penal 74 n.º 3). 518 n.º 4 ("é dispensado") is not
  a power, and they are not added there.
* 527 n.º 3: the degree limit is read as covering relatives and relatives by marriage. The factor acts inside the frame.
* 528 n.º 1: the requirement that the presentation be "cometida" to the manager is applied to the accounts, where it is
  written. The periods are those of CSC 376 n.º 1 and of 66-B n.º 9 b) / 508-G n.º 9 b). The duration of the first
  financial year (65-A) is counted from its first day to the day after its last.
* 528 n.º 6: the reduction is an input proportion; since the article sets no separate maximum for negligence, half the
  maximum is the ceiling (DL 433/1982 art. 17 n.º 4, through CSC 529 n.º 2). Whether the reduced amount may go below the
  minimum is not said; here it may (`CoimaPorNegligencia` does not bind the minimum).
* Entry into force of the Code: 1 November 1986 (DL 262/1986 [decreto] 2 n.º 1). Periods in years end on the
  corresponding day.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own: 376 n.º 1 and 66-B n.º 9
  b) (through 528 n.º 1), 533 n.º 1 and the day fixed under 533 n.º 3. It does not pass in the
  maximum of five years of 533 n.º 3, in the five years of 538 or in 540 n.º 1. In the other
  reading of 533 n.º 3 the maximum is itself a period for the act of paying up, so its end passes.
* 531 n.º 4: the claim is an act in court, so the judicial holidays count as Sundays and the end
  passes them (Código Civil, art. 279 e), second part; `ateFimEmJuizo`). In the other reading an
  action can be filed during the judicial holidays, so they are not like Sundays and the end passes
  only Sundays and holidays.
* 531 n.º 4: while a challenge to the resolution is pending the period has not started, and a claim is in time.
  `impugnacao_reabre` shows what follows literally when the challenge comes after the first 60 days.
* 533 n.º 3: the text does not say from when the five years run; here, from the capital increase. 533 n.º 4: an increase
  made after the three years is not "em conformidade com os números anteriores".
* 533 n.º 6: the companies that had to increase are those formed before 1999-01-01, once the amounts of DL 343/1998
  apply to them (its art. 29 n.º 1). CSC 143 does not list this cause; the regime of DL 76-A/2006 [anexo3] 5 d) does.
* 538 n.º 4: "10% do capital" is read as the capital before the annulment. `leitura538` shows that, if the annulment
  reduces the capital, what is left is still more than 10% of the new capital.
* 540 n.º 2: for two holdings of equal nominal value the rule designates neither (`impedida540` gives `regraNaoDesigna`).

## Findings
* `coima528n5_geral_sem_destinatario`: art. 528 n.º 5 still punishes breach of the communications
  "previstas nos artigos 447.º e 448.º", but art. 448 (holders of bearer shares) was revoked on
  2017-05-04 by Lei 15/2017. The finding is this reference to a revoked article. What is left of the
  general coima of 25 € to 1000 € depends on the reading: 447 n.º 1 binds only members of the
  boards, so if membership is judged when the duty to communicate arises every breach has the frame
  of 50 € to 1500 €; a person who has since left the board (or who was elected but had not taken
  office, 447 n.º 4 a)) could still get the general one.
* `finding533_sociedade_antiga` (depends on the reading): art. 533 n.º 6 keeps dissolution for
  companies that did not reach the minimum of art. 201 "na redacção dada pelo Decreto-Lei n.º
  343/98" (5000 €), but art. 201 has set no minimum since DL 33/2011. If the reference to the 1998
  wording is fixed, a sociedade por quotas formed before 1999 whose capital never reached 5000 € is
  still to be dissolved, while a new one may be formed with 1 €; DL 76-A/2006 [anexo3] 5 d) (vigor
  2012) still lists the cause. If with no minimum in 201 the paragraph is empty, there is no
  finding. Art. 276 still sets a minimum for sociedades anónimas, so only quotas are affected. Art.
  533 n.º 6 gives no period; the module applies it from the date the amounts apply.

## Left out
528 n.º 7 (factors for setting the coima: judgment only); 516 n.º 4 is encoded only as separate punishment of the means;
538 n.º 1 and 531 n.º 3 leave the accounting and the amount of the compensation to the parties or the court.
-/

namespace Law.Acts.DL_262_1986.P010

open Law Law.Prazos

/-- `x` is not later than the end `fim` of a period for an act in court. The end passes from a
Sunday, a holiday or a day of the judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def ateFimEmJuizo (fim x : Date) : Bool :=
  decide (x.toDays ≤ ccEndJuizo calendario fim.toDays 0)

/-- An act no later than the last day of the period, before any passing, is in time. -/
theorem ateFimEmJuizo_of_le (fim x : Date) (h : x.toDays ≤ fim.toDays) :
    ateFimEmJuizo fim x = true := by
  simp only [ateFimEmJuizo, ccEndJuizo, decide_eq_true_eq]
  exact Nat.le_trans h (roll_ge _ _)

/-! ## Penalty frames -/

/-- Maxima of a criminal frame: prison in months, fine in days. -/
inductive Moldura where
  | multa (dias : Nat)
  | prisaoOuMulta (meses dias : Nat)
  | prisaoEMulta (meses dias : Nat)
  deriving DecidableEq, Repr

def Moldura.prisaoMax : Moldura → Nat
  | .multa _ => 0
  | .prisaoOuMulta m _ | .prisaoEMulta m _ => m

def Moldura.multaMax : Moldura → Nat
  | .multa d | .prisaoOuMulta _ d | .prisaoEMulta _ d => d

/-- Apply `p` to the prison maximum and `q` to the fine maximum. -/
def Moldura.map (p q : Nat → Nat) : Moldura → Moldura
  | .multa d => .multa (q d)
  | .prisaoOuMulta m d => .prisaoOuMulta (p m) (q d)
  | .prisaoEMulta m d => .prisaoEMulta (p m) (q d)

/-- "Pena de prisão até `m` meses ou pena de multa", the fine having the general maximum of 360 days. -/
def prisaoOuMultaGeral (m : Nat) : Moldura := .prisaoOuMulta m 360

inductive Resultado where
  /-- The facts do not fulfil the article. -/
  | naoPrevisto
  /-- Another provision prescribes a heavier penalty and the article yields to it. -/
  | cedeAPenaMaisGrave
  /-- The author is released from penalty by the law itself. -/
  | dispensado
  | punivel (m : Moldura)
  deriving DecidableEq, Repr

/-- What a judge may do besides fixing a penalty inside the frame. -/
inductive Faculdade where
  | atenuacaoEspecial
  | dispensaDePena
  deriving DecidableEq, Repr

/-- The person harmed, or meant to be harmed. -/
inductive Lesado where
  | socioConivente
  | socioAlheio
  | sociedade
  | terceiro
  deriving DecidableEq, Repr

structure Dano where
  lesado : Lesado
  /-- "Dano grave, material ou moral". -/
  grave : Bool
  /-- "Que o autor pudesse prever". -/
  previsivel : Bool
  deriving Repr

/-- Some serious and foreseeable damage was caused to one of the persons in `protegidos`. -/
def danoAgravante (protegidos : List Lesado) (danos : List Dano) : Bool :=
  danos.any fun d => d.grave && d.previsivel && protegidos.contains d.lesado

/-- The meetings covered by arts. 515, 516, 517 and 520. -/
inductive Reuniao where
  | assembleiaGeralDeSocios
  | assembleiaEspecialDeAcionistas
  | assembleiaDeObrigacionistas
  | outra
  deriving DecidableEq, Repr

def Reuniao.abrangida (r : Reuniao) : Bool := r != .outra

/-! ## Crimes -/

structure Factos515 where
  reuniao : Reuniao
  /-- It is for the author to call the meeting. -/
  competeConvocar : Bool
  /-- Did not call it, or had another person not call it, within the periods of the law or the contract. -/
  omitiuNosPrazos : Bool
  /-- Called it, or had it called, without the periods or formalities of the law or the contract. -/
  convocouIrregularmente : Bool
  /-- A request for the meeting, which should have been granted, had been presented to the author under the law or the
  contract. -/
  requerimentoDeferivel : Bool
  danos : List Dano

/-- Source: DL 262/1986 [anexo] art. 515 (vigor 2022-03-21). Omitted or irregular calling of a meeting: fine up to 240
days; up to 360 if a request that should be granted was presented; prison up to 1 year or fine if serious foreseeable
damage hits a non-assenting partner, the company or a third party. -/
def crime515 (f : Factos515) : Resultado :=
  if f.reuniao.abrangida && f.competeConvocar && (f.omitiuNosPrazos || f.convocouIrregularmente) then
    if danoAgravante [.socioAlheio, .sociedade, .terceiro] f.danos then .punivel (prisaoOuMultaGeral 12)
    else if f.requerimentoDeferivel then .punivel (.multa 360)
    else .punivel (.multa 240)
  else .naoPrevisto

structure Factos516 where
  reuniao : Reuniao
  regularmenteConstituida : Bool
  violenciaOuAmeaca : Bool
  /-- The victim is a partner or another person entitled to attend. -/
  vitimaLegitimada : Bool
  impediuParticipacao : Bool
  /-- Prevented the useful exercise of the rights to information, proposal, discussion or vote. -/
  impediuExercicioDeDireitos : Bool
  /-- At the date of the fact, member of a board of management or supervision of the company. -/
  membroDeOrgao : Bool
  /-- At the date of the fact, employee of the company. -/
  empregado : Bool
  /-- Complied with orders or instructions of a member of a board of management or supervision. -/
  cumpriuOrdens : Bool

def Factos516.tipo (f : Factos516) : Bool :=
  f.reuniao.abrangida && f.regularmenteConstituida && f.violenciaOuAmeaca && f.vitimaLegitimada &&
    (f.impediuParticipacao || f.impediuExercicioDeDireitos)

def maisUmTerco (x : Nat) : Nat := x * 4 / 3
def metade (x : Nat) : Nat := x / 2

/-- Source: DL 262/1986 [anexo] art. 516 n.ºs 1, 2, 3 (vigor 2022-03-21). Preventing attendance or the exercise of rights
by violence or threat: prison up to 3 years or fine; both maxima raised by one third for a board member, halved for an
employee who obeyed a board member. -/
def crime516 (f : Factos516) : Resultado :=
  if f.tipo then
    let m := prisaoOuMultaGeral 36
    let m := if f.membroDeOrgao then m.map maisUmTerco maisUmTerco else m
    .punivel (if f.empregado && f.cumpriuOrdens then m.map metade metade else m)
  else .naoPrevisto

/-- Source: DL 262/1986 [anexo] art. 516 n.º 3 (vigor 2022-03-21). For the employee who obeyed orders, the judge may also
attenuate the penalty specially, "consideradas todas as circunstâncias" (`circunstanciasOJustificam`). -/
def faculdades516 (f : Factos516) (circunstanciasOJustificam : Bool) : List Faculdade :=
  if f.tipo && f.empregado && f.cumpriuOrdens && circunstanciasOJustificam then [.atenuacaoEspecial] else []

/-- Source: DL 262/1986 [anexo] art. 516 n.º 4 (vigor 2022-03-21). The punishment of the obstruction does not absorb the one
due for the means used (`meios`: frames of the offences committed with those means); all of them remain. -/
def punicoes516 (f : Factos516) (meios : List Moldura) : List Moldura :=
  match crime516 f with
  | .punivel m => m :: meios
  | _ => meios

structure Factos517 where
  reuniao : Reuniao
  /-- Falsely appeared as holder of shares, quotas, parts or bonds. -/
  falsoTitular : Bool
  /-- Falsely appeared as vested with powers to represent the holders. -/
  falsoRepresentante : Bool
  votouNessaQualidade : Bool
  /-- n.º 2: member of a board of management or supervision of the company. -/
  membroDeOrgao : Bool
  /-- n.º 2: determined another person to commit the fact, take part in it or assist in it. -/
  determinouOutrem : Bool

/-- Source: DL 262/1986 [anexo] art. 517 (vigor 2022-03-21). Voting in a false capacity, or, for a board member, determining
another to do so, take part or assist: prison up to 2 years or fine, unless a heavier penalty applies. -/
def crime517 (penaMaisGrave : Bool) (f : Factos517) : Resultado :=
  if f.reuniao.abrangida &&
      (((f.falsoTitular || f.falsoRepresentante) && f.votouNessaQualidade) || (f.membroDeOrgao && f.determinouOutrem)) then
    if penaMaisGrave then .cedeAPenaMaisGrave else .punivel (prisaoOuMultaGeral 24)
  else .naoPrevisto

structure Factos518Documentos where
  gerenteOuAdministrador : Bool
  /-- Refused consultation of documents that the law puts at the disposal of those concerned to prepare a meeting. -/
  recusouConsulta : Bool
  /-- Refused to send documents for that purpose when the law requires sending them. -/
  recusouEnvioDevido : Bool
  /-- Sent them without the conditions and periods of the law. -/
  enviouIrregularmente : Bool
  danos : List Dano

/-- Source: DL 262/1986 [anexo] art. 518 n.ºs 1 e 3 (vigor 2022-03-21). Refusal or irregular sending of preparatory
documents: prison up to 2 years or fine, unless a heavier penalty applies; up to 3 years or fine if serious foreseeable
damage hits a non-assenting partner or the company (third parties are not mentioned). -/
def crime518Documentos (penaMaisGrave : Bool) (f : Factos518Documentos) : Resultado :=
  if f.gerenteOuAdministrador && (f.recusouConsulta || f.recusouEnvioDevido || f.enviouIrregularmente) then
    if danoAgravante [.socioAlheio, .sociedade] f.danos then .punivel (prisaoOuMultaGeral 36)
    else if penaMaisGrave then .cedeAPenaMaisGrave
    else .punivel (prisaoOuMultaGeral 24)
  else .naoPrevisto

structure Factos518Informacoes where
  gerenteOuAdministrador : Bool
  /-- Refused, or had another refuse, the information. -/
  recusou : Bool
  /-- The law obliges the author to give the information. -/
  devidaPorLei : Bool
  /-- The refusal was in a meeting; otherwise the information must have been asked for in writing. -/
  emReuniao : Bool
  pedidaPorEscrito : Bool
  /-- The motive does not indicate lack of zeal in defending the legitimate rights and interests of company and partners. -/
  semFaltaDeZelo : Bool
  /-- The motive was only a mistaken understanding of the object of those rights and interests. -/
  apenasCompreensaoErronea : Bool

/-- Source: DL 262/1986 [anexo] art. 518 n.ºs 2 e 4 (vigor 2022-03-21). Refusal of information due by law, in a meeting or
after a written request: prison up to 1 year and 6 months or fine; no penalty if the motive was only a mistaken
understanding without lack of zeal. -/
def crime518Informacoes (f : Factos518Informacoes) : Resultado :=
  if f.gerenteOuAdministrador && f.recusou && f.devidaPorLei && (f.emReuniao || f.pedidaPorEscrito) then
    if f.semFaltaDeZelo && f.apenasCompreensaoErronea then .dispensado else .punivel (prisaoOuMultaGeral 18)
  else .naoPrevisto

structure Factos519 where
  /-- The Code obliges the author to give another person information on the life of the company. -/
  obrigadoPeloCodigo : Bool
  contrariasAVerdade : Bool
  /-- n.º 2: maliciously gave incomplete information. -/
  incompletasPorMalicia : Bool
  /-- n.º 2: they may lead to conclusions with an effect identical or similar to false information on the same object. -/
  induzemErroEquivalente : Bool
  /-- Persons the author intended to harm. -/
  intencaoDeDanoA : List Lesado
  danos : List Dano
  /-- n.º 5: weighty motive, without lack of zeal, and only a mistaken understanding of the rights and interests. -/
  motivoPonderoso : Bool
  semFaltaDeZelo : Bool
  apenasCompreensaoErronea : Bool

def Factos519.n2 (f : Factos519) : Bool :=
  f.obrigadoPeloCodigo && f.incompletasPorMalicia && f.induzemErroEquivalente

/-- Source: DL 262/1986 [anexo] art. 519 n.ºs 1, 2, 3, 4 (vigor 2022-03-21). False, or maliciously incomplete and misleading,
information: prison up to 2 years or fine; up to 2 years and 6 months with intent to harm a partner who did not knowingly
concur or the company; up to 3 years if serious foreseeable damage hits such a partner, the company or a third party. -/
def crime519 (f : Factos519) : Resultado :=
  if (f.obrigadoPeloCodigo && f.contrariasAVerdade) || f.n2 then
    if danoAgravante [.socioAlheio, .sociedade, .terceiro] f.danos then .punivel (prisaoOuMultaGeral 36)
    else if f.intencaoDeDanoA.any fun l => [Lesado.socioAlheio, .sociedade].contains l then
      .punivel (prisaoOuMultaGeral 30)
    else .punivel (prisaoOuMultaGeral 24)
  else .naoPrevisto

/-- Requirements of Código Penal 74 n.º 1 a) to c), which 74 n.º 3 extends to every optional release from penalty. -/
structure Requisitos74 where
  ilicitudeECulpaDiminutas : Bool
  danoReparado : Bool
  semRazoesDePrevencaoContra : Bool

def Requisitos74.ok (r : Requisitos74) : Bool :=
  r.ilicitudeECulpaDiminutas && r.danoReparado && r.semRazoesDePrevencaoContra

/-- Source: DL 262/1986 [anexo] art. 519 n.º 5 (vigor 2022-03-21). In the case of n.º 2 only, so
not if the author also gave untrue information (n.º 1): with a weighty motive that was a mere
mistaken understanding without lack of zeal, the judge may attenuate the penalty specially or
(Código Penal 74 n.º 3 being met) release from it. -/
def faculdades519 (f : Factos519) (r : Requisitos74) : List Faculdade :=
  if f.n2 && !f.contrariasAVerdade && f.motivoPonderoso && f.semFaltaDeZelo &&
      f.apenasCompreensaoErronea then
    .atenuacaoEspecial :: (if r.ok then [.dispensaDePena] else [])
  else []

/-- Source: DL 262/1986 [anexo] art. 519-A (vigor 2022-03-21). A manager who, in breach of the duties of art. 65,
intentionally presents, for appraisal or resolution, false or falsified documents or elements that are a basis for the
accounts: prison up to 3 years or fine. -/
def crime519A (gerenteOuAdministrador violaDeveres65 intencional paraApreciacaoOuDeliberacao
    baseDaPrestacaoDeContas falsosOuAdulterados : Bool) : Resultado :=
  if gerenteOuAdministrador && violaDeveres65 && intencional && paraApreciacaoOuDeliberacao &&
      baseDaPrestacaoDeContas && falsosOuAdulterados then .punivel (prisaoOuMultaGeral 36)
  else .naoPrevisto

structure Factos520 where
  reuniao : Reuniao
  competeConvocar : Bool
  /-- n.º 1: put untrue information in the notice, by own hand or by order. -/
  informacoesFalsas : Bool
  /-- n.º 2: maliciously put incomplete information on a matter that the law or the contract requires in the notice. -/
  incompletasPorMalicia : Bool
  materiaObrigatoria : Bool
  induzemErroEquivalente : Bool
  intencaoDeDanoA : List Lesado

/-- Source: DL 262/1986 [anexo] art. 520 (vigor 2022-03-21). False or maliciously incomplete notice of a meeting: prison up
to 1 year or fine, unless a heavier penalty applies; up to 2 years or fine with intent to harm the company or any
partner. -/
def crime520 (penaMaisGrave : Bool) (f : Factos520) : Resultado :=
  if f.reuniao.abrangida && f.competeConvocar &&
      (f.informacoesFalsas || (f.incompletasPorMalicia && f.materiaObrigatoria && f.induzemErroEquivalente)) then
    if f.intencaoDeDanoA.any fun l => l != .terceiro then .punivel (prisaoOuMultaGeral 24)
    else if penaMaisGrave then .cedeAPenaMaisGrave
    else .punivel (prisaoOuMultaGeral 12)
  else .naoPrevisto

/-- Source: DL 262/1986 [anexo] art. 521 (vigor 2022-03-21). Whoever must draw up or sign the minutes and without justification
does not, or acts so that another person equally obliged cannot: fine up to 240 days, unless a heavier penalty applies. -/
def crime521 (penaMaisGrave deverDeRedigirOuAssinar naoOFez justificado impediuOutroObrigado : Bool) : Resultado :=
  if deverDeRedigirOuAssinar && ((naoOFez && !justificado) || impediuOutroObrigado) then
    if penaMaisGrave then .cedeAPenaMaisGrave else .punivel (.multa 240)
  else .naoPrevisto

/-- Source: DL 262/1986 [anexo] art. 522 (vigor 2022-03-21). A manager who prevents or hinders, or leads another to, acts
necessary to supervise the company, carried out in due form by whoever has the duty to supervise (law, contract or
court decision) or by a person acting at their order: prison up to 2 years or fine. -/
def crime522 (gerenteOuAdministrador impediuOuDificultou atoNecessarioAFiscalizacao nosTermosDeDireito
    executanteTemDeverDeFiscalizar executanteAOrdemDeQuemTem : Bool) : Resultado :=
  if gerenteOuAdministrador && impediuOuDificultou && atoNecessarioAFiscalizacao && nosTermosDeDireito &&
      (executanteTemDeverDeFiscalizar || executanteAOrdemDeQuemTem) then .punivel (prisaoOuMultaGeral 24)
  else .naoPrevisto

instance (CP C : Int) : Decidable (Societario.CSC.lostHalf CP C) := inferInstanceAs (Decidable (2 * CP ≤ C))

/-- How the loss of half the capital is known (CSC 35 n.º 1). -/
inductive FonteDaPerda where
  | contasDeExercicio
  | contasIntercalares
  | fundadasRazoes
  deriving DecidableEq, Repr

structure Factos523 where
  gerenteOuAdministrador : Bool
  fonte : FonteDaPerda
  capitalProprio : Cents
  capitalSocial : Cents
  /-- CSC 35 n.º 4: resolution instruments, or pending restructuring proceedings of the insolvency code. -/
  excluidaPeloN4 : Bool
  /-- The meeting was called (or its calling requested) at once, with the items of CSC 35 n.º 3. -/
  cumpriuArt35 : Bool

/-- Breach of CSC 35 itself, whatever revealed the loss (auxiliary). With `fundadasRazoes` the figures are those that
there is good reason to accept. -/
def viola35 (f : Factos523) : Bool :=
  f.gerenteOuAdministrador && decide (Societario.CSC.lostHalf f.capitalProprio f.capitalSocial) &&
    !f.excluidaPeloN4 && !f.cumpriuArt35

/-- Source: DL 262/1986 [anexo] art. 523 (vigor 2022-03-21). A manager who verifies "pelas contas de exercício" that half the
capital is lost and does not comply with art. 35: prison up to 1 year or fine. -/
def crime523 (f : Factos523) : Resultado :=
  if viola35 f && f.fonte == .contasDeExercicio then .punivel (prisaoOuMultaGeral 12) else .naoPrevisto

/-- Source: DL 262/1986 [anexo] art. 526 (vigor 2006-06-30). An administrator who signs, has signed or lets be signed with
his signature, securities (provisional or definitive shares or bonds) when the competent bodies did not approve the issue
or the minimum contributions were not paid: prison up to 1 year **and** fine up to 150 days. -/
def crime526 (administrador assinaturaEmTitulos emissaoAprovada entradasMinimasRealizadas : Bool) : Resultado :=
  if administrador && assinaturaEmTitulos && (!emissaoAprovada || !entradasMinimasRealizadas) then
    .punivel (.prisaoEMulta 12 150)
  else .naoPrevisto

/-! ## Common rules (art. 527) -/

def menosUmTerco (x : Nat) : Nat := x * 2 / 3

/-- Source: DL 262/1986 [anexo] art. 527 n.º 2 (vigor 2022-03-21). The attempt is punishable for every one of the crimes, with
the maxima reduced by one third (Código Penal 23 n.º 2, 73 n.º 1), unless the means were manifestly unfit or the object
did not exist (Código Penal 23 n.º 3). -/
def tentativa (manifestamenteImpossivel : Bool) (consumado : Moldura) : Option Moldura :=
  if manifestamenteImpossivel then none else some (consumado.map menosUmTerco menosUmTerco)

inductive Beneficiario where
  | proprio
  | conjuge
  | parente (grau : Nat)
  | afim (grau : Nat)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 262/1986 [anexo] art. 527 n.º 3 (vigor 2022-03-21). Intended benefit for the author, the spouse, or a relative by
blood or marriage up to the 3rd degree is an aggravating factor in fixing the penalty (inside the frame). -/
def fatorAgravante : Beneficiario → Bool
  | .proprio | .conjuge => true
  | .parente g | .afim g => decide (g ≤ 3)
  | .outro => false

/-- Source: DL 262/1986 [anexo] art. 527 n.º 4 (vigor 2022-03-21). The penalty may be dispensed with if, before criminal
proceedings start, the author fully repaired the damage without other unlawful harm to third parties. The other
requirements of Código Penal 74 n.º 1 come from its n.º 3. `inicioProcesso = none`: no proceedings yet. -/
def dispensaPorReparacao (reparacaoIntegral : Option Date) (inicioProcesso : Option Date)
    (outroPrejuizoATerceiros ilicitudeECulpaDiminutas semRazoesDePrevencaoContra : Bool) : Bool :=
  (reparacaoIntegral.any fun r => inicioProcesso.all fun p => decide (r < p)) &&
    !outroPrejuizoATerceiros && ilicitudeECulpaDiminutas && semRazoesDePrevencaoContra

/-! ### Properties of the frames -/

/-- The frames that the crimes of this file can produce. -/
def molduras : List Moldura :=
  [.multa 240, .multa 360, .prisaoOuMulta 12 360, .prisaoOuMulta 18 360, .prisaoOuMulta 24 360, .prisaoOuMulta 30 360,
   .prisaoOuMulta 36 360, .prisaoOuMulta 48 480, .prisaoOuMulta 18 180, .prisaoOuMulta 24 240, .prisaoEMulta 12 150]

/-- `r`, if it is a punishment, uses a frame of `l`. -/
def Dentro (l : List Moldura) (r : Resultado) : Prop := ∀ m, r = .punivel m → m ∈ l

/-- The list is complete: no combination of facts gives another frame. -/
theorem molduras_completas :
    (∀ f, Dentro molduras (crime515 f)) ∧ (∀ f, Dentro molduras (crime516 f)) ∧
    (∀ g f, Dentro molduras (crime517 g f)) ∧ (∀ g f, Dentro molduras (crime518Documentos g f)) ∧
    (∀ f, Dentro molduras (crime518Informacoes f)) ∧ (∀ f, Dentro molduras (crime519 f)) ∧
    (∀ a b c d e g, Dentro molduras (crime519A a b c d e g)) ∧ (∀ g f, Dentro molduras (crime520 g f)) ∧
    (∀ a b c d e, Dentro molduras (crime521 a b c d e)) ∧
    (∀ a b c d e g, Dentro molduras (crime522 a b c d e g)) ∧ (∀ f, Dentro molduras (crime523 f)) ∧
    (∀ a b c d, Dentro molduras (crime526 a b c d)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro f m h; unfold crime515 at h; (repeat' split at h) <;> cases h <;> decide
  · intro f m h; unfold crime516 at h
    (repeat' split at h) <;> first | (cases h; done) | (injection h with h; subst h; (repeat' split) <;> decide)
  · intro g f m h; unfold crime517 at h; (repeat' split at h) <;> cases h <;> decide
  · intro g f m h; unfold crime518Documentos at h; (repeat' split at h) <;> cases h <;> decide
  · intro f m h; unfold crime518Informacoes at h; (repeat' split at h) <;> cases h <;> decide
  · intro f m h; unfold crime519 at h; (repeat' split at h) <;> cases h <;> decide
  · intro a b c d e g m h; unfold crime519A at h; (repeat' split at h) <;> cases h <;> decide
  · intro g f m h; unfold crime520 at h; (repeat' split at h) <;> cases h <;> decide
  · intro a b c d e m h; unfold crime521 at h; (repeat' split at h) <;> cases h <;> decide
  · intro a b c d e g m h; unfold crime522 at h; (repeat' split at h) <;> cases h <;> decide
  · intro f m h; unfold crime523 at h; (repeat' split at h) <;> cases h <;> decide
  · intro a b c d m h; unfold crime526 at h; (repeat' split at h) <;> cases h <;> decide

/-- Art. 527 n.º 2 matters: under the general rule (Código Penal 23 n.º 1: only above 3 years of prison) the attempt would
be punishable for a single frame, the one of a board member under art. 516 n.º 2. -/
theorem tentativa_regra_geral : molduras.filter (fun m => decide (36 < m.prisaoMax)) = [.prisaoOuMulta 48 480] := by
  decide

/-- The general release from penalty (Código Penal 74 n.º 1: prison up to 6 months, or only a fine up to 120 days) is open for
none of these frames: without 527 n.º 4, 519 n.º 5 or 518 n.º 4 there would be no release at all. -/
theorem dispensa_geral_inaplicavel : ∀ m ∈ molduras,
    ¬ (m.prisaoMax ≤ 6 ∧ (0 < m.prisaoMax ∨ m.multaMax ≤ 120)) := by decide

/-- Art. 516: raising and halving commute, so the text need not say which comes first for a board member who is also an
employee under orders; the result is prison up to 2 years or fine up to 240 days. -/
theorem ordem516 :
    ((prisaoOuMultaGeral 36).map maisUmTerco maisUmTerco).map metade metade = .prisaoOuMulta 24 240 ∧
    ((prisaoOuMultaGeral 36).map metade metade).map maisUmTerco maisUmTerco = .prisaoOuMulta 24 240 := by decide

/-- Damage to third parties only: art. 515 n.º 3 aggravates, art. 518 n.º 3 does not mention them and never does. -/
theorem terceiros_515_518 (f : Factos515) (g : Factos518Documentos) (ds : List Dano)
    (h3 : ∀ d ∈ ds, d.lesado = .terceiro) (hg : ds.any (fun d => d.grave && d.previsivel) = true)
    (ht : crime515 f ≠ .naoPrevisto) :
    crime515 { f with danos := ds } = .punivel (prisaoOuMultaGeral 12) ∧
    crime518Documentos false { g with danos := ds } = crime518Documentos false { g with danos := [] } := by
  constructor
  · have hd : danoAgravante [.socioAlheio, .sociedade, .terceiro] ds = true := by
      simp only [danoAgravante, List.any_eq_true] at hg ⊢
      obtain ⟨d, hm, hd⟩ := hg
      exact ⟨d, hm, by rw [h3 d hm, hd]; decide⟩
    unfold crime515 at ht ⊢
    by_cases hc : (f.reuniao.abrangida && f.competeConvocar && (f.omitiuNosPrazos || f.convocouIrregularmente)) = true
    · simp only [hc, hd, if_true]
    · exact absurd (if_neg hc) ht
  · have hd : danoAgravante [.socioAlheio, .sociedade] ds = false := by
      simp only [danoAgravante, List.any_eq_false]
      intro d hm
      rw [h3 d hm]
      cases d.grave <;> cases d.previsivel <;> decide
    have hn : danoAgravante [.socioAlheio, .sociedade] [] = false := rfl
    simp only [crime518Documentos, hd, hn]

/-! ## Contra-ordenações (art. 528) -/

/-- A coima frame, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

def Coima.admite (k : Coima) (c : Cents) : Prop := k.min ≤ c ∧ c ≤ k.max

/-- End of the period of CSC 376 n.º 1: three months after the end of the year, five if the company must present consolidated
accounts or applies the equity method. -/
def fimPrazo376 (encerramento : Date) (contasConsolidadas equivalenciaPatrimonial : Bool) : Date :=
  passaFim (addMonths encerramento (if contasConsolidadas || equivalenciaPatrimonial then 5 else 3))

/-- The document had not been submitted by `fim`, and `hoje` is after `fim`. -/
def foraDePrazo (fim hoje : Date) (submetido : Option Date) : Bool :=
  !(submetido.any fun d => decide (d ≤ fim)) && decide (fim < hoje)

/-- CSC 65-A: a first financial year that does not match the calendar year may not last less than 6 or more than 18 months.
`ressalvaCIRC`: the case falls under art. 7 of the CIRC, which the article reserves. -/
def viola65A (diferenteDoAnoCivil ressalvaCIRC : Bool) (inicio fim : Date) : Bool :=
  diferenteDoAnoCivil && !ressalvaCIRC &&
    (decide (fim.addDays 1 < addMonths inicio 6) || decide (addMonths inicio 18 < fim.addDays 1))

/-- What the manager did about one document or set of documents. -/
structure Submissao where
  /-- Date of submission to the competent body of the company, by anyone. -/
  submetido : Option Date
  /-- It was this manager who did not submit it. -/
  omissaoPropria : Bool
  /-- By own act prevented another person from submitting it. -/
  impediuOutrem : Bool

structure Factos528n1 where
  gerenteOuAdministrador : Bool
  hoje : Date
  encerramento : Date
  contasConsolidadas : Bool
  equivalenciaPatrimonial : Bool
  /-- Management report (with the non-financial statement), accounts and other documents. -/
  contas : Submissao
  /-- Their presentation is entrusted to the manager by law, contract or other title. -/
  contasCometidas : Bool
  /-- Separate report of 66-B n.º 8 or 508-G n.º 8, if the company chose it and is bound to it. -/
  relatorioSeparadoAplicavel : Bool
  relatorioSeparado : Submissao
  /-- Breach of 65-A; see `viola65A`. -/
  violou65A : Bool

/-- Source: DL 262/1986 [anexo] art. 528 n.º 1 (vigor 2022-03-21). A manager who does not submit, or prevents another from
submitting, the accounts within the period of 376 n.º 1 or the separate report within six months of the balance date, or
who breaches 65-A: coima of 50 € to 1500 €. -/
def coima528n1 (f : Factos528n1) : Option Coima :=
  let contas := f.contasCometidas && (f.contas.omissaoPropria || f.contas.impediuOutrem) &&
    foraDePrazo (fimPrazo376 f.encerramento f.contasConsolidadas f.equivalenciaPatrimonial) f.hoje f.contas.submetido
  let separado := f.relatorioSeparadoAplicavel &&
    (f.relatorioSeparado.omissaoPropria || f.relatorioSeparado.impediuOutrem) &&
    foraDePrazo (passaFim (addMonths f.encerramento 6)) f.hoje f.relatorioSeparado.submetido
  if f.gerenteOuAdministrador && (contas || separado || f.violou65A) then some ⟨5000, 150000⟩ else none

/-- Year closed on 31 December 2023: the three months end on Easter Sunday, 31 March 2024, so
accounts submitted on Monday, 1 April, are in time and those submitted on the 2nd are not. -/
example : [1, 2].map (fun d => (coima528n1 ⟨true, ⟨2024, 4, 30⟩, ⟨2023, 12, 31⟩, false, false,
    ⟨some ⟨2024, 4, d⟩, true, false⟩, true, false, ⟨none, false, false⟩, false⟩).isSome) =
    [false, true] := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 528 n.º 2 (vigor 2022-03-21). A company that omits in external acts, wholly or partly, the
indications of art. 171: coima of 250 € to 1500 €. -/
def coima528n2 (omiteIndicacoes171 : Bool) : Option Coima :=
  if omiteIndicacoes171 then some ⟨25000, 150000⟩ else none

/-- Source: DL 262/1986 [anexo] art. 528 n.º 3 (vigor 2022-03-21). A company that, being obliged, keeps no share register, or
does not punctually comply with the rules on registration and deposit of shares: coima of 500 € to 49 879,79 €. -/
def coima528n3 (obrigadaALivro mantemLivro incumpreRegistoOuDeposito : Bool) : Option Coima :=
  if (obrigadaALivro && !mantemLivro) || incumpreRegistoOuDeposito then some ⟨50000, 4987979⟩ else none

/-- Source: DL 262/1986 [anexo] art. 528 n.º 5 (vigor 2022-03-21). Whoever is obliged to the communications of 447 and 448 and
does not make them in the legal periods and forms: coima of 25 € to 1000 €, or of 50 € to 1500 € for a member of a board of
management or supervision. -/
def coima528n5 (obrigado comunicouNosPrazosEFormas membroDeOrgao : Bool) : Option Coima :=
  if obrigado && !comunicouNosPrazosEFormas then
    some (if membroDeOrgao then ⟨5000, 150000⟩ else ⟨2500, 100000⟩)
  else none

/-- Source: DL 262/1986 [anexo] art. 528 n.º 6 (vigor 2022-03-21). Negligence is punishable, with the coima `dolosa` that intent
would deserve reduced to the proportion `p` (milli-percent, judged by the gravity); `c` may not exceed half the maximum
(DL 433/1982 17 n.º 4). -/
def CoimaPorNegligencia (k : Coima) (dolosa : Cents) (p : Rate) (c : Cents) : Prop :=
  k.admite dolosa ∧ 0 < p ∧ p < 100000 ∧ c * 100000 = scaled dolosa p ∧ 2 * c ≤ k.max

inductive Autoridade where
  /-- Commercial registrar of the office situated in the given municipality. -/
  | conservador (concelho : Nat)
  | presidenteDoIRN
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 262/1986 [anexo] art. 528 n.º 8 (vigor 2022-03-21). Proceedings and decision belong to the commercial registrar of
the municipality of the seat and to the president of the IRN, who may delegate (`delegacao`: a valid delegation by one of
them). -/
def competente528 (concelhoDaSede : Nat) (delegacao : Bool) (a : Autoridade) : Bool :=
  a == .conservador concelhoDaSede || a == .presidenteDoIRN || delegacao

/-- Source: DL 262/1986 [anexo] art. 528 n.º 9 (vigor 2022-03-21). The whole proceeds of the coimas go to the IRN. -/
def receitaDoIRN (coimasCobradas : List Cents) : Cents := coimasCobradas.foldr (· + ·) 0

/-- Title of the duty to communicate holdings. -/
inductive TituloDoDever where
  /-- CSC 447 n.º 1: member of a board of management or supervision of a sociedade anónima. -/
  | art447
  /-- CSC 448 n.º 1: shareholder with bearer shares of at least a tenth, a third or half of the capital. -/
  | art448
  deriving DecidableEq, Repr

/-- The duty exists on day `d`: 448 was revoked with effect from 2017-05-04. -/
def deverExiste (t : TituloDoDever) (d : Date) : Bool :=
  match t with
  | .art447 => true
  | .art448 => decide (d < ⟨2017, 5, 4⟩)

/-- Consequence of the reference to the revoked art. 448, if membership is judged when the duty
arises. Since 2017-05-04 whoever is obliged (447: a board member at that time, `h447`) and fails
gets the frame of 50 € to 1500 €, never the general one of 25 € to 1000 €. The finding is the
reference itself (see the header). -/
theorem coima528n5_geral_sem_destinatario (t : TituloDoDever) (membro comunicou : Bool) (d : Date)
    (h447 : t = .art447 → membro = true) (hd : (⟨2017, 5, 4⟩ : Date) ≤ d) :
    coima528n5 (deverExiste t d) comunicou membro ≠ some ⟨2500, 100000⟩ := by
  cases t with
  | art447 => rw [h447 rfl]; cases comunicou <;> simp [coima528n5, deverExiste]
  | art448 =>
    have : ¬ d < (⟨2017, 5, 4⟩ : Date) := Nat.not_lt.mpr hd
    simp [coima528n5, deverExiste, this]

/-! ## Transitional rules -/

/-- Entry into force of the Code (DL 262/1986 [decreto] 2 n.º 1). -/
def entradaEmVigor : Date := ⟨1986, 11, 1⟩

inductive Medida531 where
  | extincao
  | limitacao
  deriving DecidableEq, Repr

inductive VotoPlural where
  /-- Not lawfully created before the entry into force. -/
  | semDireito
  | mantido
  | limitado
  | extinto
  deriving DecidableEq, Repr

/-- Source: DL 262/1986 [anexo] art. 531 n.ºs 1 e 2 (vigor 1987-05-21). Plural voting rights lawfully created before the entry
into force survive, until a resolution with the requirements of an amendment of the contract
(`deliberacao`) extinguishes or limits them; the holders' consent (`consentimentoDosTitulares`)
changes nothing. -/
def votoPlural531 (constituido : Date) (legalmente : Bool) (deliberacao : Option Medida531)
    (_consentimentoDosTitulares : Bool) : VotoPlural :=
  if legalmente && decide (constituido < entradaEmVigor) then
    match deliberacao with
    | none => .mantido
    | some .limitacao => .limitado
    | some .extincao => .extinto
  else .semDireito

/-- Source: DL 262/1986 [anexo] art. 531 n.º 3 (vigor 1987-05-21). The company owes an equitable compensation for extinguishing or
limiting the rights if they were granted in return for special contributions beyond the capital contributions. -/
def indemnizacaoDevida531 (extintosOuLimitados contribuicoesEspeciaisAlemDasEntradas : Bool) : Bool :=
  extintosOuLimitados && contribuicoesEspeciaisAlemDasEntradas

/-- Challenge to the resolution that extinguished or limited the rights. -/
inductive Impugnacao where
  | nenhuma
  | pendente
  /-- Final judgment on the given day. -/
  | transitada (d : Date)
  deriving DecidableEq, Repr

/-- Source: DL 262/1986 [anexo] art. 531 n.º 4 (vigor 1987-05-21). The compensation may be claimed in court within 60 days of the
partner learning of the resolution or, if it is challenged, of the judgment becoming final. -/
def pedidoTempestivo531 (conhecimento : Date) (i : Impugnacao) (pedido : Date) : Bool :=
  match i with
  | .nenhuma => ateFimEmJuizo (conhecimento.addDays 60) pedido
  | .pendente => true
  | .transitada t => ateFimEmJuizo (t.addDays 60) pedido

/-- Known on 26 May 2026: day 60 falls in the judicial holidays, and the claim may be filed until 1
September. -/
example : [1, 2].map (fun d => pedidoTempestivo531 ⟨2026, 5, 26⟩ .nenhuma ⟨2026, 9, d⟩) =
    [true, false] := by decide +kernel

/-- Read literally, a challenge revives a claim already out of time: the same claim, late counting from knowledge, is in time if a
judgment on the resolution became final at most 60 days before it. (An annulment action has its own 30 days, CSC 59 n.º 2,
but an action for nullity may come later.) -/
theorem impugnacao_reabre (k t p : Date) (hk : ateFimEmJuizo (k.addDays 60) p = false)
    (ht : p.toDays ≤ (t.addDays 60).toDays) :
    pedidoTempestivo531 k .nenhuma p = false ∧ pedidoTempestivo531 k (.transitada t) p = true := by
  simp only [pedidoTempestivo531]
  exact ⟨hk, ateFimEmJuizo_of_le _ _ ht⟩

/-- A capital increase made under art. 533. -/
structure Aumento where
  data : Date
  novoCapital : Cents
  /-- Last day fixed for paying up the new capital (`data` if nothing was deferred). -/
  fimLiberacao : Date
  /-- Day on which all the capital was paid up. -/
  liberado : Option Date

structure Sociedade533 where
  constituicao : Date
  /-- Capital at the entry into force. -/
  capital : Cents
  /-- Minimum capital that the new law sets for its type. -/
  minimo : Cents
  aumento : Option Aumento

/-- Source: DL 262/1986 [anexo] art. 533 n.º 1 (vigor 2006-06-30). Companies formed before the entry into force with less than the
minimum capital must increase it. -/
def deveAumentar533 (s : Sociedade533) : Bool :=
  decide (s.constituicao < entradaEmVigor) && decide (s.capital < s.minimo)

/-- Source: DL 262/1986 [anexo] art. 533 n.º 1 (vigor 2006-06-30). Last day for the increase: three years after the entry into
force. -/
def fimPrazoAumento533 : Date := passaFim (addMonths entradaEmVigor 36)

/-- 1 November 1989 was a holiday, so the period ends on the 2nd. -/
example : fimPrazoAumento533 = ⟨1989, 11, 2⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 533 n.º 2 (vigor 2006-06-30). The incorporation of reserves, revaluation reserves included,
for this increase passes by simple majority of the votes cast. -/
def incorporacaoDeReservasAprovada533 (votosAFavor votosContra : Int) : Prop :=
  Societario.CSC.simpleMaj votosAFavor votosContra

/-- Source: DL 262/1986 [anexo] art. 533 n.º 3 (vigor 2006-06-30). Last admissible day for paying up an increase by new
contributions: the day fixed, which passes from a Sunday or holiday, but never later than five years
after the increase, a limit that does not pass. -/
def ultimoDiaLiberacao533 (a : Aumento) : Date :=
  let maximo := addMonths a.data 60
  if passaFim a.fimLiberacao ≤ maximo then passaFim a.fimLiberacao else maximo

/-- Source: DL 262/1986 [anexo] art. 533 n.º 4 (vigor 2006-06-30). On day `hoje` the company is to be dissolved: it had to increase
the capital and did not reach the minimum in the three years, or did and did not pay it up in time. -/
def aDissolver533 (s : Sociedade533) (hoje : Date) : Bool :=
  deveAumentar533 s &&
    match s.aumento with
    | none => decide (fimPrazoAumento533 < hoje)
    | some a =>
      if a.data ≤ fimPrazoAumento533 ∧ s.minimo ≤ a.novoCapital then
        foraDePrazo (ultimoDiaLiberacao533 a) hoje a.liberado
      else decide (fimPrazoAumento533 < hoje)

/-- Source: DL 262/1986 [anexo] art. 533 n.º 5 (vigor 2006-06-30). Nominal values of quotas or shares agreed under the old law may
stay below the new minimum, until the capital is increased, under this article or for any other reason. -/
def valorNominalAdmissivel533 (nominal minimo : Cents) (conformeLegislacaoAnterior capitalJaAumentado : Bool) : Bool :=
  decide (minimo ≤ nominal) || (conformeLegislacaoAnterior && !capitalJaAumentado)

inductive TipoSociedade where
  | porQuotas
  | anonima
  deriving DecidableEq, Repr

/-- Minimum capital of CSC 201 and 276 n.º 3 in the wording of DL 343/1998 [corpo] 3: 5000 € and 50 000 €. -/
def minimoDL343 : TipoSociedade → Cents
  | .porQuotas => 500000
  | .anonima => 5000000

/-- The amounts of DL 343/1998 apply on `hoje` to a company formed before 1999 (its art. 29 n.º 1): from 2002-01-01, or earlier from
the day its option for the euro took effect. -/
def minimosDL343Aplicaveis (opcaoEuro : Option Date) (hoje : Date) : Bool :=
  decide ((⟨2002, 1, 1⟩ : Date) ≤ hoje) || opcaoEuro.any fun d => decide (d ≤ hoje)

/-- Source: DL 262/1986 [anexo] art. 533 n.º 6 (vigor 2006-06-30). N.º 4 (dissolution) also applies to companies that did not raise
their capital to the minimum of 201 or 276 n.º 3 "na redacção dada pelo Decreto-Lei n.º 343/98". `maiorCapital`: highest capital
the company ever reached. -/
def aDissolver533n6 (t : TipoSociedade) (constituicao : Date) (opcaoEuro : Option Date) (maiorCapital : Cents)
    (hoje : Date) : Bool :=
  decide (constituicao < ⟨1999, 1, 1⟩) && minimosDL343Aplicaveis opcaoEuro hoje && decide (maiorCapital < minimoDL343 t)

/-- FINDING (depends on the reading). If 533 n.º 6 fixes the 1998 wording of 201, on the date of the
snapshot every sociedade por quotas formed before 1999 whose capital `c` never reached 5000 € is to
be dissolved, although a new company may be formed with that same capital, down to 1 € (201 and 219
n.º 3 in force since 2011). -/
theorem finding533_sociedade_antiga (constituicao : Date) (opcao : Option Date) (c : Cents)
    (hc : constituicao < (⟨1999, 1, 1⟩ : Date)) (h1 : 100 ≤ c) (h2 : c < 500000) :
    aDissolver533n6 .porQuotas constituicao opcao c snapshot = true ∧ Societario.CSC.ldaValid [c] := by
  constructor
  · have h : decide ((⟨2002, 1, 1⟩ : Date) ≤ snapshot) = true := by decide
    simp [aDissolver533n6, minimosDL343Aplicaveis, minimoDL343, hc, h, h2]
  · simp [Societario.CSC.ldaValid, Societario.CSC.minQuota, h1]

/-- Source: DL 262/1986 [anexo] art. 538 n.º 1 (vigor 1987-05-21). Quotas redeemed before the entry into force may stay in the balance
sheet as such, whatever the contract says (`_estipulacaoContratual`). -/
def quotaAmortizadaNoBalanco (amortizada : Date) (_estipulacaoContratual : Bool) : Bool :=
  decide (amortizada < entradaEmVigor)

/-- Source: DL 262/1986 [anexo] art. 538 n.º 2 (vigor 1987-05-21). Last day on which a sociedade anónima may keep all the own shares it
held at the entry into force: five years later. -/
def fimConservacao538 : Date := addMonths entradaEmVigor 60

/-- Source: DL 262/1986 [anexo] art. 538 n.º 3 (vigor 1987-05-21). In those five years the board of directors may decide the sale of own
shares to third parties; otherwise this article gives it no such power (general rule: the general meeting, CSC 320). -/
def conselhoPodeDecidirAlienacao538 (aTerceiros : Bool) (data : Date) : Bool :=
  aTerceiros && decide (entradaEmVigor ≤ data) && decide (data ≤ fimConservacao538)

/-- Source: DL 262/1986 [anexo] art. 538 n.º 4 (vigor 1987-05-21). `x` is the nominal value of own shares annulled automatically at the
end of the five years: the part of `proprias` above 10% of the capital, nothing if there is no excess. -/
def Anuladas538 (proprias capital x : Cents) : Prop :=
  (capital < 10 * proprias → 10 * x = 10 * proprias - capital) ∧ (10 * proprias ≤ capital → x = 0)

/-- If the annulment reduces the capital by the same amount, the shares left are exactly 10% of the old capital and so more than 10% of
the new one, the general limit of CSC 317 n.º 2. Measuring the excess on the new capital would require annulling more. -/
theorem leitura538 (proprias capital x : Cents) (h : capital < 10 * proprias) (hx : Anuladas538 proprias capital x) :
    10 * (proprias - x) = capital ∧ ¬ Societario.CSC.ownSharesCapOk (proprias - x) (capital - x) := by
  have := hx.1 h
  unfold Societario.CSC.ownSharesCapOk
  unfold Cents at *
  omega

/-- Source: DL 262/1986 [anexo] art. 540 n.º 1 (vigor 1987-05-21). Day from which 485 n.º 3 applies to reciprocal holdings existing at the
entry into force: the end of the following calendar year. -/
def inicio485 : Date := ⟨entradaEmVigor.y + 1, 12, 31⟩

/-- Source: DL 262/1986 [anexo] art. 540 n.º 1 (vigor 1987-05-21). 485 n.º 3 applies on `hoje` to holdings that existed at the entry into
force if they were still held at the end of 1987. -/
def aplica485 (existiamNaEntradaEmVigor mantidasNoFimDe1987 : Bool) (hoje : Date) : Bool :=
  existiamNaEntradaEmVigor && mantidasNoFimDe1987 && decide (inicio485 ≤ hoje)

/-- Which of two companies `a` and `b` may not exercise the rights of its holding in the other. -/
inductive Impedida where
  | a
  | b
  | regraNaoDesigna
  deriving DecidableEq, Repr

/-- Source: DL 262/1986 [anexo] art. 540 n.º 2 (vigor 1987-05-21). The prohibition hits the holding of lower nominal value, unless both
companies agree otherwise (`acordo`). -/
def impedida540 (nominalA nominalB : Cents) (acordo : Option Impedida) : Impedida :=
  match acordo with
  | some x => x
  | none => if nominalA < nominalB then .a else if nominalB < nominalA then .b else .regraNaoDesigna

/-- Source: DL 262/1986 [anexo] art. 540 n.º 3 (vigor 1987-05-21). Holdings existing at the entry into force count, with later ones, for
the 10% of the capital of 485. -/
def atinge10PorCento540 (existentes posteriores capital : Cents) : Prop :=
  capital ≤ 10 * (existentes + posteriores)

/-- Source: DL 262/1986 [anexo] art. 541 (vigor 1987-05-21). Art. 490 (squeeze-out, from 90% of the capital) does not apply if the 90%
holding already existed at the entry into force. Capital figures at that date and now, joint holdings of 490 n.º 1 included. -/
def aplica490 (participacaoEm1986 capitalEm1986 participacao capital : Cents) : Prop :=
  90 * capital ≤ 100 * participacao ∧ ¬ (90 * capitalEm1986 ≤ 100 * participacaoEm1986)

end Law.Acts.DL_262_1986.P010
