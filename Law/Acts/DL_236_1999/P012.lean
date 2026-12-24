import Law.Common
import Law.Prazos.Counting

/-!
# DL 236/1999 (Estatuto dos Militares das Forças Armadas): transitional articles and Livro I/II provisions

## Validity
DL 90/2015 [decreto] art. 23 a) revoked DL 236/1999 from 2015-07-01 (art. 24), except arts. 9-A
n.ºs 1 to 3 and 5, 11 to 14, 16 and 18 to 28 of the decree. This module formalizes the text before
the revocation.
* Kept: decree arts. 9-A (except n.º 4), 14, 19, 25 and 27.
* Revoked: decree arts. 3, 4, 9, 9-A n.º 4, 10, 17 and 29, and all the articles of the annex.
* Transitional rules of DL 90/2015 [decreto]: art. 9 n.ºs 1 to 3 of DL 236/99 still applies to
  those already in reforma on 2015-07-01, with a new ceiling (art. 17); annex art. 121 n.º 4
  stayed in force until 2016-12-31 for those who completed 20 years of military service between
  2006-01-01 and 2015-07-01 (art. 9 n.º 1).

## Articles formalized
Decree (ctx `decreto`): 3 (gradual passage to the reserve), 4 (counting of overtakings), 9 (complemento de pensão),
9-A, 10, 19 n.º 3-5, 25 (transitional promotions), 14 (minimum times for sargentos), 17 (graduation as
segundo-sargento), 27 (Air Force sargentos from the paratroopers), 29 (entry into force of the quadros especiais).
Annex (ctx `anexo`): 5 n.º 2, 46, 84, 94, 97, 98, 100 n.º 2, 101, 104, 105, 121, 147, 148.

## Modelling choices and readings
* Facts left to judgment (junta médica "não esteja em condições", "razões justificadas e fundamentadas", "imperiosa
  necessidade de serviço", the general and special promotion conditions) are `Bool` inputs.
* Art. 3: "tenham completado ou venham a completar [em 2001] os tempos ... acrescidos de quatro anos" is read
  cumulatively: in year Y the military passes if the time completed beyond the art. 155 n.º 1 times is at least the
  extra years of that year (4, 2, 0). Years before 2001 are outside the article (no rule).
  The fixed date 31 December exists only up to 2003 (n.º 2: "até ao ano 2003", inclusive).
* Art. 9: all amounts in cents; the quota is a rate in milli-percent, so the reference remuneration is kept in exact
  units of 10⁻⁵ cent (`× (100000 - quota)`) and compared without rounding. "Até ao mês em que complete 70 anos" is
  inclusive of that month; from the following month n.º 3 applies. n.º 4 and 5 are read as extending the persons
  covered to the same formula (they need no separate ingress-before-1990 test).
  n.º 6 (who pays; budget entry) is not encoded.
* Art. 10, 25, 19: the quantity of years is the accumulated effective service; "até 31 de Dezembro de 2001" is
  inclusive. "Colocados à direita" is an input Bool. In n.º 4 only the time condition is waived; general and special
  conditions are still required.
* Art. 14: the effective limit year for the admission to a course is 2005, or the year fixed by portaria, never beyond
  2010 (n.º 3).
* Art. 46 n.º 3-4: the 15 % increase applies only for arts. 152 and 159, and not in the case of art. 207 n.º 6;
  "regime mais favorável" is read as the larger of the two percentages (not cumulative). Rounding: floor.
* Art. 97: relatives in the collateral line of 1st degree do not exist; degrees 4 and beyond (e.g. primos) get nothing.
* Art. 104: periods are counted in calendar days from the start day (`start + 15`); the Estatuto does not say that
  the CPA counting rules apply and none is imposed. "Decorrido o prazo" means more than 15 days elapsed.
* Art. 105 n.º 4: the extension is read as any extension up to 60 days in total, only when duly grounded.
  n.º 3 (addressee of the appeal) is organisational and left out.
* Art. 121: n.º 1 is a general pointer; n.º 7 refers to other legislation; neither is encoded. n.º 6: the
  authorised amount is read as lying between one third and the full reserve remuneration.
* Art. 147 n.º 2: consecutive impediments with a gap of fewer than 30 days (days strictly in between) form one chain;
  the chain counts as a continuous span (gap days included). "Excede 12 meses" is `addMonths start 12 ≤ end`.
  Periods must be given in chronological order.
* Art. 148: months of inactivity are whole months; "decorridos 48 meses" is `≥ 48`, "até ao máximo de seis anos"
  is `≤ 72`. If the junta has pronounced, art. 148 n.º 1 does not apply.
  n.º 2 (criminal/disciplinary effects "previstos na lei") only points elsewhere.

## Findings
None.

## Left out
Art. 3 n.º 1 on the substance of the art. 155 times (in the Estatuto), art. 9 n.º 6, art. 19 n.º 1-2, art. 27 n.º 3's
start of the three-year clock (the text does not give it, so it is an input), art. 100 n.º 1, art. 105 n.º 3.
-/

namespace Law.Acts.DL_236_1999.P012

open Law

/-! ## Decree, art. 3 -/

/-- Source: DL 236/1999 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Extra years beyond the art. 155 times required in a
given year (4 in 2001, 2 in 2002, 0 from 2003); `none` before 2001. -/
def extraAnos (ano : Nat) : Option Nat :=
  if ano < 2001 then none
  else if ano = 2001 then some 4
  else if ano = 2002 then some 2
  else some 0

/-- Source: DL 236/1999 [decreto] art. 3 n.º 1 a)-c) and n.º 3 (vigor 1900-01-01). A military passes to the reserve in
`ano` if the time beyond the art. 155 n.º 1 times is at least the extra years of that year, or (only for 2001 and
2002) he meets some art. 155 condition, requests it and it is granted. -/
def passaReserva (ano excesso : Nat) (condicaoArt155 requereu deferido : Bool) : Bool :=
  (match extraAnos ano with
    | none => false
    | some k => decide (k ≤ excesso))
  || ((ano = 2001 || ano = 2002) && condicaoArt155 && requereu && deferido)

