import Law.Common
import Law.Prazos.Counting
import Law.Processo.Penal

/-!
# DL 78/1987 (arts. 6, 7) and Código de Processo Penal, arts. 7–84-E

The decree and the Code it approves share the labels of their first articles in the database
(`[corpo]`); "decree 7" and "CPP 7" below are two different articles, both formalized.

## Articles formalized
* Decree 6: destination of the sums in UC. Decree 7: entry into force and transitional law.
* CPP 7: suspension of the case for a prejudicial question. 13: jury. 30: separation of cases.
  36, 38: conflicts and transfer of jurisdiction. 39, 41, 45: impediments, recusal, excuse.
  51, 52: withdrawal of the complaint, concurrence of crimes. 57, 58: arguido. 64, 67: defence.
  67-A: victim. 72, 77, 78, 79: civil claim. 84-C, 84-E: person affected by confiscation.

## Modelling choices and readings
* Periods in days follow CPP artigo 104.º (rules of civil procedure): `fimPrazo`, on day numbers
  (`Date.toDays`), suspended in judicial holidays unless the case is one of those that run in them.
  That exemption is a `Bool` input, except for conflicts of competence, recusals and excuses, always
  exempt (CPP artigos 103.º n.º 2 e) and 104.º n.º 2). Extra days against a fine (artigo 107.º n.º 5) and
  justo impedimento are not added. Months are counted by `addMonths` (CC artigo 279.º c)).
* Exceptional complexity doubles the periods of artigos 77.º n.ºs 2–3, 78.º n.º 1 and 287.º n.º 1 (CPP artigo
  107.º n.º 6), and no other period of this file.
* Sentence limits are in months. Judgments left to the court ("manifestamente infundado", "conveniente",
  "risco", …) are `Bool` inputs. UC and alçada are parameters, in cents.
* CPP 7 n.º 4: "prorrogado até um ano" is read as a cap on the whole suspension or on the extension
  (`Leitura7`). The month to bring the action is counted from the start of the suspension; the text
  does not say from when.
* CPP 13 n.º 2: "não devendo ser julgados pelo Tribunal singular" uses `Penal.singular16`.
* CPP 13 n.º 3: once there is instrução, the eight-day period replaces the earlier one for the arguido and
  the assistente who did not accuse.
* CPP 30 n.º 1 e): "e o tribunal tiver como mais conveniente" qualifies only the trial in absence, or also
  the declaration of contumácia (`convenienciaParaTudo`).
* CPP 41 n.º 2: "logo que sejam admitidos a intervir" is read as qualifying the arguido, the assistente and the
  civil parties, not the Public Prosecutor.
* CPP 57 n.º 3 applies 58 n.ºs 2 to 7 to whoever becomes arguido by accusation or request for instrução: the
  definitions for 58 n.ºs 4 to 7 serve both cases.
* CPP 58 n.º 7: "formalidades previstas nos números anteriores" may or may not include the time limits of
  n.º 4 (`incluiN4`).
* CPP 67-A n.º 2: "pela ordem e prevalência seguinte" may exclude the later classes or only order them
  (`exclui`).
* CPP 72 n.º 1 i): either omission suffices, and an omission exists only once the information or the
  notification was due (a notification not yet due is not a ground).
* CPP 72 n.º 1 g) is kept as an input although the CPC (Lei 41/2013, artigo 599.º) now gives the final hearing
  to a single judge.
* CPP 84-E n.º 8 is read as a special rule that prevails over n.ºs 2 and 3 in the trial phase.

## Findings
None.

## Observations (not claimed as errors)
* `alinea_h_ja_nao_define_uc`: decree 6 refers to the UC "tal como se encontram definidas na alínea h) do n.º 1 do
  artigo 1.º do Código"; in the text in force that alínea defines something else. The reference is stale, not
  empty: DL 212/1989, artigo 5.º n.º 1, moved every reference to the old penal unit to the procedural UC, whose
  value is now given by the Regulamento das Custas Processuais (DL 34/2008, artigo 5.º).
* `juriComLOSJ`: Lei 62/2013, artigo 137.º n.º 1, takes terrorism and highly organised crime from the jury; the
  text of CPP 13 does not say so.
* `mp_afasta_o_juri`: if the Public Prosecutor uses artigo 16.º n.º 3, the jury of 13 n.º 2 is excluded whatever
  the others ask. `leituras_contumacia`, `prorrogacao_total_le`: effect of the readings above.
* `recusa_nao_trava`: while a recusal is pending the judge may do ordinary acts (45 n.º 3) which fall if it is
  granted and they can be repeated (43 n.º 5); while an excuse is pending he may not.
* `regras_52`: between n.ºs 1 and 2 of artigo 52.º the only case left out is that of a most serious crime that
  depends on a complaint already made, where the general rules (48, 49) suffice.
* `representante_na_insolvencia`: an insolvent company is represented by its former representative as
  arguida, and by the insolvency administrator as person affected.
* `atraso_e_recusa_de_validacao`, `idade_18_a_20`, `sem_lugar_no_n2`, `quem_se_antecipa_perde_prazo`.

## Left out
* Triaged: decree 3 (revoked by DL 17/1991, artigo 22.º, although the database still shows it).
* CPP 7 n.º 4, intervention of the Public Prosecutor in the other case; 38 n.º 4 (free declaration of the
  designated court); 58 n.º 2 and 84-C n.º 1 as to the content of the notice; 64 n.º 3, 84-E n.º 5 as to the
  content of the order; 67-A n.ºs 4–5 (general rights).
* CPP 84-E n.º 7 (reference to the rules on the appointment of a defence lawyer).
* CPP 52 n.º 2 ends with a semicolon after b) in the database; nothing is assumed about a lost c).
-/

namespace Law.Acts.DL_78_1987.P001
open Law Law.Date Law.Prazos

/-! ## Common pieces -/

/-- Last day of a period of `n` days started by an event on day `s` (CPP artigo 104.º n.º 1). `corre`: the
period runs in judicial holidays (n.º 2). -/
def fimPrazo (C : Cal) (corre : Bool) (s n : Nat) : Nat := cpcEnd C corre s n

/-- The day `d` falls within the `n`-day period started on day `s`. -/
def noPrazo (C : Cal) (corre : Bool) (s n d : Nat) : Bool :=
  decide (s ≤ d) && decide (d ≤ fimPrazo C corre s n)

theorem fimPrazo_mono (C : Cal) (b : Bool) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    fimPrazo C b s n ≤ fimPrazo C b s' n := by
  unfold fimPrazo cpcEnd
  apply roll_mono
  split
  · omega
  · exact addC_mono_s _ h n

inductive Sujeito
  | ministerioPublico | arguido | assistente | parteCivil | lesado
  /-- The judge or court concerned. -/
  | tribunal
  deriving DecidableEq, Repr

/-- The persons whom artigos 38.º n.º 5 and 45.º n.º 8 expose to a sum for a manifestly unfounded request. -/
def Sujeito.sancionavel : Sujeito → Bool
  | .arguido | .assistente | .parteCivil => true
  | _ => false

/-- "uma soma entre 6 UC e 20 UC" when due, nothing otherwise. -/
def somaConforme (devida : Bool) (uc soma : Cents) : Bool :=
  if devida then decide (6 * uc ≤ soma) && decide (soma ≤ 20 * uc) else decide (soma = 0)

/-! ## Decree, art. 6: destination of the sums in UC -/

inductive Destino6
  | cofresMinisterioJustica | institutoReinsercaoSocial | organismoAcessoAoDireito
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 6 a), b), c) (vigor 1900-01-01). Share of each recipient: 20 %, 20 %, 60 %. -/
def taxa6 : Destino6 → Rate
  | .cofresMinisterioJustica => 20000
  | .institutoReinsercaoSocial => 20000
  | .organismoAcessoAoDireito => 60000

/-- Source: DL 78/1987 [corpo] art. 6 (vigor 1900-01-01). Amount for each recipient (units of 10⁻⁵ cent) of a sum in procedural UC collected in a case; the rule covers only cases in which "seja decretada a condenação respectiva". -/
def quota6 (condenacaoDecretada : Bool) (arrecadado : Cents) (d : Destino6) : Option Int :=
  if condenacaoDecretada then some (scaled arrecadado (taxa6 d)) else none

theorem taxas6_esgotam : taxa6 .cofresMinisterioJustica + taxa6 .institutoReinsercaoSocial +
    taxa6 .organismoAcessoAoDireito = 100000 := by decide

/-- Terms defined in CPP artigo 1.º n.º 1 (text in force, vigor 2023-02-15), and the one decree 6 looks for. -/
inductive Termo1
  | crime | autoridadeJudiciaria | orgaosPoliciaCriminal | autoridadePoliciaCriminal | suspeito
  | alteracaoSubstancial | relatorioSocial | informacaoReinsercaoSocial | terrorismo
  | criminalidadeViolenta | criminalidadeEspecialmenteViolenta | criminalidadeAltamenteOrganizada
  | unidadeDeContaProcessualPenal
  deriving DecidableEq, Repr

/-- CPP artigo 1.º n.º 1, alínea by alínea. -/
def definicoes1 : List (Char × Termo1) :=
  [('a', .crime), ('b', .autoridadeJudiciaria), ('c', .orgaosPoliciaCriminal),
   ('d', .autoridadePoliciaCriminal), ('e', .suspeito), ('f', .alteracaoSubstancial),
   ('g', .relatorioSocial), ('h', .informacaoReinsercaoSocial), ('i', .terrorismo),
   ('j', .criminalidadeViolenta), ('l', .criminalidadeEspecialmenteViolenta),
   ('m', .criminalidadeAltamenteOrganizada)]