/-- Source: DL 236/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Date of the transition up to 2003: 31 December of
the year; later years have no fixed date. -/
def dataTransicao (ano : Nat) : Option Date :=
  if 2001 ≤ ano ∧ ano ≤ 2003 then some ⟨ano, 12, 31⟩ else none

theorem extraAnos_antitono {a b k₁ k₂ : Nat} (h : a ≤ b)
    (h1 : extraAnos a = some k₁) (h2 : extraAnos b = some k₂) : k₂ ≤ k₁ := by
  unfold extraAnos at h1 h2
  by_cases a1 : a < 2001 <;> by_cases a2 : a = 2001 <;> by_cases a3 : a = 2002 <;>
  by_cases b1 : b < 2001 <;> by_cases b2 : b = 2001 <;> by_cases b3 : b = 2002 <;>
  simp [a1, a2, a3, b1, b2, b3] at h1 h2 <;> omega

theorem sem_requerimento_exige_tempo (excesso : Nat) :
    passaReserva 2001 excesso true false false = decide (4 ≤ excesso) := by
  simp [passaReserva, extraAnos]

/-- From 2003 on, anyone who completed the times passes, and there is no fixed date after 2003. -/
theorem desde2003_basta_completar (ano excesso : Nat) (h : 2003 ≤ ano) :
    passaReserva ano excesso false false false = true := by
  unfold passaReserva extraAnos
  have : ¬ ano < 2001 := by omega
  have : ¬ ano = 2001 := by omega
  have : ¬ ano = 2002 := by omega
  simp [*]

theorem sem_data_apos_2003 (ano : Nat) (h : 2004 ≤ ano) : dataTransicao ano = none := by
  unfold dataTransicao; simp; omega

/-! ## Decree, art. 4 -/

/-- Source: DL 236/1999 [decreto] art. 4 (vigor 1900-01-01). The counting of overtakings starts on 1 January of the
year after the diploma entered into force. -/
def inicioContagemUltrapassagens (anoEntradaVigor : Nat) : Date := ⟨anoEntradaVigor + 1, 1, 1⟩

/-- Source: DL 236/1999 [decreto] art. 4 (vigor 1900-01-01). A military who meets (or will meet) the art. 190
conditions up to 31 December 2000 may request the reserve and, if the request is granted, passes. -/
def reservaArt190Antecipada (dataCondicoes : Date) (requereu deferido : Bool) : Bool :=
  decide (dataCondicoes ≤ ⟨2000, 12, 31⟩) && requereu && deferido

/-! ## Decree, art. 9 -/

/-- Inputs of the complemento de pensão (cents; `quota` in milli-percent). -/
structure Pensao where
  ingressoAntes1990 : Bool
  abrangidoArt159ab : Bool   -- n.º 1: art. 159 n.º 1 a) and b) of the Estatuto applied
  abrangidoArt12e13 : Bool   -- n.º 4: regime of arts. 12 and 13 of DL 34-A/90
  reformadoArt174bc : Bool   -- n.º 5: retired under art. 174 b) or c)
  pensaoReforma : Int
  remuneracaoReserva : Int -- hypothetical reserve remuneration at the general age limit
  quota : Int               -- percentage of the quota for aposentação and sobrevivência

/-- Source: DL 236/1999 [decreto] art. 9 n.º 1, 4 and 5 (vigor 2008-07-28). Who is entitled to the formula. -/
def Pensao.elegivel (p : Pensao) : Bool :=
  (p.ingressoAntes1990 && p.abrangidoArt159ab) || p.abrangidoArt12e13 || p.reformadoArt174bc

/-- Reference remuneration after deducting the quota, in units of 10⁻⁵ cent. -/
def Pensao.referencia (p : Pensao) : Int := p.remuneracaoReserva * (100000 - p.quota)

/-- Source: DL 236/1999 [decreto] art. 9 n.º 1 (vigor 2008-07-28). The monthly complement (units of 10⁻⁵ cent) is the
difference when the pension is below the reference remuneration, otherwise zero. -/
def Pensao.complemento (p : Pensao) : Int :=
  if p.elegivel = true ∧ p.pensaoReforma * 100000 < p.referencia
  then p.referencia - p.pensaoReforma * 100000 else 0

/-- Source: DL 236/1999 [decreto] art. 9 n.º 2 and 3 (vigor 2008-07-28). Complement in month `mes` (absolute month
index): up to and including the month of the 70th birthday it is the n.º 1 complement; afterwards the pension is
recalculated on the reserve remuneration (`novaPensao`) and the complement is the shortfall of the current pension
against it. -/
def complementoNoMes (p : Pensao) (mes mes70 : Nat) (novaPensao : Int) : Int :=
  if mes ≤ mes70 then p.complemento
  else if p.elegivel = true ∧ p.pensaoReforma < novaPensao then novaPensao - p.pensaoReforma else 0