/-- Stale reference (see the header for the rule that resolves it). Decree 6: "unidade de conta processual penal, tal como se encontram definidas na alínea h) do
n.º 1 do artigo 1.º do Código": alínea h) now defines something else, and no alínea defines the UC. -/
theorem alinea_h_ja_nao_define_uc :
    definicoes1.lookup 'h' = some .informacaoReinsercaoSocial ∧
    ∀ p ∈ definicoes1, p.2 ≠ .unidadeDeContaProcessualPenal := by decide

/-! ## Decree, art. 7: entry into force -/

/-- The two blocks of provisions with different transitional rules. -/
inductive Bloco7
  /-- The Code and the preceding provisions of the decree. -/
  | geral
  /-- CPP artigo 209.º and the repeal of DL 477/82 (artigo 2.º n.º 2 j) of the decree). -/
  | prisaoPreventiva
  deriving DecidableEq, Repr

/-- Publication of the decree (Diário da República n.º 40/1987). -/
def publicacao : Date := ⟨1987, 2, 17⟩

/-- Source: DL 78/1987 [corpo] art. 7 n.ºs 1 and 2 (vigor 1900-01-01). Decree: in force on 1 June 1987; the second block takes effect the day after publication. -/
def efeitos7 : Bloco7 → Date
  | .geral => ⟨1987, 6, 1⟩
  | .prisaoPreventiva => publicacao.addDays 1

/-- Source: DL 78/1987 [corpo] art. 7 n.ºs 1 and 2 (vigor 1900-01-01). Decree: the general block applies only to proceedings instituted from its date on, whatever the date of the offence; the second block applies from its date on to pending proceedings too. -/
def aplicaSe7 (b : Bloco7) (_infracao instauracao ato : Date) : Bool :=
  match b with
  | .geral => decide (efeitos7 .geral ≤ instauracao)
  | .prisaoPreventiva => decide (efeitos7 .prisaoPreventiva ≤ ato)

inductive Lei7 | codigoNovo | legislacaoRevogada
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Decree: general procedural law of a case; proceedings pending on 1 June 1987 stay under the repealed law until the final decision is res judicata, and the article says nothing for later (`none`). -/
def leiDoProcesso7 (instauracao : Date) (transitado : Bool) : Option Lei7 :=
  if efeitos7 .geral ≤ instauracao then some .codigoNovo
  else if transitado then none else some .legislacaoRevogada

/-- Source: DL 78/1987 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Decree: where non-bailable preventive detention had been ordered or kept under DL 477/82, the judge decides by reasoned order, within fifteen days of receiving the file, whether it goes on or provisional release is granted (calendar days; no transfer rule applied). -/
def despacho7Conforme (prisaoIncaucionavelDL477 fundamentado : Bool) (conclusao despacho : Date) : Bool :=
  !prisaoIncaucionavelDL477 ||
    (fundamentado && decide (conclusao ≤ despacho) && decide (despacho ≤ conclusao.addDays 15))

/-- Source: DL 78/1987 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Decree: the decision under n.º 2 can be appealed, whether it keeps the detention or not. -/
def recorrivel7 (_mantemPrisao : Bool) : Bool := true

/-! ## CPP, art. 7: prejudicial questions -/

inductive Iniciativa
  | oficiosa
  | requerida (por : Sujeito)
  deriving DecidableEq, Repr

structure QuestaoPrejudicial where
  naoPenal : Bool
  /-- Necessary in order to know whether a crime exists. -/
  necessaria : Bool
  /-- It can be conveniently decided in the criminal case. -/
  resoluvelNoProcessoPenal : Bool

/-- Source: DL 78/1987 [corpo] art. 7 n.ºs 1, 2 and 3 (vigor 1900-01-01). CPP: the criminal court decides every question, but may suspend the case for a necessary non-criminal question it cannot conveniently decide; on its own motion, or at the request of the Public Prosecutor, assistente or arguido made after the accusation or the request for instrução. -/
def podeSuspender (q : QuestaoPrejudicial) (i : Iniciativa) (aposAcusacaoOuInstrucao : Bool) : Bool :=
  q.naoPenal && q.necessaria && !q.resoluvelNoProcessoPenal &&
    match i with
    | .oficiosa => true
    | .requerida .ministerioPublico | .requerida .assistente | .requerida .arguido => aposAcusacaoOuInstrucao
    | .requerida _ => false

/-- Source: DL 78/1987 [corpo] art. 7 n.º 3 (vigor 1900-01-01). CPP: acts that can go on during the suspension: urgent evidence. -/
def praticavelNaSuspensao (diligenciaDeProva urgente : Bool) : Bool := diligenciaDeProva && urgente

inductive Leitura7
  /-- The suspension may reach one year in all. -/
  | duracaoTotal
  /-- The extension itself may reach one year. -/
  | acrescimo
  deriving DecidableEq, Repr

structure Suspensao where
  inicio : Date
  /-- End of the period first fixed by the court. -/
  termoFixado : Date
  /-- The delay is attributable to the assistente or the arguido. -/
  demoraImputavel : Bool
  /-- New end, if an extension was granted. -/
  prorrogadaAte : Option Date

/-- Source: DL 78/1987 [corpo] art. 7 n.º 4 (vigor 1900-01-01). CPP: latest end an extension may set; none is possible when the delay is attributable to the assistente or arguido. -/
def limiteSuspensao (l : Leitura7) (s : Suspensao) : Date :=
  if s.demoraImputavel then s.termoFixado else
    match l with
    | .duracaoTotal =>
        if s.termoFixado ≤ addMonths s.inicio 12 then addMonths s.inicio 12 else s.termoFixado
    | .acrescimo => addMonths s.termoFixado 12

/-- Source: DL 78/1987 [corpo] art. 7 n.º 4 (vigor 1900-01-01). CPP: effective end of the suspension; an extension beyond the limit counts only up to the limit. -/
def termoSuspensao (l : Leitura7) (s : Suspensao) : Date :=
  match s.prorrogadaAte with
  | none => s.termoFixado
  | some p => if p ≤ limiteSuspensao l s then p else limiteSuspensao l s

/-- Source: DL 78/1987 [corpo] art. 7 n.º 4 (vigor 1900-01-01). CPP: on day `hoje` the question goes back to the criminal court: the period is over and it is unresolved, or the action was not brought within one month. -/
def decideNoProcessoPenal (l : Leitura7) (s : Suspensao) (resolvida : Bool)
    (acaoProposta : Option Date) (hoje : Date) : Bool :=
  let mes := addMonths s.inicio 1
  (!resolvida && decide (termoSuspensao l s < hoje)) ||
    (decide (mes < hoje) && match acaoProposta with
      | none => true
      | some p => decide (mes < p))