theorem complemento_nao_negativo (p : Pensao) (h : p.quota ≤ 100000) (hr : 0 ≤ p.remuneracaoReserva) :
    0 ≤ p.complemento := by
  unfold Pensao.complemento
  split
  · rename_i hc; have h2 : p.pensaoReforma * 100000 < p.referencia := hc.2; omega
  · omega

theorem sem_complemento_se_pensao_suficiente (p : Pensao) (h : p.referencia ≤ p.pensaoReforma * 100000) :
    p.complemento = 0 := by
  unfold Pensao.complemento
  split
  · rename_i hc; have h2 : p.pensaoReforma * 100000 < p.referencia := hc.2; omega
  · rfl

theorem complemento_apos70_nao_negativo (p : Pensao) (mes mes70 : Nat) (n : Int)
    (h : p.quota ≤ 100000) (hr : 0 ≤ p.remuneracaoReserva) :
    0 ≤ complementoNoMes p mes mes70 n := by
  unfold complementoNoMes
  split
  · exact complemento_nao_negativo p h hr
  · split
    · rename_i hc; have h2 := hc.2; omega
    · omega

/-! ## Decree, art. 9-A -/

/-- Source: DL 236/1999 [decreto] art. 9-A n.º 1 (vigor 2009-03-09). Promotion to sargento-ajudante: active
sargento, general and special conditions met, and at least 15 years in the rank of primeiro-sargento by
31 December 2008. -/
def promovidoAjudante9A (ativoEfetividade condicoesGerais condicoesEspeciais : Bool) (anosPrimeiroSargento : Nat) :
    Bool :=
  ativoEfetividade && condicoesGerais && condicoesEspeciais && decide (15 ≤ anosPrimeiroSargento)

/-- Source: DL 236/1999 [decreto] art. 9-A n.º 2 (vigor 2009-03-09). Seniority of those promoted. -/
def antiguidade9A : Date := ⟨2008, 12, 31⟩

/-- Regime under which a promotion takes place. -/
inductive Regime | presenteDiploma | geral
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [decreto] art. 9-A n.º 3 (vigor 2009-03-09). If a vacancy arises on the same date as the
conditions are met, this diploma's regime prevails. -/
def regime9A (vagaNaMesmaData : Bool) : Regime := if vagaNaMesmaData then .presenteDiploma else .geral

/-- Source: DL 236/1999 [decreto] art. 9-A n.º 5 (vigor 2009-03-09). Those promoted are supernumerary until promoted
to the next rank. -/
def supranumerario9A (promovidoPorArt9A promovidoAoPostoImediato : Bool) : Bool :=
  promovidoPorArt9A && !promovidoAoPostoImediato

theorem regime9A_prevalece : regime9A true = .presenteDiploma := rfl

theorem quinzeAnos_limiar (a b c : Bool) :
    promovidoAjudante9A true true true 14 = false ∧ promovidoAjudante9A true true true 15 = true := by
  simp [promovidoAjudante9A]

/-! ## Decree, art. 10 -/

/-- Naval classes of art. 10 n.º 1. -/
inductive ClasseNaval | AN | EMQ | EM | FZ | SE | outra
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Promotion of capitães-tenentes of the listed
classes in the permanent cadres with at least 18 years of accumulated effective service as primeiro-tenente and
capitão-tenente completed by 31 December 2001. -/
def promovidoCapitaoFragata (classe : ClasseNaval) (quadroPermanente condicoes : Bool)
    (anosAcumulados : Nat) (dataConclusao : Date) : Bool :=
  decide (classe ≠ .outra) && quadroPermanente && condicoes && decide (18 ≤ anosAcumulados)
    && decide (dataConclusao ≤ ⟨2001, 12, 31⟩)

/-- Seniority rule shared by art. 10 n.º 3 and art. 25 n.º 2: the date on which the required time is completed, or
1 January 1999 if completed by then. -/
def antiguidadeTransitoria (dataCompleta : Date) : Date :=
  if dataCompleta ≤ ⟨1999, 1, 1⟩ then ⟨1999, 1, 1⟩ else dataCompleta

/-- Source: DL 236/1999 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Seniority as capitão-de-fragata. -/
def antiguidadeCapitaoFragata (dataCompleta : Date) : Date := antiguidadeTransitoria dataCompleta

/-- Source: DL 236/1999 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Supernumerary until promoted to the next rank. -/
def supranumerario10 (promovidoPorN1 promovidoAoImediato : Bool) : Bool := promovidoPorN1 && !promovidoAoImediato

/-- Source: DL 236/1999 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Capitães-tenentes to the right of a promoted officer of the same class are also promoted, even without
the accumulated time (other conditions still required). -/
def promovidoPorDireita10 (mesmaClasse aDireita condicoes : Bool) : Bool := mesmaClasse && aDireita && condicoes

theorem antiguidade_nunca_antes_1999 (d : Date) : ⟨1999, 1, 1⟩ ≤ antiguidadeTransitoria d ∨ d ≤ ⟨1999, 1, 1⟩ := by
  unfold antiguidadeTransitoria
  split
  · right; assumption
  · left; rename_i h; exact Nat.le_of_lt (Nat.lt_of_not_le h)