/-- The cap on the whole duration is never later than the cap on the extension. -/
theorem prorrogacao_total_le (s : Suspensao) (hi : s.inicio.valid = true) (ht : s.termoFixado.valid = true)
    (h : s.inicio ≤ s.termoFixado) :
    (limiteSuspensao .duracaoTotal s).key ≤ (limiteSuspensao .acrescimo s).key := by
  obtain ⟨⟨y, m, d⟩, ⟨y', m', d'⟩, imp, p⟩ := s
  have hk : y * 10000 + m * 100 + d ≤ y' * 10000 + m' * 100 + d' := h
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hi ht
  have dim : ∀ a b, daysInMonth a b ≤ 31 ∧ 28 ≤ daysInMonth a b := by
    intro a b; unfold daysInMonth; split <;> (try split) <;> omega
  have e1 : (m - 1 + 12) / 12 = 1 := by omega
  have e2 : (m - 1 + 12) % 12 + 1 = m := by omega
  have e3 : (m' - 1 + 12) / 12 = 1 := by omega
  have e4 : (m' - 1 + 12) % 12 + 1 = m' := by omega
  have a1 := dim (y + 1) m
  have a2 := dim (y' + 1) m'
  have a3 := dim y' m'
  have a4 := dim y m
  have hsame : y = y' → m = m' → daysInMonth (y + 1) m = daysInMonth (y' + 1) m' := by
    rintro rfl rfl; rfl
  cases imp
  · simp only [limiteSuspensao, addMonths, e1, e2, e3, e4, key, Bool.false_eq_true, ↓reduceIte]
    split <;> simp only [] <;> omega
  · simp [limiteSuspensao]

/-- Six months fixed on 2 March 2026: at most until 2 March 2027, or until 2 September 2027. -/
example : let s : Suspensao := ⟨⟨2026, 3, 2⟩, ⟨2026, 9, 2⟩, false, none⟩
    limiteSuspensao .duracaoTotal s = ⟨2027, 3, 2⟩ ∧ limiteSuspensao .acrescimo s = ⟨2027, 9, 2⟩ := by decide

/-! ## Art. 13: jury -/

open Law.Processo.Penal (CrimeC singular16)

/-- Source: DL 78/1987 [corpo] art. 13 n.ºs 1 and 2 (vigor 2016-03-01). Jurisdiction of the jury, always on request of the Public Prosecutor, assistente or arguido: CP book II, title III and title V chapter I (`t3v1`) and the war-crimes law; or maximum above eight years, if the case is not for the single judge. -/
def competeAoJuri (c : CrimeC) (direitoHumanitario : Bool) (requeridoPor : Option Sujeito) : Bool :=
  (match requeridoPor with
    | some .ministerioPublico | some .assistente | some .arguido => true
    | _ => false) &&
  (c.t3v1 || direitoHumanitario || (!singular16 c && decide (96 < c.maxM)))

/-- Jurisdiction of the jury once the exception of Lei 62/2013, artigo 137.º n.º 1, is added: not for crimes of
terrorism nor for highly organised crime. -/
def juriComLOSJ (c : CrimeC) (direitoHumanitario terrorismo altamenteOrganizada : Bool)
    (requeridoPor : Option Sujeito) : Bool :=
  competeAoJuri c direitoHumanitario requeridoPor && !terrorismo && !altamenteOrganizada

/-- Outside the crimes of n.º 1, the Public Prosecutor excludes the jury by declaring that no more than five
years should be applied (artigo 16.º n.º 3), whoever asks for it and however high the maximum. -/
theorem mp_afasta_o_juri (c : CrimeC) (r : Option Sujeito) (h1 : c.t3v1 = false) (h : c.mpLe5 = true) :
    competeAoJuri c false r = false := by
  have : (!singular16 c && decide (96 < c.maxM)) = false := by
    simp only [singular16, h, Bool.and_eq_false_iff, Bool.not_eq_false', decide_eq_false_iff_not,
      Bool.or_eq_true, decide_eq_true_eq, Bool.true_and]
    omega
  simp [competeAoJuri, h1, this]

structure PrazosJuri where
  /-- Last day for the accusation of the requester (Public Prosecutor or assistente). -/
  termoAcusacao : Nat
  /-- Day on which the requester accused, if he did. -/
  acusacao : Option Nat
  /-- Day the arguido was notified of the accusation. -/
  notifAcusacao : Nat
  complexo : Bool
  /-- If there was instrução: day the pronúncia was notified to the requester. -/
  notifPronuncia : Option Nat

/-- Source: DL 78/1987 [corpo] art. 13 n.º 3 (vigor 2016-03-01). Whether a request for the jury made on day `d` is in time: Public Prosecutor and assistente together with the accusation and within its period; arguido within the period to ask for instrução (20 days, 40 if complex); after instrução, the arguido and the assistente who did not accuse have eight days from the notification of the pronúncia. -/
def pedidoJuriTempestivo (C : Cal) (corre : Bool) (p : PrazosJuri) (quem : Sujeito) (d : Nat) : Bool :=
  let comAcusacao := fun a => decide (d = a) && decide (a ≤ p.termoAcusacao)
  let aposPronuncia := fun n => noPrazo C corre n 8 d
  match quem, p.acusacao, p.notifPronuncia with
  | .ministerioPublico, some a, _ => comAcusacao a
  | .assistente, some a, _ => comAcusacao a
  | .assistente, none, some n => aposPronuncia n
  | .arguido, _, some n => aposPronuncia n
  | .arguido, _, none => noPrazo C corre p.notifAcusacao (if p.complexo then 40 else 20) d
  | _, _, _ => false

/-- Source: DL 78/1987 [corpo] art. 13 n.º 5 (vigor 2016-03-01). The request cannot be withdrawn: a later withdrawal changes nothing. -/
def juriRequerido (requereu _desistiuDepois : Bool) : Bool := requereu

/-! ## Art. 30: separation of cases -/

structure MotivosSeparacao where
  /-- a) first part: serious and disproportionate effect on the position of an arguido. -/
  afetaArguido : Bool
  /-- a) second part: weighty interest of an arguido, such as not prolonging preventive detention. -/
  interesseArguido : Bool
  /-- b) risk for timely justice, the punitive claim, or the offended, assistente or injured person. -/
  riscoJustica : Bool
  /-- c) risk for the maximum duration of the instrução, or excessive delay of the hearing. -/
  riscoPrazos : Bool
  /-- d) excessive delay of the trial of an arguido. -/
  retardaJulgamento : Bool
  contumacia : Bool
  julgamentoNaAusencia : Bool
  /-- e) the court finds separation more convenient. -/
  maisConveniente : Bool

/-- Source: DL 78/1987 [corpo] art. 30 n.º 1 a) to e) (vigor 2022-03-21). A ground for separation exists. `convenienciaParaTudo`: the convenience required by e) applies to contumácia too. -/
def motivo30 (convenienciaParaTudo : Bool) (m : MotivosSeparacao) : Bool :=
  m.afetaArguido || m.interesseArguido || m.riscoJustica || m.riscoPrazos || m.retardaJulgamento ||
    (if convenienciaParaTudo then (m.contumacia || m.julgamentoNaAusencia) && m.maisConveniente
     else m.contumacia || (m.julgamentoNaAusencia && m.maisConveniente))

/-- Source: DL 78/1987 [corpo] art. 30 n.º 1 (vigor 2022-03-21). The connection must be ended for some or all cases: a ground exists, and the court acts on its own motion or at the request of the Public Prosecutor, arguido, assistente or injured person. -/
def separa30 (convenienciaParaTudo : Bool) (m : MotivosSeparacao) (i : Iniciativa) : Bool :=
  motivo30 convenienciaParaTudo m &&
    match i with
    | .oficiosa | .requerida .ministerioPublico | .requerida .arguido | .requerida .assistente
    | .requerida .lesado => true
    | .requerida _ => false

/-- Source: DL 78/1987 [corpo] art. 30 n.º 1 (vigor 2022-03-21). Who orders it: the Public Prosecutor during the inquiry ("Sem prejuízo do disposto no n.º 5 do artigo 264.º"), the court afterwards. -/
def ordenaSeparacao (emInquerito : Bool) : Sujeito :=
  if emInquerito then .ministerioPublico else .tribunal

/-- Source: DL 78/1987 [corpo] art. 30 n.ºs 2 and 3 (vigor 2022-03-21). Separation must be ordered, with no other ground, when an arguido asks for it and another one asked for the jury; the request is made within eight days of the notification of the order admitting the jury. Arguidos are numbered. -/
def separaPeloJuri (C : Cal) (corre : Bool) (requerente : Nat) (pediramJuri : List Nat)
    (notifAdmissao dia : Nat) : Bool :=
  pediramJuri.any (· != requerente) && noPrazo C corre notifAdmissao 8 dia

/-- The two readings of e) differ exactly for contumácia not found more convenient, with no other ground. -/
theorem leituras_contumacia (m : MotivosSeparacao) :
    motivo30 false m ≠ motivo30 true m ↔
      (m.contumacia = true ∧ m.maisConveniente = false ∧ m.afetaArguido = false ∧
        m.interesseArguido = false ∧ m.riscoJustica = false ∧ m.riscoPrazos = false ∧
        m.retardaJulgamento = false) := by
  obtain ⟨a, b, c, d, e, f, g, h⟩ := m
  revert a b c d e f g h; decide

/-! ## Arts. 36 and 38: conflicts of competence, transfer to another court -/

/-- Source: DL 78/1987 [corpo] art. 36 n.º 1 (vigor 2007-09-15). Who is called to make submissions: the Public Prosecutor in every case, and the procedural subjects who did not raise the conflict. -/
def chamadoAAlegar (s : Sujeito) (suscitou : Bool) : Bool :=
  match s with
  | .ministerioPublico => true
  | .tribunal | .lesado => false
  | _ => !suscitou

/-- Source: DL 78/1987 [corpo] art. 36 n.º 1 (vigor 2007-09-15). The submissions are made within five days of the notification or of the file reaching the Public Prosecutor; the period runs in judicial holidays. -/
def termoAlegacoes36 (C : Cal) (notif : Nat) : Nat := fimPrazo C true notif 5

structure Chamado where
  notif : Nat
  jaAlegou : Bool

/-- Source: DL 78/1987 [corpo] art. 36 n.º 1 (vigor 2007-09-15). The conflict may be decided on day `dia`: everybody called has made submissions or let the five days pass, and the information and evidence thought necessary were collected. -/
def podeResolver36 (C : Cal) (chamados : List Chamado) (provasRecolhidas : Bool) (dia : Nat) : Bool :=
  provasRecolhidas && chamados.all (fun c => c.jaAlegou || decide (termoAlegacoes36 C c.notif < dia))

/-- Source: DL 78/1987 [corpo] art. 36 n.º 2 (vigor 2007-09-15). The decision on the conflict cannot be appealed by anyone. -/
def recorrivel36 (_quem : Sujeito) : Bool := false

inductive Transmissao | comunicacaoImediata | notificacao | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 36 n.º 3 (vigor 2007-09-15). How the decision reaches each one: communicated at once to the courts in conflict and their Public Prosecutors, notified to the arguido and the assistente. -/
def transmissao36 : Sujeito → Transmissao
  | .tribunal | .ministerioPublico => .comunicacaoImediata
  | .arguido | .assistente => .notificacao
  | .parteCivil | .lesado => .nenhuma

/-- Source: DL 78/1987 [corpo] art. 36 n.º 4 (vigor 2007-09-15), and art. 38 n.º 2 (vigor 2007-09-15). Coercive or patrimonial measures of the court that loses the case stay effective until the competent court confirms (`some true`) or lifts them (`some false`), as soon as possible (artigo 33.º n.º 3). -/
def medidaEficaz36 (confirmacao : Option Bool) : Bool := confirmacao != some false

inductive Orgao | seccoesCriminaisSTJ | tribunalImediatamenteSuperior
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 38 n.º 1 (vigor 2007-09-15). The criminal sections of the Supreme Court decide a request made by the obstructed court, Public Prosecutor, arguido, assistente or civil parties; nobody else may ask (`none`). -/
def orgao38 (requerente : Sujeito) : Option Orgao :=
  if requerente != .lesado then some .seccoesCriminaisSTJ else none

/-- Source: DL 78/1987 [corpo] art. 38 n.º 1 (vigor 2007-09-15). The request is regular: made by somebody entitled and accompanied at once by the relevant elements (the text gives no consequence for their absence). -/
def pedidoRegular38 (requerente : Sujeito) (comElementos : Bool) : Bool :=
  (orgao38 requerente).isSome && comElementos

/-- Source: DL 78/1987 [corpo] art. 38 n.º 2 (vigor 2007-09-15). Submissions as in a conflict ("n.os 1 e 3 do artigo 36.º"): Public Prosecutor always, the others unless they made the request, in five days. Here the running of the period in holidays is an input. -/
def alegacoes38 (C : Cal) (corre : Bool) (s : Sujeito) (requereu : Bool) (notif : Nat) : Option Nat :=
  if chamadoAAlegar s requereu then some (fimPrazo C corre notif 5) else none

/-- Source: DL 78/1987 [corpo] art. 38 n.º 2 (vigor 2007-09-15). Communication and notification of the decision as in a conflict. -/
def transmissao38 (s : Sujeito) : Transmissao := transmissao36 s

/-- Source: DL 78/1987 [corpo] art. 38 n.º 3 (vigor 2007-09-15). Acts the obstructed court may do while the request is pending: all, since the request has no suspensive effect; only urgent ones if the deciding court gave it that effect. -/
def podePraticar38 (efeitoSuspensivoConferido atoUrgente : Bool) : Bool :=
  !efeitoSuspensivoConferido || atoUrgente

/-- Source: DL 78/1987 [corpo] art. 38 n.º 5 (vigor 2007-09-15). Sum for a manifestly unfounded request of the arguido, assistente or civil parties: between 6 and 20 UC; nothing for the Public Prosecutor or the court. -/
def soma38 (requerente : Sujeito) (manifestamenteInfundado : Bool) (uc soma : Cents) : Bool :=
  somaConforme (requerente.sancionavel && manifestamenteInfundado) uc soma

/-! ## Arts. 39, 41, 45: impediments, recusal and excuse -/

/-- Tie between two persons, seen from the first one. An adoption that creates kinship may also be given as
`ascendente 1` or `descendente 1`. -/
inductive Laco
  | conjuge (atual : Bool)
  /-- Life in conditions analogous to those of spouses. -/
  | uniaoDeFacto (atual : Bool)
  | representanteLegal (atual : Bool)
  | ascendente (grau : Nat)
  | descendente (grau : Nat)
  | colateral (grau : Nat)
  | tutor | curador | adotante | adotado
  | afim (grau : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 39 n.º 1 a) (vigor 1999-01-01). The judge is or was spouse, legal representative or de facto partner of the arguido, the offended person or someone able to become assistente or civil party. -/
def Laco.alineaA : Laco → Bool
  | .conjuge _ | .uniaoDeFacto _ | .representanteLegal _ => true
  | _ => false

/-- Source: DL 78/1987 [corpo] art. 39 n.º 1 b) (vigor 1999-01-01). Ties of the judge, of his spouse or of his partner: ascendants and descendants of any degree, relatives and in-laws up to the third degree, guardianship, curatorship, adoption. -/
def Laco.alineaB : Laco → Bool
  | .ascendente _ | .descendente _ | .tutor | .curador | .adotante | .adotado => true
  | .colateral g | .afim g => decide (g ≤ 3)
  | _ => false

inductive Testemunha39
  | nao | jaOuvido | deveSerOuvido
  /-- Offered as witness: he declares on his word whether he knows facts that may influence the decision. -/
  | oferecido (conheceFactos : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 39 n.ºs 1 d) and 2 (vigor 1999-01-01). Impediment as a witness: already heard or to be heard; if only offered, when he declares that he knows relevant facts (otherwise he ceases to be a witness). -/
def Testemunha39.impede : Testemunha39 → Bool
  | .nao => false
  | .jaOuvido | .deveSerOuvido => true
  | .oferecido c => c

structure Juiz39 where
  /-- Ties of the judge to the arguido, the offended person and those able to be assistente or civil party. -/
  lacosProprios : List Laco
  /-- Ties of his present spouse or partner to the same persons. -/
  lacosDoConjuge : List Laco
  /-- Took part as Public Prosecutor, police body, defence, lawyer of the assistente or civil party, or expert. -/
  interveioNoutraQualidade : Bool
  testemunha : Testemunha39

/-- Source: DL 78/1987 [corpo] art. 39 n.ºs 1 and 2 (vigor 1999-01-01). The judge may not act in the case: any of alíneas a) to d). -/
def impedido39 (j : Juiz39) : Bool :=
  j.lacosProprios.any Laco.alineaA || (j.lacosProprios ++ j.lacosDoConjuge).any Laco.alineaB ||
    j.interveioNoutraQualidade || j.testemunha.impede

/-- Source: DL 78/1987 [corpo] art. 39 n.º 3 (vigor 1999-01-01). Two judges may not act in the same case: spouses, relatives or in-laws up to the third degree, or living as spouses. -/
def juizesIncompativeis : Laco → Bool
  | .conjuge atual | .uniaoDeFacto atual => atual
  | .ascendente g | .descendente g | .colateral g | .afim g => decide (g ≤ 3)
  | _ => false

/-- A former marriage or de facto union bars a judge from the case of the former partner (n.º 1 a)), but not
two judges from sitting in the same case (n.º 3). -/
theorem ex_conjuges (l : Laco) (h : l = .conjuge false ∨ l = .uniaoDeFacto false) (r : List Laco) (i : Bool)
    (t : Testemunha39) : impedido39 ⟨[l], r, i, t⟩ = true ∧ juizesIncompativeis l = false := by
  rcases h with rfl | rfl <;> simp [impedido39, Laco.alineaA, juizesIncompativeis]

/-- Source: DL 78/1987 [corpo] art. 41 n.ºs 1 and 2 (vigor 1900-01-01). Who may raise the impediment, in any state of the case: the judge, who must declare it at once; the Public Prosecutor; the arguido, assistente and civil parties once admitted to the case. -/
def podeSuscitar41 (s : Sujeito) (admitidoNoProcesso : Bool) : Bool :=
  match s with
  | .tribunal | .ministerioPublico => true
  | .arguido | .assistente | .parteCivil => admitidoNoProcesso
  | .lesado => false

/-- Source: DL 78/1987 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Last day for the judge to decide a request accompanied by its evidence: five days. -/
def termoDespacho41 (C : Cal) (corre : Bool) (requerimento : Nat) : Nat := fimPrazo C corre requerimento 5

/-- Source: DL 78/1987 [corpo] art. 41 n.º 3 (vigor 1900-01-01). An act of an impeded judge is valid only if it cannot be usefully repeated and causes no harm to the justice of the decision. -/
def atoValido41 (repetivel prejudica : Bool) : Bool := !repetivel && !prejudica

/-- CPP artigo 43.º n.º 5: validity of acts of a judge recused or excused. Before the request they fall only if
harmful; after it they stand only if not repeatable and harmless. -/
def atoValido43 (posteriorAoPedido repetivel prejudica : Bool) : Bool :=
  if posteriorAoPedido then !repetivel && !prejudica else !prejudica

inductive Incidente | recusa | escusa
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 45 n.º 1 (vigor 2026-09-01). Where recusal and excuse are presented: the court immediately above, or the criminal section of the Supreme Court for its own judges, without the judge concerned taking part. -/
def orgao45 (juizDoSupremo : Bool) : Orgao :=
  if juizDoSupremo then .seccoesCriminaisSTJ else .tribunalImediatamenteSuperior

/-- Source: DL 78/1987 [corpo] art. 45 n.ºs 2 and 3 (vigor 2026-09-01). Acts the judge may do after the request: with an excuse, only urgent ones or those needed for the continuity of the hearing; a recusal does not suspend the case. -/
def podePraticar45 (i : Incidente) (urgente necessarioAContinuidade : Bool) : Bool :=
  match i with
  | .escusa => urgente || necessarioAContinuidade
  | .recusa => true

/-- Source: DL 78/1987 [corpo] art. 45 n.º 4 (vigor 2026-09-01). Last day for the judge to answer a recusal in writing, with his evidence: five days, here from the day the request reaches him. -/
def termoResposta45 (C : Cal) (recebido : Nat) : Nat := fimPrazo C true recebido 5

/-- Source: DL 78/1987 [corpo] art. 45 n.º 6 (vigor 2026-09-01). Last day to decide: 30 days from the delivery of the request; the period runs in judicial holidays. -/
def termoDecisao45 (C : Cal) (entrega : Nat) : Nat := fimPrazo C true entrega 30

inductive Seguimento45 | recusaLogo | ordenaDiligencias
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 45 n.º 5 (vigor 2026-09-01). A manifestly unfounded request is refused at once; otherwise the court orders the evidence needed to decide. -/
def seguimento45 (manifestamenteInfundado : Bool) : Seguimento45 :=
  if manifestamenteInfundado then .recusaLogo else .ordenaDiligencias