theorem antiguidade_apos_1999_e_data_conclusao (d : Date) (h : ¬ d ≤ ⟨1999, 1, 1⟩) :
    antiguidadeTransitoria d = d := by
  unfold antiguidadeTransitoria; simp [h]

theorem tempo_17_anos_nao_basta (c : ClasseNaval) (d : Date) (h : c ≠ .outra) :
    promovidoCapitaoFragata c true true 17 d = false := by
  simp [promovidoCapitaoFragata]

/-! ## Decree, art. 14 -/

/-- Rank of sargentos. -/
inductive PostoSargento | segundo | primeiro | ajudante | chefe | mor
  deriving DecidableEq, Repr

def PostoSargento.ordem : PostoSargento → Nat
  | .segundo => 0 | .primeiro => 1 | .ajudante => 2 | .chefe => 3 | .mor => 4

/-- Source: DL 236/1999 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Minimum (years in the previous rank, years of
effective service in the category) for promotion to the target rank, in classes fed only by QP praças. -/
def tempoMinimo14 : PostoSargento → Option (Nat × Nat)
  | .mor => some (2, 15)
  | .chefe => some (3, 11)
  | _ => none

/-- Source: DL 236/1999 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Last year of admission to the course for which
the art. 14 times apply: 2005, extendable by portaria up to 2010. -/
def limiteAnoCurso (portaria : Option Nat) : Nat :=
  match portaria with
  | none => 2005
  | some y => if y ≤ 2010 then max y 2005 else 2010

/-- Source: DL 236/1999 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The art. 14 times apply to those who had already
entered the sargento category of the QP at the entry into force, or who by the limit year are admitted to a sargento
training course; for others the statutory times apply. -/
def aplicaTempos14 (jaSargentoQP : Bool) (anoAdmissaoCurso : Nat) (portaria : Option Nat) : Bool :=
  jaSargentoQP || decide (anoAdmissaoCurso ≤ limiteAnoCurso portaria)

/-- Source: DL 236/1999 [decreto] art. 14 n.º 1 and 2 (vigor 1900-01-01). Special minimum-time condition for the
target rank under art. 14 (true when it does not apply or the rank has no such time). -/
def condicaoTempo14 (classeSoPracasQP : Bool) (alvo : PostoSargento) (aplica : Bool)
    (anosPostoAnterior anosServicoCategoria : Nat) : Bool :=
  if classeSoPracasQP && aplica then
    match tempoMinimo14 alvo with
    | some (a, b) => decide (a ≤ anosPostoAnterior) && decide (b ≤ anosServicoCategoria)
    | none => true
  else true

theorem limite_curso_entre_2005_e_2010 (p : Option Nat) : 2005 ≤ limiteAnoCurso p ∧ limiteAnoCurso p ≤ 2010 := by
  unfold limiteAnoCurso
  split <;> (try split) <;> omega

theorem sargento_mor_exige_15_anos (a : Nat) :
    condicaoTempo14 true .mor true a 14 = false := by
  simp [condicaoTempo14, tempoMinimo14]

/-! ## Decree, art. 17 -/

/-- Source: DL 236/1999 [decreto] art. 17 (vigor 1900-01-01). Pupils of sargento courses longer than two years
(24 months) are graduated segundo-sargento after passing the 2nd year, while no own legislation has been published. -/
def graduadoSegundoSargento (duracaoCursoMeses : Nat) (concluiu2Ano legislacaoPropriaPublicada : Bool) : Bool :=
  decide (24 < duracaoCursoMeses) && concluiu2Ano && !legislacaoPropriaPublicada

theorem curso_de_dois_anos_nao_gradua (c l : Bool) : graduadoSegundoSargento 24 c l = false := by
  simp [graduadoSegundoSargento]

/-! ## Decree, art. 19 -/

/-- Source: DL 236/1999 [decreto] art. 19 n.º 3 (vigor 1900-01-01). In the QTS, promotion to tenente-coronel is by
choice, and the CEME may by despacho dispense the minimum time in the rank. -/
def dispensaTempoMinimoQTS (despachoCEME : Bool) (tempoCumprido : Bool) : Bool := despachoCEME || tempoCumprido

/-- Source: DL 236/1999 [decreto] art. 19 n.º 4 and 5 (vigor 1900-01-01). Capitães of the QTS promoted up to
31 December 2001, within the quantities fixed by the CEME, with 18 years of accumulated effective service as
capitão and tenente by that date; they are supernumerary until the next rank (n.º 5, second component). -/
def promovidoCapitaoQTS (condicoes dentroQuantitativoCEME : Bool) (anosAcumulados : Nat) (dataConclusao : Date) :
    Bool :=
  condicoes && dentroQuantitativoCEME && decide (18 ≤ anosAcumulados) && decide (dataConclusao ≤ ⟨2001, 12, 31⟩)

/-- Source: DL 236/1999 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Supernumerary until promotion to the next rank. -/
def supranumerarioQTS (promovidoPorN4 promovidoAoImediato : Bool) : Bool := promovidoPorN4 && !promovidoAoImediato

/-! ## Decree, art. 25 -/