/-- Source: DL 78/1987 [corpo] art. 45 n.º 7 (vigor 2026-09-01). The decision on recusal or excuse cannot be appealed. -/
def recorrivel45 (_i : Incidente) : Bool := false

/-- Source: DL 78/1987 [corpo] art. 45 n.º 8 (vigor 2026-09-01). Sum for a recusal refused as manifestly unfounded, asked by the arguido, assistente or civil parties: between 6 and 20 UC; nothing for the Public Prosecutor. -/
def soma45 (requerente : Sujeito) (recusadoPorManifestamenteInfundado : Bool) (uc soma : Cents) : Bool :=
  somaConforme (requerente.sancionavel && recusadoPorManifestamenteInfundado) uc soma

/-- An ordinary repeatable act done while the request is pending: allowed under a recusal, though void if the
recusal is granted (43 n.º 5); not allowed under an excuse. -/
theorem recusa_nao_trava (prejudica : Bool) :
    podePraticar45 .recusa false false = true ∧ atoValido43 true true prejudica = false ∧
    podePraticar45 .escusa false false = false := by simp [podePraticar45, atoValido43]

/-! ## Arts. 51 and 52: withdrawal of the complaint, concurrence of crimes -/

inductive Fase51 | inquerito | instrucao | julgamento
  deriving DecidableEq, Repr

inductive Autoridade51 | ministerioPublico | juizDeInstrucao | presidenteDoTribunal
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 51 n.º 2 (vigor 1999-01-01). Who homologates, by the phase in which the withdrawal becomes known. -/
def homologa51 : Fase51 → Autoridade51
  | .inquerito => .ministerioPublico
  | .instrucao => .juizDeInstrucao
  | .julgamento => .presidenteDoTribunal

/-- Source: DL 78/1987 [corpo] art. 51 n.º 3 (vigor 1999-01-01). The arguido opposes: he said so, with no need of reasons, within five days of the notification; silence, or a late answer, is no opposition. `resposta`: (opposes, day). -/
def opoeSe51 (C : Cal) (corre : Bool) (notif : Nat) (resposta : Option (Bool × Nat)) : Bool :=
  match resposta with
  | none => false
  | some (opoe, dia) => opoe && noPrazo C corre notif 5 dia

/-- Source: DL 78/1987 [corpo] art. 51 n.ºs 1 and 3 (vigor 1999-01-01). On day `hoje` the withdrawal can be homologated, which ends the intervention of the Public Prosecutor: the arguido accepted, or let the five days pass, and did not oppose. -/
def homologavel51 (C : Cal) (corre : Bool) (notif : Nat) (resposta : Option (Bool × Nat)) (hoje : Nat) :
    Bool :=
  !opoeSe51 C corre notif resposta &&
    (decide (fimPrazo C corre notif 5 < hoje) ||
      match resposta with
      | some (false, dia) => decide (dia ≤ hoje)
      | _ => false)

/-- Source: DL 78/1987 [corpo] art. 51 n.º 4 (vigor 1999-01-01). Notice by edital: no defence lawyer appointed and whereabouts unknown. -/
def porEditais51 (temDefensorNomeado paradeiroConhecido : Bool) : Bool :=
  !temDefensorNomeado && !paradeiroConhecido

inductive Natureza | publico | dependeDeQueixa | dependeDeAcusacaoParticular
  deriving DecidableEq, Repr

structure Crime52 where
  gravidade : Nat
  natureza : Natureza
  /-- The complaint has already been made. -/
  queixaFeita : Bool
  deriving DecidableEq, Repr

/-- The Public Prosecutor can prosecute the crime alone (artigos 48.º to 50.º): public, or complaint made. A crime that
depends on private accusation also needs that accusation, so it is not counted. -/
def Crime52.legitimidade (c : Crime52) : Bool :=
  match c.natureza with
  | .publico => true
  | .dependeDeQueixa => c.queixaFeita
  | .dependeDeAcusacaoParticular => false

def maxima (cs : List Crime52) (c : Crime52) : Bool := cs.all (fun d => decide (d.gravidade ≤ c.gravidade))

/-- Source: DL 78/1987 [corpo] art. 52 n.º 1 (vigor 1999-01-01). Immediate prosecution: the most serious crime (one of them, if several) does not depend on complaint or private accusation, or all are equally serious. -/
def imediato52 (cs : List Crime52) : Bool :=
  cs.any (fun c => maxima cs c && decide (c.natureza = .publico)) || cs.all (maxima cs)

/-- Source: DL 78/1987 [corpo] art. 52 n.º 2 (vigor 1999-01-01). Notice to the holders of the right of complaint or private accusation: there is a crime the Public Prosecutor can prosecute, and every such crime is less serious than another one. -/
def notifica52 (cs : List Crime52) : Bool :=
  cs.any Crime52.legitimidade && cs.all (fun c => !c.legitimidade || !maxima cs c)

/-- Source: DL 78/1987 [corpo] art. 52 n.º 2 (vigor 1999-01-01). The holder wants to use the right: he said so within five days; silence, or a late answer, is a refusal. -/
def usaDireito52 (C : Cal) (corre : Bool) (notif : Nat) (resposta : Option (Bool × Nat)) : Bool :=
  match resposta with
  | none => false
  | some (quer, dia) => quer && noPrazo C corre notif 5 dia

/-- Source: DL 78/1987 [corpo] art. 52 n.º 2 a) and b) (vigor 1999-01-01). Effect of the answer on a crime: "Que pretendem apresentar queixa, considera-se esta apresentada"; otherwise nothing changes. -/
def aposResposta52 (usa : Bool) (c : Crime52) : Crime52 :=
  if usa && decide (c.natureza ≠ .publico) then { c with queixaFeita := true } else c

/-- Source: DL 78/1987 [corpo] art. 52 n.ºs 1 and 2 (vigor 1999-01-01). Crimes the Public Prosecutor prosecutes: those he can, at once (n.º 1) or after the answers of the holders (n.º 2 a), b)); `usa` gives the answer for each crime. -/
def promove52 (cs : List Crime52) (usa : Crime52 → Bool) : List Crime52 :=
  if notifica52 cs then (cs.map (fun c => aposResposta52 (usa c) c)).filter Crime52.legitimidade
  else cs.filter Crime52.legitimidade