/-- Source: DL 236/1999 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Promotion of majores and sargentos-ajudantes of
the listed cadres with a total of 18 years in the current and previous rank by 31 December 2001. -/
def promovidoArt25 (quadroAbrangido condicoes : Bool) (anosPostoAtualEAnterior : Nat) (dataConclusao : Date) : Bool :=
  quadroAbrangido && condicoes && decide (18 ≤ anosPostoAtualEAnterior) && decide (dataConclusao ≤ ⟨2001, 12, 31⟩)

/-- Source: DL 236/1999 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Seniority as tenente-coronel or sargento-chefe. -/
def antiguidadeArt25 (dataCompleta : Date) : Date := antiguidadeTransitoria dataCompleta

/-- Source: DL 236/1999 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Supernumerary until the next rank. -/
def supranumerarioArt25 (promovidoPorArt25 promovidoAoImediato : Bool) : Bool :=
  promovidoPorArt25 && !promovidoAoImediato

/-- Source: DL 236/1999 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Those to the right of a promoted military of the
same specialty are also promoted, with the same date, without the accumulated-time condition. -/
def promovidoPorDireita25 (mesmaEspecialidade aDireita condicoes : Bool) : Bool :=
  mesmaEspecialidade && aDireita && condicoes

theorem art25_17_anos_nao_basta (q c : Bool) (d : Date) : promovidoArt25 q c 17 d = false := by
  simp [promovidoArt25]

/-! ## Decree, art. 27 -/

/-- Source: DL 236/1999 [decreto] art. 27 n.º 2 and 4 (vigor 1900-01-01). A sargento who entered the QP under n.º 2
enters as segundo-sargento and cannot rise above primeiro-sargento. -/
def postoPermitido27 (ingressouPorN2 : Bool) (p : PostoSargento) : Bool :=
  !ingressouPorN2 || decide (p.ordem ≤ PostoSargento.primeiro.ordem)

/-- Source: DL 236/1999 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Ingress in the QP, in the quadro especial de
amanuenses, requires the special promotion course passed with success; the entry rank is segundo-sargento. -/
def ingressoAmanuenses (regressadoParaquedistas contratoProrrogavel cursoAprovado : Bool) :
    Option PostoSargento :=
  if regressadoParaquedistas && contratoProrrogavel && cursoAprovado then some .segundo else none

/-- Source: DL 236/1999 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The last special course must be held within three
years (years since the creation of the quadro, an input); after it the quadro is extinct by cancelled admissions. -/
def ultimoCursoNoPrazo (anosDesdeCriacao : Nat) : Bool := decide (anosDesdeCriacao ≤ 3)

/-- Source: DL 236/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). They keep their rank while serving, and the
reserve and retirement regimes of the QP apply. -/
def mantemPosto27 (p : PostoSargento) : PostoSargento := p

theorem amanuenses_teto_primeiro (p : PostoSargento) :
    postoPermitido27 true p = true ↔ p = .segundo ∨ p = .primeiro := by
  cases p <;> simp [postoPermitido27, PostoSargento.ordem]

/-! ## Decree, art. 29 -/

/-- Source: DL 236/1999 [decreto] art. 29 (vigor 1900-01-01). The quadros especiais of arts. 248 and 277 enter into
force one year after the start of the diploma's effects. -/
def entradaVigorQuadrosEspeciais (inicio : Date) : Date := Law.Prazos.addMonths inicio 12

theorem quadros_um_ano_depois (d : Date) (h1 : 1 ≤ d.m) (h2 : d.m ≤ 12) :
    (entradaVigorQuadrosEspeciais d).y = d.y + 1 ∧ (entradaVigorQuadrosEspeciais d).m = d.m := by
  unfold entradaVigorQuadrosEspeciais Law.Prazos.addMonths
  simp
  omega

/-! ## Annex, art. 5 -/

/-- Source: DL 236/1999 [anexo] art. 5 n.º 2 (vigor 2003-09-04). Service in RV lasts 12 months. -/
def duracaoRVMeses : Nat := 12

/-! ## Annex, art. 46 -/

/-- Source: DL 236/1999 [anexo] art. 46 n.º 1 and 2 (vigor 2006-01-01). Whether a period counts as effective service:
service in the Armed Forces, in military functions outside them, or expressly provided; excluded if without
remuneration entitlement, serving presídio/prisão militar, or excluded by disciplinary law. -/
def contaServicoEfetivo (servicoFAouFuncoesMilitares expressamentePrevisto : Bool)
    (semDireitoRemuneracao penaPresidioOuPrisao excluidoDisciplinar : Bool) : Bool :=
  (servicoFAouFuncoesMilitares || expressamentePrevisto)
    && !(semDireitoRemuneracao || penaPresidioOuPrisao || excluidoDisciplinar)

/-- Purposes for which service time may be increased. -/
inductive FimTempo | art152 | art159 | art207n6 | outro
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 46 n.º 3 and 4 (vigor 2006-01-01). Percentage (milli-percent) applied to the
service time: 15 % for the purposes of arts. 152 and 159 (not in the art. 207 n.º 6 case), not cumulative with the
special-law percentage, the more favourable applying. -/
def percentagemAumento (fim : FimTempo) (especial : Int) : Int :=
  match fim with
  | .art152 | .art159 => max 15000 especial
  | _ => 0