/-- When there is a crime the Public Prosecutor can prosecute, n.ºs 1 and 2 never both apply, and neither does
only if a most serious crime depends on a complaint already made. -/
theorem regras_52 (cs : List Crime52) (h : cs.any Crime52.legitimidade = true) :
    ¬(imediato52 cs = true ∧ notifica52 cs = true) ∧
    (imediato52 cs = false → notifica52 cs = false →
      ∃ c ∈ cs, maxima cs c = true ∧ c.natureza = .dependeDeQueixa ∧ c.queixaFeita = true) := by
  have hleg : ∀ c : Crime52, c.natureza = .publico → c.legitimidade = true := by
    intro c hc; simp [Crime52.legitimidade, hc]
  constructor
  · rintro ⟨h1, h2⟩
    simp only [notifica52, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h2
    simp only [imediato52, Bool.or_eq_true, List.any_eq_true, List.all_eq_true, Bool.and_eq_true,
      decide_eq_true_eq] at h1
    rcases h1 with ⟨c, hc, hm, hp⟩ | hall
    · rcases h2.2 c hc with h3 | h3
      · rw [hleg c hp] at h3; cases h3
      · rw [hm] at h3; cases h3
    · obtain ⟨c, hc, hl⟩ := List.any_eq_true.mp h
      rcases h2.2 c hc with h3 | h3
      · rw [hl] at h3; cases h3
      · rw [hall c hc] at h3; cases h3
  · intro h1 h2
    have h2' : cs.all (fun c => !c.legitimidade || !maxima cs c) = false := by
      simpa [notifica52, h] using h2
    simp only [List.all_eq_false, Bool.or_eq_true, Bool.not_eq_true', not_or, Bool.not_eq_false] at h2'
    obtain ⟨c, hc, hl, hm⟩ := h2'
    simp only [imediato52, Bool.or_eq_false_iff, List.any_eq_false, Bool.and_eq_true,
      decide_eq_true_eq, not_and] at h1
    have hn := h1.1 c hc hm
    refine ⟨c, hc, hm, ?_⟩
    cases hk : c.natureza
    · exact absurd hk hn
    · simpa [Crime52.legitimidade, hk] using hl
    · simp [Crime52.legitimidade, hk] at hl

/-! ## Arts. 57 and 58: the arguido -/

inductive Evento57
  | acusacaoContraEle | instrucaoRequeridaContraEle
  /-- Constituted under artigos 58.º or 59.º. -/
  | constituicao
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 57 n.ºs 1, 2 and 4 (vigor 2023-08-29). Quality of arguido after a series of events of the case: acquired by accusation, request for instrução or constitution, and kept during the whole case whatever comes later; legal persons and equivalent entities included. -/
def arguido57 (eventos : List Evento57) : Bool := eventos.any (· != .outro)

inductive SituacaoEntidade
  | comPersonalidade
  /-- `haDirigente`: somebody acts as director, manager or administrator. -/
  | semPersonalidade (haDirigente : Bool)
  | cisao | fusao
  | extincao (liquidacaoEncerrada : Bool)
  | insolvencia (liquidacaoEncerrada : Bool)
  deriving DecidableEq, Repr

inductive Representante
  | legalOuEstatutario | dirigenteDeFacto | escolhidoPelaMaioriaDosAssociados
  | representantesDasCindidas | representanteDaFundida
  | representanteADataDoFacto | administradorDeInsolvencia
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 57 n.ºs 5 to 8 (vigor 2023-08-29). Who represents a legal person or equivalent entity that is arguida; in extinction and insolvency the representative at that date stays until the liquidation is closed (nothing is said for later: `none`). -/
def representante57 : SituacaoEntidade → Option Representante
  | .comPersonalidade => some .legalOuEstatutario
  | .semPersonalidade true => some .dirigenteDeFacto
  | .semPersonalidade false => some .escolhidoPelaMaioriaDosAssociados
  | .cisao => some .representantesDasCindidas
  | .fusao => some .representanteDaFundida
  | .extincao e | .insolvencia e => if e then none else some .representanteADataDoFacto

/-- Source: DL 78/1987 [corpo] art. 57 n.º 5 (vigor 2023-08-29). Choice "pela maioria dos associados" of the representative of an entity without legal personality: more than half of all associates. -/
def escolha57 (votos associados : Nat) : Bool := decide (associados < 2 * votos)

/-- CPP artigo 84.º-A n.ºs 2 to 4: representation of the same entity as person affected by confiscation. -/
def representante84A : SituacaoEntidade → Option Representante
  | .insolvencia e => if e then none else some .administradorDeInsolvencia
  | s => representante57 s

/-- Same entity, same case: its representative as arguida and as person affected differ exactly during the
liquidation in insolvency. -/
theorem representante_na_insolvencia (s : SituacaoEntidade) :
    representante57 s ≠ representante84A s ↔ s = .insolvencia false := by
  cases s <;> (try rename_i b; cases b) <;> decide

inductive Medida58
  | coacao
  /-- `ressalva192`: case of artigo 192.º n.ºs 3 to 5 (arrest of assets with later or waived constitution). -/
  | garantiaPatrimonial (ressalva192 : Bool)
  deriving DecidableEq, Repr

structure Visado58 where
  pessoaColetiva : Bool
  /-- Inquiry running against this person, as a determined person. -/
  inqueritoContraPessoa : Bool
  suspeitaFundada : Bool
  /-- Gives statements to a judicial authority or police body. -/
  prestaDeclaracoes : Bool
  medidaAAplicar : Option Medida58
  /-- Suspect detained under artigos 254.º to 261.º. -/
  suspeitoDetido : Bool
  /-- A report names the person as author of a crime. -/
  autoDeNoticia : Bool
  autoComunicado : Bool
  noticiaManifestamenteInfundada : Bool

/-- Source: DL 78/1987 [corpo] art. 58 n.ºs 1 and 3 (vigor 2023-08-29). Constitution as arguido is compulsory: a) to d) for a natural person; a), b) and d) for a legal person, through its representative. -/
def constituicaoObrigatoria (v : Visado58) : Bool :=
  (v.inqueritoContraPessoa && v.suspeitaFundada && v.prestaDeclaracoes) ||
  (match v.medidaAAplicar with
    | none => false
    | some .coacao => true
    | some (.garantiaPatrimonial r) => !r) ||
  (!v.pessoaColetiva && v.suspeitoDetido) ||
  (v.autoDeNoticia && v.autoComunicado && !v.noticiaManifestamenteInfundada)

/-- Source: DL 78/1987 [corpo] art. 58 n.º 4 (vigor 2023-08-29). A constitution made by the police is told to the judicial authority within 10 days, and the authority assesses it within 10 days of being told. -/
def prazos58n4 (C : Cal) (corre : Bool) (constituicao comunicacao apreciacao : Nat) : Bool :=
  noPrazo C corre constituicao 10 comunicacao && noPrazo C corre comunicacao 10 apreciacao

inductive Informacao | documento | oralEDocumentoPosterior
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 58 n.ºs 5 and 6 (vigor 2023-08-29). Form of the information (also under artigo 57.º n.º 3): document handed over at once or without undue delay; orally, with a document later, if the arguido does not know or master Portuguese and no document exists in a language he understands. -/
def informacao58 (dominaPortugues documentoEmLinguaCompreendida : Bool) : Informacao :=
  if dominaPortugues || documentoEmLinguaCompreendida then .documento else .oralEDocumentoPosterior

structure Constituicao58 where
  feita : Bool
  /-- Formalities of n.ºs 2, 3, 5 and 6. -/
  formalidades : Bool
  /-- Time limits of n.º 4. -/
  prazosN4 : Bool
  /-- Validated by the judicial authority. -/
  validada : Bool

/-- Source: DL 78/1987 [corpo] art. 58 n.ºs 7 and 8 (vigor 2023-08-29). The statements of the person concerned can be used as evidence: not if the constitution or a formality was omitted or breached; refusal of validation does not harm earlier evidence. `incluiN4`: the time limits of n.º 4 are among the formalities. Also under artigo 57.º n.º 3. -/
def declaracoesUtilizaveis (incluiN4 : Bool) (c : Constituicao58) : Bool :=
  c.feita && c.formalidades && (!incluiN4 || c.prazosN4)

/-- Source: DL 78/1987 [corpo] art. 58 n.º 9 (vigor 2023-08-29). Constitution of a minor (under 18) is told at once to the holders of parental responsibilities, the legal representative or whoever has de facto custody. -/
def comunicaAosResponsaveis (idade : Nat) : Bool := decide (idade < 18)

/-- If n.º 7 covers n.º 4, a constitution validated late loses the statements, while one refused in time keeps
them; if it does not, delay never matters. -/
theorem atraso_e_recusa_de_validacao :
    declaracoesUtilizaveis true ⟨true, true, false, true⟩ = false ∧
    declaracoesUtilizaveis true ⟨true, true, true, false⟩ = true ∧
    ∀ f g p p' v v', declaracoesUtilizaveis false ⟨f, g, p, v⟩ = declaracoesUtilizaveis false ⟨f, g, p', v'⟩ := by
  decide

/-! ## Arts. 64 and 67: defence -/

structure Pessoa where
  cego : Bool
  surdo : Bool
  mudo : Bool
  analfabeto : Bool
  desconhecePortugues : Bool
  idade : Nat
  /-- For the arguido: imputability is in question. For the person affected: a psychic anomaly prevents
  understanding the meaning of the case. -/
  questaoPsiquica : Bool

/-- The conditions common to artigos 64.º n.º 1 d) and 84.º-E n.º 3, apart from age. -/
def Pessoa.limitada (p : Pessoa) : Bool :=
  p.cego || p.surdo || p.mudo || p.analfabeto || p.desconhecePortugues || p.questaoPsiquica

inductive Ato64
  /-- `detido`: arguido detained or imprisoned; `porAutoridadeJudiciaria`: made by a judge or the Public
  Prosecutor. -/
  | interrogatorio (detido porAutoridadeJudiciaria : Bool)
  | debateInstrutorio
  /-- Hearing, the arguido being present or not. -/
  | audiencia
  | recurso
  /-- Statements for future use (artigos 271.º and 294.º). -/
  | memoriaFutura
  | constituicaoDeArguido
  /-- `previstoNaLei`: another case in which the law requires it. -/
  | outro (previstoNaLei : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 64 n.ºs 1 and 5 (vigor 2022-03-21). Assistance of a defence lawyer is compulsory: by kind of act, and in any act but the constitution as arguido when he is blind, deaf, mute, illiterate, ignorant of Portuguese, under 21, or his imputability is in question. Legal persons: same rule. -/
def defensorObrigatorio (p : Pessoa) (a : Ato64) : Bool :=
  (match a with
    | .interrogatorio d j => d || j
    | .debateInstrutorio | .audiencia | .recurso | .memoriaFutura => true
    | .constituicaoDeArguido => false
    | .outro l => l) ||
  (decide (a ≠ .constituicaoDeArguido) && (p.limitada || decide (p.idade < 21)))

inductive Nomeacao | obrigatoria | facultativa | desnecessaria
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 64 n.ºs 1, 2 and 3 (vigor 2022-03-21). Appointment for an arguido with no lawyer: compulsory for acts under n.º 1 and when the accusation is made; otherwise possible, at the request of the court or the arguido, if the case shows need or convenience. -/
def nomeacao64 (temAdvogadoOuDefensor assistenciaObrigatoria acusacaoDeduzida necessarioOuConveniente : Bool) :
    Nomeacao :=
  if temAdvogadoOuDefensor then .desnecessaria
  else if assistenciaObrigatoria || acusacaoDeduzida then .obrigatoria
  else if necessarioOuConveniente then .facultativa else .desnecessaria

/-- Source: DL 78/1987 [corpo] art. 64 n.º 4 (vigor 2022-03-21). The arguido pays the fees of the appointed lawyer if convicted, unless granted legal aid. -/
def pagaHonorarios64 (condenado apoioJudiciario : Bool) : Bool := condenado && !apoioJudiciario

structure Falta67 where
  /-- The lawyer did not come, left before the end, or refused or abandoned the defence. -/
  defensorFaltou : Bool
  /-- Assistance is necessary in the act. -/
  assistenciaNecessaria : Bool
  nomeacaoImediataInviavel : Bool
  /-- The lawyer was replaced during the instruction debate or the hearing. -/
  substituidoEmDebateOuAudiencia : Bool
  /-- An adjournment is absolutely necessary. -/
  adiamentoAbsolutamenteNecessario : Bool

inductive Solucao67
  | nomeacaoImediata | interrupcao | adiamento (dias : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 67 n.ºs 1, 2 and 3 (vigor 2007-09-15). What the court may do: appoint another lawyer at once; interrupt the act if that is impossible or inconvenient, or if the lawyer was replaced during the debate or hearing; instead of interrupting, adjourn for at most five days if absolutely necessary. -/
def admite67 (f : Falta67) : Solucao67 → Bool
  | .nomeacaoImediata => f.defensorFaltou && f.assistenciaNecessaria
  | .interrupcao => podeInterromper
  | .adiamento dias => podeInterromper && f.adiamentoAbsolutamenteNecessario && decide (dias ≤ 5)
where
  podeInterromper : Bool :=
    (f.defensorFaltou && f.assistenciaNecessaria && f.nomeacaoImediataInviavel) ||
      f.substituidoEmDebateOuAudiencia

/-! ## Art. 67-A: victim -/

/-- Source: DL 78/1987 [corpo] art. 67-A n.º 1 a) i) (vigor 2023-02-15). Natural person who suffered harm caused directly by an act or omission in the commission of a crime. -/
def vitimaDireta (pessoaSingular sofreuDano causadoDiretamente noAmbitoDeCrime : Bool) : Bool :=
  pessoaSingular && sofreuDano && causadoDiretamente && noAmbitoDeCrime