/-- Source: DL 236/1999 [anexo] art. 46 n.º 3 and 4 (vigor 2006-01-01). Service time (days) after the increase, floor. -/
def tempoAumentado (dias : Nat) (fim : FimTempo) (especial : Int) : Int :=
  dias + (dias * percentagemAumento fim especial) / 100000

theorem aumento_minimo_15 (fim : FimTempo) (e : Int) (h : fim = .art152 ∨ fim = .art159) :
    15000 ≤ percentagemAumento fim e := by
  unfold percentagemAumento
  rcases h with rfl | rfl <;> simp [Int.le_max_left]

theorem sem_aumento_art207n6 (d : Nat) (e : Int) : tempoAumentado d .art207n6 e = d := by
  simp [tempoAumentado, percentagemAumento]

theorem nao_cumulativo (fim : FimTempo) (e : Int) (h : fim = .art152) :
    percentagemAumento fim e ≤ max 15000 e := by
  subst h; simp [percentagemAumento]

/-! ## Annex, art. 84 -/

/-- Source: DL 236/1999 [anexo] art. 84 n.º 2 (vigor 1900-01-01). A periodic evaluation period must not exceed one
year (12 months). Extraordinary evaluations (n.º 3) have no bound here. -/
def periodoAvaliacaoPeriodicaValido (meses : Nat) : Bool := decide (meses ≤ 12)

/-! ## Annex, art. 94 -/

/-- Source: DL 236/1999 [anexo] art. 94 n.º 3 (vigor 2003-09-04). Leave may only be granted to those with at least six
months of service effectively rendered. -/
def podeConcederFerias (mesesServicoEfetivo : Nat) : Bool := decide (6 ≤ mesesServicoEfetivo)

/-- Source: DL 236/1999 [anexo] art. 94 n.º 2 (vigor 2003-09-04). Leave may be interrupted only for imperious need of
service or exceptional reasons. -/
def podeInterromperFerias (imperiosaNecessidadeServico motivoExcepcional : Bool) : Bool :=
  imperiosaNecessidadeServico || motivoExcepcional

/-! ## Annex, art. 97 -/

/-- Line of kinship (parentesco or afinidade). -/
inductive Linha | conjuge | recta | colateral
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 97 n.º 1 (vigor 1900-01-01). Days of leave for a death: 5 for spouse and 1st
degree in the direct line, 2 for other degrees in the direct line and 2nd and 3rd degree collateral; none otherwise. -/
def diasFalecimento (linha : Linha) (grau : Nat) : Nat :=
  match linha with
  | .conjuge => 5
  | .recta => if grau = 1 then 5 else if 2 ≤ grau then 2 else 0
  | .colateral => if grau = 2 ∨ grau = 3 then 2 else 0

/-- Source: DL 236/1999 [anexo] art. 97 n.º 2 (vigor 1900-01-01). Proof of death may be demanded only at the moment of
reporting back to service. -/
def provaPodeSerExigida (noActoDeApresentacao : Bool) : Bool := noActoDeApresentacao

theorem primos_sem_licenca : diasFalecimento .colateral 4 = 0 := by decide

theorem diasFalecimento_le_5 (l : Linha) (g : Nat) : diasFalecimento l g ≤ 5 := by
  unfold diasFalecimento
  cases l <;> simp <;> split <;> (try split) <;> omega

theorem colateral_3_grau_dois_dias : diasFalecimento .colateral 3 = 2 := by decide

/-! ## Annex, art. 98 -/

/-- Source: DL 236/1999 [anexo] art. 98 (vigor 1900-01-01). Marriage leave lasts 11 consecutive business days. -/
def diasUteisCasamento : Nat := 11

/-- Source: DL 236/1999 [anexo] art. 98 a) and b) (vigor 1900-01-01). The request must be made at least 15 days before
the start; the marriage is confirmed by a certidão for the individual file. -/
def licencaCasamentoRegular (antecedenciaDias : Nat) (certidaoJunta : Bool) : Bool :=
  decide (15 ≤ antecedenciaDias) && certidaoJunta

/-! ## Annex, art. 100 -/

/-- Source: DL 236/1999 [anexo] art. 100 n.º 2 (vigor 1900-01-01). Notice of at least 30 days to the superior about the
possible paternity leave. -/
def avisoPaternidadeTempestivo (antecedenciaDias : Nat) : Bool := decide (30 ≤ antecedenciaDias)

/-! ## Annex, art. 101 -/

/-- Source: DL 236/1999 [anexo] art. 101 (vigor 1900-01-01). Maximum days of leave: up to 10 consecutive days when the
habitual residence changes by transfer or deslocamento. -/
def maxDiasTransferencia (mudouResidenciaPorTransferencia : Bool) : Nat :=
  if mudouResidenciaPorTransferencia then 10 else 0

/-! ## Annex, art. 104 -/

/-- Source: DL 236/1999 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Day (as a day number) from which the 15 days of the
reclamação run: last mandatory publication; otherwise notification if made; otherwise knowledge. -/
def inicioReclamacao (publicacaoObrigatoria : Bool) (ultimaPublicacao : Nat) (notificacao : Option Nat)
    (conhecimento : Nat) : Nat :=
  if publicacaoObrigatoria then ultimaPublicacao
  else match notificacao with
    | some n => n
    | none => conhecimento

/-- Source: DL 236/1999 [anexo] art. 104 n.º 1 (vigor 1900-01-01). The reclamação is on time if filed within 15 days
of the start. -/
def reclamacaoTempestiva (inicio apresentacao : Nat) : Bool := decide (inicio ≤ apresentacao ∧ apresentacao ≤ inicio + 15)

/-- Source: DL 236/1999 [anexo] art. 104 n.º 2 and 3 (vigor 1900-01-01). Tacitly rejected when no decision was taken
and more than 15 days have elapsed since the reclamação. -/
def reclamacaoTacitamenteIndeferida (diasDecorridos : Nat) (decidida : Bool) : Bool :=
  !decidida && decide (15 < diasDecorridos)

/-- Source: DL 236/1999 [anexo] art. 104 n.º 4 (vigor 1900-01-01). A reclamação of an act not subject to contentious
appeal suspends the deadline of the necessary hierarchical appeal. -/
def suspendePrazoRecursoNecessario (atoInsuscetivelRecursoContencioso : Bool) : Bool :=
  atoInsuscetivelRecursoContencioso

theorem publicacao_prevalece (u c : Nat) (n : Option Nat) : inicioReclamacao true u n c = u := by
  simp [inicioReclamacao]

theorem tacito_so_apos_15 (d : Nat) (h : d ≤ 15) : reclamacaoTacitamenteIndeferida d false = false := by
  simp [reclamacaoTacitamenteIndeferida]; omega

/-! ## Annex, art. 105 -/

/-- Source: DL 236/1999 [anexo] art. 105 n.º 1 (vigor 2003-09-04). The hierarchical appeal is necessary when the act
is not subject to contentious appeal, otherwise optional. -/
def recursoNecessario (atoInsuscetivelRecursoContencioso : Bool) : Bool := atoInsuscetivelRecursoContencioso

/-- Source: DL 236/1999 [anexo] art. 105 n.º 2 (vigor 2003-09-04). Deadline in days: 15 for the necessary appeal;
the optional one has the period of the contentious appeal (`prazoContencioso`, an input). -/
def prazoInterposicao (necessario : Bool) (prazoContencioso : Nat) : Nat :=
  if necessario then 15 else prazoContencioso

/-- Source: DL 236/1999 [anexo] art. 105 n.º 4 (vigor 2003-09-04). Decision period in days: 30 from receipt,
extendable up to a total of 60 in duly grounded cases. -/
def prazoDecisaoRecurso (prorrogacaoDias : Nat) (fundamentada : Bool) : Nat :=
  30 + (if fundamentada then min prorrogacaoDias 30 else 0)

/-- Source: DL 236/1999 [anexo] art. 105 n.º 5 (vigor 2003-09-04). Tacit rejection when no express decision within
the period. -/
def recursoTacitamenteIndeferido (diasDesdeRececao prazo : Nat) (decisaoExpressa : Bool) : Bool :=
  !decisaoExpressa && decide (prazo < diasDesdeRececao)

/-- Authors of acts. -/
inductive Autor | cemgfa | cemRamo | outro
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 105 n.º 6 (vigor 2003-09-04). No hierarchical appeal from decisions of the
CEMGFA and of the CEM of the branches. -/
def cabeRecursoHierarquico (autor : Autor) : Bool := autor == .outro

theorem prazo_decisao_entre_30_e_60 (d : Nat) (f : Bool) : 30 ≤ prazoDecisaoRecurso d f ∧ prazoDecisaoRecurso d f ≤ 60 := by
  unfold prazoDecisaoRecurso
  split <;> omega

theorem sem_fundamentacao_30 (d : Nat) : prazoDecisaoRecurso d false = 30 := by
  simp [prazoDecisaoRecurso]

/-! ## Annex, art. 121 -/

/-- Source: DL 236/1999 [anexo] art. 121 n.º 2 (vigor 2006-01-01). Reserve remuneration under art. 153 a) or c): equal
to the active remuneration of the same rank and scale, plus the supplements extended to the reserve. -/
def remuneracaoReservaN2 (remuneracaoAtivo suplementos : Int) : Int := remuneracaoAtivo + suplementos

/-- Source: DL 236/1999 [anexo] art. 121 n.º 4 (vigor 2006-01-01). Under art. 152 n.º 1 b) the right to remuneration
lasts only while the reserve situation lasts. -/
def mantemRemuneracaoN4 (emReserva : Bool) : Bool := emReserva

/-- Source: DL 236/1999 [anexo] art. 121 n.º 5 (vigor 2006-01-01). Years of service to be completed in the reserve
while in effective service: only for those passing under art. 153 a) or art. 155, for reasons not imputable to them,
with fewer than 36 years; independent of the ministerial quantum. -/
def anosACompletarReserva (viaArt153aOuArt155 : Bool) (imputavel : Bool) (anosServico : Nat) : Nat :=
  if viaArt153aOuArt155 && !imputavel then 36 - anosServico else 0

/-- Source: DL 236/1999 [anexo] art. 121 n.º 3 (vigor 2006-01-01). Those passing under art. 153 b) or d) receive the
suplemento da condição militar and other extended supplements, computed on rank, scale and the percentage for time of
service. -/
def suplementoReservaN3 (viaArt153bOud : Bool) (suplementoBase : Int) (percentagemTempo : Int) : Int :=
  if viaArt153bOud then suplementoBase * percentagemTempo / 100000 else 0