/-- Source: DL 78/1987 [corpo] art. 67-A n.º 1 a) iii) and d) (vigor 2023-02-15). Child or young person harmed in the commission of a crime (ill-treatment through exposure to domestic violence included), directly or not; "até aos 18 anos" in a) is, by d), under 18. -/
def vitimaMenor (idade : Nat) (sofreuDano noAmbitoDeCrime : Bool) : Bool :=
  decide (idade < 18) && sofreuDano && noAmbitoDeCrime

/-- Relation to the deceased. -/
inductive Relacao67A
  | conjuge (separadoJudicialmente : Bool)
  | unidoDeFacto | descendente | ascendente | irmao | dependenteEconomico | outra
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 67-A n.º 1 c) (vigor 2023-02-15). "Familiares": spouse or partner, relatives in the direct line, siblings, economically dependent persons. -/
def familiar67A : Relacao67A → Bool
  | .outra => false
  | _ => true

/-- Source: DL 78/1987 [corpo] art. 67-A n.º 2 (vigor 2023-02-15). Order of those who count as victims through a death: spouse not judicially separated or partner, then descendants, then ascendants; the others have no place. -/
def ordem67A : Relacao67A → Option Nat
  | .conjuge false | .unidoDeFacto => some 1
  | .descendente => some 2
  | .ascendente => some 3
  | _ => none

structure Enlutado where
  relacao : Relacao67A
  /-- Suffered harm as a result of the death. -/
  dano : Bool
  /-- Author of the facts that caused the death. -/
  autorDaMorte : Bool
  deriving DecidableEq, Repr

def Enlutado.qualifica (e : Enlutado) : Bool :=
  familiar67A e.relacao && (ordem67A e.relacao).isSome && e.dano && !e.autorDaMorte

/-- Source: DL 78/1987 [corpo] art. 67-A n.ºs 1 a) ii) and 2 (vigor 2023-02-15). Victims through a death caused directly by a crime: relatives in the list of n.º 2, harmed by the death, not its author. `mortePorCrime`: the death was directly caused by a crime. `exclui`: an earlier class present excludes the later ones. -/
def vitimasPorMorte (exclui mortePorCrime : Bool) (es : List Enlutado) : List Enlutado :=
  let q := es.filter (fun e => mortePorCrime && e.qualifica)
  if exclui then
    q.filter (fun e => q.all (fun f =>
      decide ((ordem67A e.relacao).getD 4 ≤ (ordem67A f.relacao).getD 4)))
  else q

/-- Source: DL 78/1987 [corpo] art. 67-A n.ºs 1 b) and 3 (vigor 2023-02-15). Especially vulnerable victim: special fragility from age, health, disability or the consequences of the victimization (assessed), or always in violent crime, especially violent crime and terrorism. -/
def especialmenteVulneravel (vitima especialFragilidade criminalidadeViolenta criminalidadeEspecialmenteViolenta
    terrorismo : Bool) : Bool :=
  vitima && (especialFragilidade || criminalidadeViolenta || criminalidadeEspecialmenteViolenta || terrorismo)

/-- Siblings, economic dependants and the judicially separated spouse are "familiares" under n.º 1 c), yet never
victims through the death if the list of n.º 2 is exhaustive. (The notion in c) is still used by the
Estatuto da Vítima, Lei 130/2015, artigo 15.º.) -/
theorem sem_lugar_no_n2 (r : Relacao67A) (exclui mortePorCrime : Bool) (es : List Enlutado)
    (h : r = .irmao ∨ r = .dependenteEconomico ∨ r = .conjuge true) :
    familiar67A r = true ∧ ∀ e ∈ vitimasPorMorte exclui mortePorCrime es, e.relacao ≠ r := by
  refine ⟨by rcases h with rfl | rfl | rfl <;> rfl, ?_⟩
  intro e he hr
  have hq : e.qualifica = true := by
    unfold vitimasPorMorte at he
    cases exclui <;> simp only [Bool.false_eq_true, ↓reduceIte, List.mem_filter] at he
    · exact (Bool.and_eq_true_iff.mp he.2).2
    · exact (Bool.and_eq_true_iff.mp he.1.2).2
  rcases h with rfl | rfl | rfl <;> simp [Enlutado.qualifica, ordem67A, hr] at hq

/-! ## Arts. 72, 77, 78, 79: the civil claim -/

structure Processo72 where
  dependeDeQueixaOuAcusacaoParticular : Bool
  noticiaDoCrime : Date
  acusacao : Option Date
  ultimoAndamento : Date
  /-- b) closed, provisionally suspended, or extinguished before trial. -/
  arquivadoSuspensoOuExtinto : Bool
  /-- d) at the time of the accusation there was no harm yet, or it was unknown, wholly or in part. -/
  danosInexistentesOuDesconhecidos : Bool
  /-- e) the criminal sentence did not decide the claim (artigo 82.º n.º 3). -/
  sentencaNaoConheceuDoPedido : Bool
  /-- f) claim against the arguido and persons with merely civil liability, or only against these with the
  arguido called in as main party. -/
  responsaveisMeramenteCivis : Bool
  /-- g) the value allows the collective court in civil matters and the criminal case goes to a single judge. -/
  coletivoCivelESingularPenal : Bool
  sumarioOuSumarissimo : Bool
  /-- i) the injured person should have been told of the possibility of claiming (artigo 75.º n.º 1), and was not. -/
  faltouInformacao : Bool
  /-- i) the injured person should have been notified to claim (artigo 77.º n.º 2), and was not. -/
  faltouNotificacao : Bool

/-- Source: DL 78/1987 [corpo] art. 72 n.º 1 a) (vigor 1999-01-01). Eight months from the news of the crime passed without accusation, or the case has been still for eight months. -/
def oitoMeses72 (p : Processo72) (hoje : Date) : Bool :=
  let limite := addMonths p.noticiaDoCrime 8
  (decide (limite < hoje) && match p.acusacao with
    | none => true
    | some a => decide (limite < a)) ||
  decide (addMonths p.ultimoAndamento 8 < hoje)

/-- Source: DL 78/1987 [corpo] art. 72 n.º 1 a) to i) (vigor 1999-01-01). The claim for damages may be brought separately before the civil court: any one of the nine cases. -/
def emSeparado72 (p : Processo72) (hoje : Date) : Bool :=
  oitoMeses72 p hoje || p.arquivadoSuspensoOuExtinto || p.dependeDeQueixaOuAcusacaoParticular ||
  p.danosInexistentesOuDesconhecidos || p.sentencaNaoConheceuDoPedido || p.responsaveisMeramenteCivis ||
  p.coletivoCivelESingularPenal || p.sumarioOuSumarissimo || p.faltouInformacao || p.faltouNotificacao

/-- Source: DL 78/1987 [corpo] art. 72 n.º 2 (vigor 1999-01-01). Bringing the civil claim first, by the person entitled to the complaint or accusation, waives that right, in proceedings that depend on it. -/
def renunciaAQueixa72 (dependeDeQueixaOuAcusacaoParticular titularDoDireito pedidoCivelPrevio : Bool) : Bool :=
  dependeDeQueixaOuAcusacaoParticular && titularDoDireito && pedidoCivelPrevio

/-- Source: DL 78/1987 [corpo] art. 77 n.º 1 (vigor 2007-09-15). Claim of the Public Prosecutor or the assistente on day `d`: in the accusation itself, or in a separate articulated request within the period for the accusation. -/
def pedidoComAcusacao77 (naAcusacao : Bool) (termoAcusacao d : Nat) : Bool :=
  naAcusacao || decide (d ≤ termoAcusacao)

/-- Twenty days, doubled in cases declared of exceptional complexity (CPP artigo 107.º n.º 6). -/
def vinteDias (complexo : Bool) : Nat := if complexo then 40 else 20