/-- Source: DL 236/1999 [anexo] art. 121 n.º 6 (vigor 2006-01-01). Reserve remuneration of a military allowed to
perform public functions: if the pay of those functions exceeds the reserve remuneration, it is reduced to a third,
unless the Prime Minister authorises a higher amount up to the full remuneration. -/
def remuneracaoReservaComFuncoes (reserva vencimento : Int) (autorizado : Option Int) : Int :=
  if reserva < vencimento then
    match autorizado with
    | none => reserva / 3
    | some a => max (reserva / 3) (min a reserva)
  else reserva

theorem reserva_funcoes_limites (r v : Int) (a : Option Int) (hr : 0 ≤ r) :
    r / 3 ≤ remuneracaoReservaComFuncoes r v a ∧ remuneracaoReservaComFuncoes r v a ≤ r := by
  unfold remuneracaoReservaComFuncoes
  split
  · split <;> omega
  · omega

theorem reserva_36_anos (v : Bool) (n : Nat) (h : n ≤ 36) :
    anosACompletarReserva v false n + n = if v then 36 else n := by
  unfold anosACompletarReserva
  cases v <;> simp <;> omega

/-! ## Annex, art. 147 -/

/-- Merge chronologically ordered impediment periods whose gap (days strictly between) is under 30 days. -/
def fundir : Date × Date → List (Date × Date) → List (Date × Date)
  | cur, [] => [cur]
  | cur, p :: ps =>
    if p.1.toDays - cur.2.toDays - 1 < 30 then
      fundir (cur.1, if cur.2 < p.2 then p.2 else cur.2) ps
    else cur :: fundir p ps

/-- Source: DL 236/1999 [anexo] art. 147 n.º 2 (vigor 1900-01-01). Chains of impediments for counting the period of
art. 147 n.º 1 a). -/
def cadeias : List (Date × Date) → List (Date × Date)
  | [] => []
  | p :: ps => fundir p ps

/-- Source: DL 236/1999 [anexo] art. 147 n.º 1 a) and b) (vigor 1900-01-01). Temporary inactivity: (a) an impediment
(chain) by accident or illness exceeding 12 months while the junta cannot yet rule, or (b) serving presídio militar,
prisão militar or inactividade. -/
def inatividadeTemporaria (periodos : List (Date × Date)) (juntaSemPronuncia : Bool) (cumprePena : Bool) : Bool :=
  (juntaSemPronuncia && (cadeias periodos).any (fun c => decide (Law.Prazos.addMonths c.1 12 ≤ c.2))) || cumprePena

theorem pena_basta (ps : List (Date × Date)) (j : Bool) : inatividadeTemporaria ps j true = true := by
  simp [inatividadeTemporaria]

theorem sem_pronuncia_exigida (ps : List (Date × Date)) :
    inatividadeTemporaria ps false false = false := by
  simp [inatividadeTemporaria]

/-- Two impediments separated by 29 days form one chain, so ten months plus ten months with that gap exceed 12. -/
example : inatividadeTemporaria [(⟨2020, 1, 1⟩, ⟨2020, 10, 31⟩), (⟨2020, 11, 29⟩, ⟨2021, 8, 31⟩)] true false = true := by
  decide

/-- With a gap of 30 days the chains are separate. -/
example : inatividadeTemporaria [(⟨2020, 1, 1⟩, ⟨2020, 10, 31⟩), (⟨2020, 12, 1⟩, ⟨2021, 8, 31⟩)] true false = false := by
  decide

/-! ## Annex, art. 148 -/

/-- Consequence of prolonged temporary inactivity. -/
inductive EfeitoInatividade
  | semEfeitoDoN1
  | optarReformaOuLicencaIlimitada
  | optarReformaExtraordinariaOuLicencaIlimitada
  | mantem
  deriving DecidableEq, Repr

/-- Source: DL 236/1999 [anexo] art. 148 n.º 1 (vigor 1900-01-01). After 48 months of inactivity by illness or
accident with the junta still unable to rule: not in service, the military must opt for reforma or licença ilimitada;
in service, he may stay up to 6 years (72 months) and then must opt for reforma extraordinária or licença
ilimitada. -/
def efeitoInatividade (meses : Nat) (emServico juntaPronunciou : Bool) : EfeitoInatividade :=
  if juntaPronunciou || meses < 48 then .semEfeitoDoN1
  else if !emServico then .optarReformaOuLicencaIlimitada
  else if 72 < meses then .optarReformaExtraordinariaOuLicencaIlimitada
  else .mantem

theorem fora_de_servico_opta_aos_48 (j : Bool) :
    efeitoInatividade 48 false false = .optarReformaOuLicencaIlimitada ∧
    efeitoInatividade 47 false false = .semEfeitoDoN1 := by
  simp [efeitoInatividade]

theorem em_servico_ate_72 (m : Nat) (h1 : 48 ≤ m) (h2 : m ≤ 72) : efeitoInatividade m true false = .mantem := by
  unfold efeitoInatividade
  have a : ¬ m < 48 := by omega
  have b : ¬ 72 < m := by omega
  simp [a, b]

theorem em_servico_apos_72 (m : Nat) (h : 72 < m) :
    efeitoInatividade m true false = .optarReformaExtraordinariaOuLicencaIlimitada := by
  unfold efeitoInatividade
  have : ¬ m < 48 := by omega
  simp [this, h]

end Law.Acts.DL_236_1999.P012