/-- Source: DL 78/1987 [corpo] art. 77 n.ºs 2 and 3 (vigor 2007-09-15). Last day for the injured person's claim: 20 days from his own notification of the accusation (or, without one, the pronúncia) if he had declared the purpose to claim; if he had not, or was not notified, 20 days from the notification of the arguido. -/
def termoPedido77 (C : Cal) (corre complexo manifestouProposito : Bool) (notifLesado : Option Nat)
    (notifArguido : Nat) : Nat :=
  match manifestouProposito, notifLesado with
  | true, some n => fimPrazo C corre n (vinteDias complexo)
  | _, _ => fimPrazo C corre notifArguido (vinteDias complexo)

inductive Forma77 | requerimentoArticulado | requerimentoSemFormalidades
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 77 n.ºs 2 and 4 (vigor 2007-09-15). Forms open to the injured person, within the same periods: an articulated request; or, when the value would not require a lawyer in a separate action, a request free of formalities, even a statement in the record with the harm and the evidence. -/
def formaAdmitida77 (advogadoObrigatorioEmSeparado : Bool) : Forma77 → Bool
  | .requerimentoArticulado => true
  | .requerimentoSemFormalidades => !advogadoObrigatorioEmSeparado

/-- Source: DL 78/1987 [corpo] art. 77 n.º 5 (vigor 2007-09-15). Copies for the defendants and the registry are required, except with the informal request of n.º 4. -/
def exigeDuplicados77 : Forma77 → Bool
  | .requerimentoArticulado => true
  | .requerimentoSemFormalidades => false

/-- Someone who declared the purpose to claim and is notified no later than the arguido never has more time than
someone who declared nothing. -/
theorem quem_se_antecipa_perde_prazo (C : Cal) (corre complexo : Bool) (nl na : Nat) (o : Option Nat)
    (h : nl ≤ na) :
    termoPedido77 C corre complexo true (some nl) na ≤ termoPedido77 C corre complexo false o na :=
  fimPrazo_mono C corre h _

/-- Source: DL 78/1987 [corpo] art. 78 n.º 1 (vigor 1999-01-01). Last day to contest the civil claim: 20 days from the notification (doubled in exceptional complexity). -/
def termoContestacao78 (C : Cal) (corre complexo : Bool) (notif : Nat) : Nat :=
  fimPrazo C corre notif (vinteDias complexo)

/-- Source: DL 78/1987 [corpo] art. 78 n.ºs 1 and 2 (vigor 1999-01-01). A defence on day `d` is admissible: in time and drawn up in articles. -/
def contestacaoAdmissivel78 (C : Cal) (corre complexo : Bool) (notif d : Nat) (porArtigos : Bool) : Bool :=
  porArtigos && decide (notif ≤ d) && decide (d ≤ termoContestacao78 C corre complexo notif)

/-- Source: DL 78/1987 [corpo] art. 78 n.º 3 (vigor 1999-01-01). Facts taken as confessed for lack of defence: never, whether or not the defendant contested. -/
def confessaPorFalta78 (_contestou : Bool) : Bool := false

/-- Source: DL 78/1987 [corpo] art. 79 n.º 2 (vigor 2022-03-21). Maximum number of witnesses of each claimant, defendant or intervener: 10 if the claim exceeds the civil alçada of the Relação, 5 otherwise. -/
def maxTestemunhas79 (valor alcadaRelacao : Cents) : Nat := if alcadaRelacao < valor then 10 else 5

/-- Witnesses listed for fact `f`; each witness is given by the facts he is to be heard on. -/
def porFacto (rol : List (List Nat)) (f : Nat) : Nat := (rol.filter (·.contains f)).length

/-- Source: DL 78/1987 [corpo] art. 79 n.ºs 1, 2 and 3 (vigor 2022-03-21). A list of witnesses is admissible: presented with the pleading, within the maximum number and, above the alçada, with at most five witnesses for each fact in `factos`. -/
def rolAdmissivel79 (comOArticulado : Bool) (valor alcadaRelacao : Cents) (factos : List Nat)
    (rol : List (List Nat)) : Bool :=
  comOArticulado && decide (rol.length ≤ maxTestemunhas79 valor alcadaRelacao) &&
    (!decide (alcadaRelacao < valor) || factos.all (fun f => decide (porFacto rol f ≤ 5)))

/-- The limit of five per fact, written only for claims above the alçada, holds in every admissible list. -/
theorem cinco_por_facto (b : Bool) (v a : Cents) (factos : List Nat) (rol : List (List Nat))
    (h : rolAdmissivel79 b v a factos rol = true) : ∀ f ∈ factos, porFacto rol f ≤ 5 := by
  intro f hf
  simp only [rolAdmissivel79, maxTestemunhas79, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
    decide_eq_false_iff_not, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨-, h1⟩, h2⟩ := h
  have h3 : porFacto rol f ≤ rol.length := List.length_filter_le _ _
  rcases h2 with h2 | h2
  · rw [if_neg h2] at h1; omega
  · exact h2 f hf

/-! ## Arts. 84-C and 84-E: person affected by confiscation -/

/-- Source: DL 78/1987 [corpo] art. 84-C n.ºs 2 and 3 (vigor 1900-01-01). Form of the information on the status, rights and duties: document handed over at once or without undue delay; if there is none in a language the person understands, orally and with a document later. -/
def informacao84C (documentoEmLinguaCompreendida : Bool) : Informacao :=
  if documentoEmLinguaCompreendida then .documento else .oralEDocumentoPosterior

inductive Destinatario84C | proprio | representante
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 84-C n.ºs 1 and 4 (vigor 1900-01-01). Who receives the communication: the person affected, or whoever must represent a legal person or equivalent entity. -/
def destinatario84C (pessoaColetivaOuEquiparada : Bool) : Destinatario84C :=
  if pessoaColetivaOuEquiparada then .representante else .proprio

/-- What made the person "affected" (artigo 84.º-B n.º 1). -/
inductive Causa84B
  | apreensao | arresto | perda | recebimentoDoRequerimento | primeiraNotificacao
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 84-C n.º 5 (vigor 1900-01-01). The communication may be deferred to day `d`: the status comes from a decision of seizure or arrest, a reasoned decision says so, communicating would risk the result of measures of an investigation in course or about to start, and no more than 30 days passed since the seizure or arrest was carried out. -/
def podeDiferir84C (C : Cal) (corre : Bool) (causa : Causa84B) (decisaoFundamentada comprometeDiligencias : Bool)
    (efetivacao d : Nat) : Bool :=
  (decide (causa = .apreensao) || decide (causa = .arresto)) && decisaoFundamentada && comprometeDiligencias &&
    noPrazo C corre efetivacao 30 d

/-- Source: DL 78/1987 [corpo] art. 84-C n.º 6 (vigor 1900-01-01). Change or lifting of the seizure or arrest may be asked at any time after notification, whether or not the communication was deferred. -/
def podePedirRevogacao84C (notificada _foiDiferida : Bool) : Bool := notificada

inductive Ato84E
  | audienciaDeJulgamento | recurso
  | outro (faseDeJulgamento : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 78/1987 [corpo] art. 84-E n.ºs 2, 3 and 8 (vigor 1900-01-01). Representation by a lawyer is compulsory: in the trial hearing and in appeals, in every act once the request for confiscation is received, and in any act if the person is blind, deaf, mute, illiterate, ignorant of Portuguese, under 18 or unable to understand the case; but who waived the right to oppose has no lawyer taking part in the trial phase, only in appeals. -/
def advogadoObrigatorio84E (p : Pessoa) (requerimentoRecebido renunciouAOposicao : Bool) (a : Ato84E) : Bool :=
  match a with
  | .recurso => true
  | .audienciaDeJulgamento => !renunciouAOposicao
  | .outro julgamento =>
      !(renunciouAOposicao && julgamento) &&
        (requerimentoRecebido || p.limitada || decide (p.idade < 18))

/-- Source: DL 78/1987 [corpo] art. 84-E n.ºs 1, 3, 4 and 5 (vigor 1900-01-01). A lawyer is appointed to a person who has none: on request, when representation is compulsory or convenient, and always in the order that receives the request for confiscation. -/
def nomeacao84E (temAdvogado requereu obrigatorio conveniente requerimentoRecebido : Bool) : Bool :=
  !temAdvogado && (requereu || obrigatorio || conveniente || requerimentoRecebido)

/-- Source: DL 78/1987 [corpo] art. 84-E n.º 6 (vigor 1900-01-01). The person pays the fees of the appointed lawyer if the confiscation is declared, unless granted legal aid. -/
def pagaHonorarios84E (perdaDeclarada apoioJudiciario : Bool) : Bool := perdaDeclarada && !apoioJudiciario

/-- From 18 to 20 years of age, with no other condition: in an ordinary act before the request for confiscation is
received, a lawyer is compulsory for the arguido (64 n.º 1 d): under 21) and not for the person affected
(84-E n.º 3: under 18). `hr` leaves out the trial phase after a waiver of the right to oppose (84-E n.º 8), where
the person affected needs no lawyer at any age. -/
theorem idade_18_a_20 (p : Pessoa) (hp : p.limitada = false) (renunciou fase : Bool)
    (hr : (renunciou && fase) = false) :
    (defensorObrigatorio p (.outro false) = true ∧
      advogadoObrigatorio84E p false renunciou (.outro fase) = false) ↔ 18 ≤ p.idade ∧ p.idade < 21 := by
  by_cases h1 : p.idade < 18 <;> by_cases h2 : p.idade < 21 <;> cases renunciou <;> cases fase <;>
    simp_all [defensorObrigatorio, advogadoObrigatorio84E] <;> omega

end Law.Acts.DL_78_1987.P001
