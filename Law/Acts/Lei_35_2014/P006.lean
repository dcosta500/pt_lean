import Law.Common
import Law.Prazos.Counting

/-!
# LTFP (Lei 35/2014, annex): life of collective agreements, arbitration, conciliation, mediation, strikes

## Articles formalized
* Collective agreements: 373 (duration and renewal), 374 (denunciation), 375 (survival, lapse, arbitration).
* Arbitration: 381 (voluntary), 383 (constitution of the tribunal), 384 (lists of arbitrators).
* Conciliation and mediation: 388, 389, 391, 392.
* Strikes: 395 (who may call one), 396 (notice), 398 (services to be kept), 400 (arbitral college),
  402 (summary decision), 404 (decision).

## Modelling choices and readings
* General rule, art. 3 of the approving decree: «Os prazos previstos na LTFP contam-se nos termos do
  Código do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87 the day of the event is not
  counted (b)), the period is suspended on Saturdays, Sundays and holidays (c)), 24 or 48 hours are
  one or two days (e)), and an end on a day on which the service is closed moves to the next working
  day (f) and g)). So plain "dias" and "dias úteis" are counted alike (`fimPrazo`).
* Days are `Date.toDays` numbers, `C : Cal` is any holiday calendar (`Law.Prazos`). Moments are hour
  numbers: hour `h` belongs to day `h / 24`.
* 72 hours (383 n.º 4): CPA 87 e) names only 24 and 48. The two readings are in `Leitura72`; both
  skip the days of c), because the article says «no prazo de 72 horas».
* Notices of days (388 n.º 1 b), 396 n.º 1) are counted days between the two events, with no end to
  move. For the minimum distances in hours before a moment (398 n.º 6, 400 n.º 5, 404 n.º 1) the law
  does not say whether they are periods of 87 e) or real hours. Both readings are kept
  (`LeituraAntecedencia`), and the theorems on the timetable of the strike hold in both. In counted
  days they run back from the strike or the draw: one or two counted days are needed in
  `[act, target)`, where the day of the act may be one of them and the day of the target may not.
* Art. 404.º n.º 5: the 12 hours run hour by hour, on any day. Art. 402.º n.º 1 is the special rule:
  the arbitration may run «em qualquer dia do calendário».
* The one month of 384 n.º 2 ends on the same day of the next month, and that end moves. The other
  months and years (373 to 375, 384 n.º 4, 391 n.º 2) are durations or minimum distances:
  their end does not move. "Decorrido" and "após" hold from the next day.
* "Há menos de três anos" (402 n.º 5) is counted back from the day on which the court decides
  (`hoje`, `mesesAntes`), not from the last decision, and the corresponding day is already out.
* Art. 373.º: the minimum of one year of n.º 1 is applied to each of the periods that n.º 3 allows. It is not
  applied to renewals agreed under n.º 2 a), which the text leaves to the agreement.
* Art. 373.º gives no duration to an agreement that fixes none, though art. 374.º n.º 3 supposes such agreements. CT art.
  499.º n.º 2 (one year, renewed), which applies through art. 4.º, fills this. `termo373` needs a fixed period.
* Art. 374.º n.º 2: the notice exceeds three months when three months counted from it end before the term.
* Art. 375.º n.º 1: the text does not say from when the 18 months run. Both answers are kept (`Inicio375`).
* Art. 389.º n.º 1: the 15 days may bound the summons or the start of the procedure. Both are kept (`Leitura389`).
* Art. 395.º: "a maioria dos trabalhadores não esteja representada" has two readings (`Leitura395`).
* "Terceiro dia posterior" (398) and "quarto dia posterior" (400) name days of the calendar after
  the notice. They are read as not being periods in days, so CPA 87 c) and f) do not apply to them.
  The alternative is a period of three days, counted by the CPA under art. 3 of the decreto.
* Where the text does not say what starts a period (the draws by DGAEP in 381, 383, 388, 392; the month of
  384 n.º 2), the starting day is an argument.
* Judgments ("elementos idênticos", "meios idóneos", necessity, proportionality, ...) are `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `seguranca_sem_orgao`: art. 398.º n.º 1 orders the safety and maintenance services of art. 397.º n.º 3 to be defined by
  instrument or agreement, but n.ºs 2 and 3 (negotiation, then the arbitral college) speak only of "os serviços mínimos
  previstos no n.º 1 do artigo anterior". Textually, no body is given power to define the safety and maintenance services if
  there is neither instrument nor agreement. Depends on reading n.ºs 2 and 3 literally, without extension by analogy.
  It is not a gap in the duty itself: art. 397.º n.º 3 binds unions and workers directly, art. 396.º n.º 2 has the notice
  propose those services and n.º 6 of art. 398.º lets the public employer designate the workers. The same wording is in CT
  art. 538.º (applicable with adaptations by art. 394.º n.º 3), and art. 405.º and DL 259/2009 (minimum services only) do not
  fill it.

## Observations (not claimed as errors)
* `leituras395`: the readings differ exactly when the unions represent half of the workers.
* `greve_mais_de_um_quarto`: a strike called by an assembly has the votes of more than a quarter of the workers.
* `inicio375_ordem`, `caducidade_no_mes_21`: the two starts of the 18 months, and a limit valid for
  both.
* `conciliador_tem_dez_dias`: without tolerância de ponto, a draw at the end of its five working
  days leaves ten counted days of the 15 of art. 389.º n.º 1.
* `convocatoria_antes_do_fim_da_negociacao`: to have the college ready on the fourth day, the draw must be
  announced while the three days for an agreement are still running.
* `janela_da_decisao`, `esclarecimento_em_tempo`, `esclarecimento_sem_folga`: the timetable before a
  strike fits; if the hours before the strike are real hours, there is no slack at its end.

## Left out
* 375 n.º 2 as to what the agreed effects are; 381 n.ºs 5, 6, 8; 384 n.ºs 5, 6; 388 n.º 2 and 389 n.º 2 (DGAEP support
  and place); 392 n.ºs 5, 7, 11; 398 n.º 5 (posting); 400 n.ºs 7, 8 (minutes); 402 n.ºs 2 to 4; 404 n.ºs 4, 6.
* The effects of a defective notice or of a strike called by someone without power: these articles do not state them.
-/

namespace Law.Acts.Lei_35_2014.P006
open Law Law.Date Law.Prazos

/-! ## Common pieces -/

/-- Last hour of day `d`. -/
def ultimaHora (d : Nat) : Nat := 24 * d + 23

/-- Source: Lei 35/2014 [decreto] art. 3 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87. Last day of
a period of `n` days, plain or «úteis», counted from day `s`. -/
def fimPrazo (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- Source: Lei 35/2014 [decreto] art. 3 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 e). Last hour
of a period of `n` days from an event at hour `h`: one day for 24 hours, two for 48. -/
def fimPrazoHoras (C : Cal) (h n : Nat) : Nat := ultimaHora (fimPrazo C (h / 24) n)

/-- How a minimum distance of 24 or 48 hours before a moment is measured. -/
inductive LeituraAntecedencia
  /-- real hours, on any day of the calendar -/
  | horasSeguidas
  /-- one or two counted days, by CPA 87 c) and e) -/
  | diasContados
  deriving DecidableEq, Repr

/-- `ato` and `alvo` are hours; `dias` is 1 for 24 hours and 2 for 48. In `diasContados`, the
`dias`-th counted day from the day of the act, which may be the first, comes before the day of the
target: there are at least `dias` counted days in `[ato / 24, alvo / 24)`. -/
def comAntecedencia (C : Cal) (l : LeituraAntecedencia) (ato alvo dias : Nat) : Bool :=
  match l with
  | .horasSeguidas => decide (ato + 24 * dias ≤ alvo)
  | .diasContados => decide (addC C.biz (ato / 24 - 1) dias < alvo / 24)

/-- Counted days back from a target at hour 0. For Monday 16 March 2026, an act on Sunday at 23h is
late and one on Friday is in time; for Tuesday the 17th, 48 hours ask for the Friday before; for
Saturday the 14th, 24 hours are met by an act on Friday at hour 0. -/
theorem antecedencia_em_dias_contados :
    comAntecedencia pt .diasContados (24 * D 2026 3 15 + 23) (24 * D 2026 3 16) 1 = false ∧
    comAntecedencia pt .diasContados (24 * D 2026 3 13) (24 * D 2026 3 16) 1 = true ∧
    comAntecedencia pt .diasContados (24 * D 2026 3 15 + 23) (24 * D 2026 3 17) 2 = false ∧
    comAntecedencia pt .diasContados (24 * D 2026 3 13) (24 * D 2026 3 17) 2 = true ∧
    comAntecedencia pt .diasContados (24 * D 2026 3 13) (24 * D 2026 3 14) 1 = true := by
  decide +kernel

/-- `a` happened and not later than `limite`. -/
def emTempo (a : Option Nat) (limite : Nat) : Bool :=
  match a with | some x => decide (x ≤ limite) | none => false

/-- `a` happened from `inicio` to `limite`: the test for an act that answers the event of
`inicio`. -/
def emTempoDesde (inicio : Nat) (a : Option Nat) (limite : Nat) : Bool :=
  a.any (fun x => decide (inicio ≤ x)) && emTempo a limite

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Adding the same number of months keeps the order of dates. -/
theorem addMonths_mono (a b : Date) (k : Nat) (ha : a.valid = true) (hb : b.valid = true) (h : a ≤ b) :
    addMonths a k ≤ addMonths b k := by
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  have e1 := daysInMonth_le y m
  have e2 := daysInMonth_le y' m'
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at ha hb
  change y * 10000 + m * 100 + d ≤ y' * 10000 + m' * 100 + d' at h
  change (addMonths ⟨y, m, d⟩ k).key ≤ (addMonths ⟨y', m', d'⟩ k).key
  simp only [addMonths, key]
  by_cases hs : y = y' ∧ m = m'
  · obtain ⟨rfl, rfl⟩ := hs
    omega
  · have := daysInMonth_le (y + (m - 1 + k) / 12) ((m - 1 + k) % 12 + 1)
    omega

/-! ## Art. 373.º: duration and renewal -/

/-- What the agreement says about its renewal. -/
inductive Renovacao
  /-- it regulates it: the day on which the `k`-th renewal ends, `none` if there is no such renewal -/
  | prevista (fim : Nat → Option Date)
  /-- it says nothing -/
  | omissa

/-- Source: Lei 35/2014 [anexo] art. 373 n.ºs 1, 3 (vigor 1900-01-01). The periods (in months) that the agreement fixes for each
matter or homogeneous group of clauses are lawful: none is below one year. -/
def prazosLicitos (prazos : List Nat) : Bool := prazos.all (12 ≤ ·)

/-- Source: Lei 35/2014 [anexo] art. 373 n.ºs 1, 2 (vigor 1900-01-01). Last day of force of a matter whose agreed period is
`prazo` months, after `k` renewals: as the agreement provides, or else by successive periods of one year. -/
def termo373 (entradaEmVigor : Date) (prazo : Nat) (r : Renovacao) (k : Nat) : Option Date :=
  if k = 0 then some (addMonths entradaEmVigor prazo)
  else match r with
    | .prevista fim => fim k
    | .omissa => some (addMonths entradaEmVigor (prazo + 12 * k))

/-! ## Art. 374.º: denunciation -/

structure Denuncia where
  dia : Date
  porOutorgante : Bool
  porEscrito : Bool
  dirigidaAOutraParte : Bool
  comPropostaNegocial : Bool

/-- What the agreement says about its duration. -/
inductive Duracao
  /-- a period was fixed: `termo` is the end of that period or of the renewal under way -/
  | comPrazo (termo : Date)
  /-- no period was fixed -/
  | semPrazo (entradaEmVigor : Date)

/-- Source: Lei 35/2014 [anexo] art. 374 n.ºs 2, 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back in n.º 2. The moment of the denunciation is allowed: not
more than three months before the end of the current period, or, without a fixed period, after 10
months in force. -/
def momentoPermitido (d : Date) : Duracao → Bool
  | .comPrazo termo => decide (mesesAntes termo 3 ≤ d) && decide (d ≤ termo)
  | .semPrazo inicio => decide (addMonths inicio 10 < d)

/-- Period ending on 31 May: the denunciation may be made from 28 February on. -/
example :
    momentoPermitido ⟨2026, 2, 28⟩ (.comPrazo ⟨2026, 5, 31⟩) = true ∧
    momentoPermitido ⟨2026, 2, 27⟩ (.comPrazo ⟨2026, 5, 31⟩) = false := by decide

/-- Source: Lei 35/2014 [anexo] art. 374 n.ºs 1, 2, 3 (vigor 1900-01-01). The denunciation is valid: by a signatory, in writing, to the other
party, with a negotiating proposal, and at an allowed moment. -/
def denunciaValida (x : Denuncia) (a : Duracao) : Bool :=
  x.porOutorgante && x.porEscrito && x.dirigidaAOutraParte && x.comPropostaNegocial && momentoPermitido x.dia a

/-! ## Art. 375.º: survival, lapse and what remains -/

/-- From when the 18 months of n.º 1 run. -/
inductive Inicio375
  /-- from the end of the current period, as a renewal -/
  | doTermo
  /-- from the denunciation itself -/
  | daDenuncia
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 375 n.ºs 1, 2 (vigor 1900-01-01). Last day in force of an agreement validly denounced on `denuncia`,
whose current period ends on `termo`: 18 months more, after which it lapses. -/
def ultimoDiaSobrevigencia (i : Inicio375) (denuncia termo : Date) : Date :=
  match i with
  | .doTermo => addMonths termo 18
  | .daDenuncia => addMonths denuncia 18

/-- Counting from the denunciation never gives a later lapse than counting from the end of the period. -/
theorem inicio375_ordem (d t : Date) (hd : d.valid = true) (ht : t.valid = true) (h : d ≤ t) :
    ultimoDiaSobrevigencia .daDenuncia d t ≤ ultimoDiaSobrevigencia .doTermo d t :=
  addMonths_mono d t 18 hd ht h

/-- Number of the month of a date, counted from year 0. -/
def numeroDoMes (t : Date) : Nat := t.y * 12 + t.m

theorem numeroDoMes_addMonths (t : Date) (k : Nat) (h : 1 ≤ t.m) :
    numeroDoMes (addMonths t k) = numeroDoMes t + k := by
  simp only [numeroDoMes, addMonths]
  omega

/-- With a fixed period, the agreement lapses at the latest in the 21st month after that of a timely
denunciation, whichever way the 18 months are counted. -/
theorem caducidade_no_mes_21 (i : Inicio375) (d t : Date) (hd : d.valid = true)
    (ht : t.valid = true) (h : momentoPermitido d (.comPrazo t) = true) :
    numeroDoMes (ultimoDiaSobrevigencia i d t) ≤ numeroDoMes d + 21 := by
  simp only [momentoPermitido, Bool.and_eq_true, decide_eq_true_eq] at h
  have limite := h.1
  have fimDoMes := daysInMonth_le d.y d.m
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hd ht
  cases i
  · rw [ultimoDiaSobrevigencia, numeroDoMes_addMonths t 18 (by omega)]
    change (mesesAntes t 3).key ≤ d.key at limite
    simp only [mesesAntes, key] at limite
    simp only [numeroDoMes]
    omega
  · rw [ultimoDiaSobrevigencia, numeroDoMes_addMonths d 18 (by omega)]
    omega

/-- It can be a day or two past the corresponding day: denounced on 28 February 2026 for a period
that ends on 31 May, it lapses on 30 November 2027. -/
example :
    momentoPermitido ⟨2026, 2, 28⟩ (.comPrazo ⟨2026, 5, 31⟩) = true ∧
    ultimoDiaSobrevigencia .doTermo ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = ⟨2027, 11, 30⟩ := by decide

/-- Matters on which an agreement produces effects in the contracts. -/
inductive Materia | remuneracao | duracaoTempoTrabalho | outra
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 375 n.ºs 2, 3 (vigor 1900-01-01). Effects of the lapsed agreement that remain on `dia` (a day after the
lapse) for a matter. Until a new agreement or arbitral decision is in force, those the parties agreed or, failing that, those already
produced, in both cases only as to pay and working time (the list of a) and b) is read as qualifying both limbs). The other rights of the worker come from the law itself. -/
def efeitoMantido (acordoSobreEfeitos : Option (Materia → Bool)) (novoInstrumento : Option Date) (dia : Date)
    (jaProduzido : Bool) (m : Materia) : Bool :=
  let substituido := match novoInstrumento with | some n => decide (n ≤ dia) | none => false
  !substituido && match acordoSobreEfeitos with
    | some f => (m == .remuneracao || m == .duracaoTempoTrabalho) && f m
    | none => jaProduzido && (m == .remuneracao || m == .duracaoTempoTrabalho)

/-- Source: Lei 35/2014 [anexo] art. 375 n.º 4 (vigor 1900-01-01). Either party may start the necessary arbitration: one year has passed since
the lapse, there is no new agreement, the other means are exhausted, and the other party and DGAEP are told. -/
def podeAcionarArbitragemNecessaria (caducidade dia : Date) (novoAcordo outrosMeiosEsgotados : Bool)
    (comunicadoAOutraParte comunicadoADGAEP : Bool) : Bool :=
  decide (addMonths caducidade 12 < dia) && !novoAcordo && outrosMeiosEsgotados &&
    comunicadoAOutraParte && comunicadoADGAEP

/-! ## Art. 381.º: voluntary arbitration -/

/-- How an arbitrator came to sit. -/
inductive Origem
  /-- named by the party -/
  | parte
  /-- chosen by the two arbitrators of the parties -/
  | arbitros
  /-- drawn by lot by DGAEP -/
  | sorteio
  deriving DecidableEq, Repr

/-- The rules of n.ºs 3, 4 and 7, which apply when the parties agreed nothing else. -/
structure RegrasSupletivas381 where
  arbitros : Nat
  /-- how the third arbitrator is found, given whether the other two chose one -/
  terceiro : Bool → Origem
  /-- last day for the draw, from the day on which it is clear that no third arbitrator was chosen -/
  fimSorteio : Nat → Nat
  /-- last day to send the decision to the parties and to DGAEP, from the day of the decision -/
  fimEnvio : Nat → Nat

/-- Source: Lei 35/2014 [anexo] art. 381 n.ºs 1, 2, 3, 4, 7 (vigor 1900-01-01) and [decreto] art. 3.
Voluntary arbitration is open at any time and follows the agreement of the parties. Without one:
three arbitrators, the third chosen by the other two or drawn within five working days; decision
sent within 15 days. -/
def regras381 {α : Type} (acordo : Option α) (C : Cal) : α ⊕ RegrasSupletivas381 :=
  match acordo with
  | some a => .inl a
  | none => .inr
    { arbitros := 3
      terceiro := fun escolhido => if escolhido then .arbitros else .sorteio
      fimSorteio := fun falta => fimPrazo C falta 5
      fimEnvio := fun decisao => fimPrazo C decisao 15 }

/-! ## Art. 383.º: constitution of the tribunal in necessary arbitration -/

/-- Source: Lei 35/2014 [anexo] art. 383 n.º 1 (vigor 1900-01-01). The arbitration was duly started: a reasoned communication of one party to the
other and to DGAEP. -/
def acionadaRegularmente (fundamentada aOutraParte aDGAEP : Bool) : Bool := fundamentada && aOutraParte && aDGAEP

/-- Source: Lei 35/2014 [anexo] art. 383 n.º 3 (vigor 1900-01-01) and [decreto] art. 3. Last hour
for each party to name its arbitrator: 48 hours (two days) from the communication. -/
def fimNomeacao (C : Cal) (comunicacao : Nat) : Nat := fimPrazoHoras C comunicacao 2

/-- Source: Lei 35/2014 [anexo] art. 383 n.ºs 3, 4 (vigor 1900-01-01) and [decreto] art. 3. Last
hour to tell the others who was named or chosen: 24 hours (one day) from the naming. -/
def fimComunicacao (C : Cal) (nomeacao : Nat) : Nat := fimPrazoHoras C nomeacao 1

/-- How the 72 hours of n.º 4 are counted. -/
inductive Leitura72
  /-- three days, by analogy with CPA 87 e) -/
  | tresDias
  /-- 72 hours that skip Saturdays, Sundays and holidays (CPA 87 c)) -/
  | horasUteis
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 383 n.ºs 4, 5 (vigor 1900-01-01) and [decreto] art. 3. Last
hour to choose the third arbitrator: 72 hours from the communication of the arbitrators of the
parties (the later one). In `horasUteis`, a day that does not count starts to run at the next one
that does. -/
def fimEscolhaTerceiro (C : Cal) (l : Leitura72) (comunicacaoA comunicacaoB : Nat) : Nat :=
  let h := max comunicacaoA comunicacaoB
  let ultimo := addC C.biz (h / 24) 3
  if l = .horasUteis && C.opn ultimo && C.biz (h / 24) then 24 * ultimo + h % 24
  else fimPrazoHoras C h 3

/-- Told on Friday, 8 January 2027, at 10h: the choice is due on Wednesday 13, by the end of the day
or by 10h. -/
example :
    fimEscolhaTerceiro pt .tresDias (24 * D 2027 1 8 + 10) 0 = 24 * D 2027 1 13 + 23 ∧
    fimEscolhaTerceiro pt .horasUteis (24 * D 2027 1 8 + 10) 0 = 24 * D 2027 1 13 + 10 := by
  decide +kernel

/-- Source: Lei 35/2014 [anexo] art. 383 n.ºs 5, 6 (vigor 1900-01-01) and [decreto] art. 3. Last day
for DGAEP to draw a missing arbitrator (of a party, or the third): five working days from the day
`falta` on which it is missing. -/
def fimSorteio383 (C : Cal) (falta : Nat) : Nat := fimPrazo C falta 5

/-- Source: Lei 35/2014 [anexo] art. 383 n.ºs 2, 3, 5 (vigor 1900-01-01) and [decreto] art. 3. Where
the arbitrator of a party comes from: named by it within 48 hours; otherwise drawn from the list of
its side, unless it offers another within 48 hours of the draw. All moments are hours.

An arbitrator named before the communication counts: the draw is only for «No caso de não ter sido
feita a nomeação» (n.º 5). In the other reading only one named «Nas 48 horas subsequentes à
comunicação» (n.º 3) counts. The one offered «em sua substituição» comes after the draw. -/
def arbitroDaParte (C : Cal) (comunicacao : Nat) (nomeado : Option Nat) (sorteio : Nat)
    (oferecido : Option Nat) : Origem :=
  if emTempo nomeado (fimNomeacao C comunicacao) then .parte
  else if emTempoDesde sorteio oferecido (fimPrazoHoras C sorteio 2) then .parte
  else .sorteio

/-- Source: Lei 35/2014 [anexo] art. 383 n.ºs 2, 4, 6 (vigor 1900-01-01) and [decreto] art. 3. Where
the third arbitrator comes from: chosen in time by the other two, or drawn from the list of
presiding arbitrators.

A choice made before the communications counts: the draw is only for «No caso de não ter sido feita
a escolha» (n.º 6). In the other reading only one made in the 72 hours «a contar da comunicação»
(n.º 4) counts. -/
def terceiroArbitro (C : Cal) (l : Leitura72) (comunicacaoA comunicacaoB : Nat)
    (escolhido : Option Nat) : Origem :=
  if emTempo escolhido (fimEscolhaTerceiro C l comunicacaoA comunicacaoB) then .arbitros
  else .sorteio

/-- Source: Lei 35/2014 [anexo] art. 383 n.º 7 (vigor 1900-01-01). Hour at which the draw takes place: the hour set, if all the representatives are there;
otherwise one hour later, with those present. -/
def horaDoSorteio383 (marcada : Nat) (todosPresentes : Bool) : Nat := if todosPresentes then marcada else marcada + 1

/-! ## Art. 384.º: lists of arbitrators -/

inductive Lado | trabalhadores | empregadoresPublicos
  deriving DecidableEq, Repr

inductive Elaborador | confederacoesSindicais | membroDoGoverno | presidenteCES
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 384 n.ºs 1, 2 (vigor 1900-01-01). Who draws up the list of a side: the union confederations or the member of the
Government; if they did not do so as n.º 1 requires (eight arbitrators), the president of the CES. -/
def quemElabora (l : Lado) (elaborada : Option Nat) : Elaborador :=
  if elaborada = some 8 then
    match l with
    | .trabalhadores => .confederacoesSindicais
    | .empregadoresPublicos => .membroDoGoverno
  else .presidenteCES

/-- Source: Lei 35/2014 [anexo] art. 384 n.º 2 (vigor 1900-01-01) and [decreto] art. 3. Last day for
the president of the CES to draw up the missing list: one month from the day `devolucao` on which
the task passes to him. -/
def fimListaCES (C : Cal) (devolucao : Date) : Nat := roll C.opn (addMonths devolucao 1).toDays

inductive Conselho | magistratura | tribunaisAdministrativos | ministerioPublico
  deriving DecidableEq, Repr

structure ArbitroPresidente where
  indicadoPor : Conselho
  /-- "juízes ou magistrados jubilados" -/
  juizOuMagistradoJubilado : Bool

/-- Source: Lei 35/2014 [anexo] art. 384 n.º 3 (vigor 1900-01-01). The list of presiding arbitrators is properly made up: only retired judges or
magistrates, three from each of the three councils. -/
def listaPresidentesRegular (l : List ArbitroPresidente) : Bool :=
  l.all (·.juizOuMagistradoJubilado) &&
    [Conselho.magistratura, .tribunaisAdministrativos, .ministerioPublico].all
      fun c => (l.filter (·.indicadoPor == c)).length == 3

/-- Source: Lei 35/2014 [anexo] art. 384 n.º 4 (vigor 1900-01-01). A list that took effect on `inicio` is in force on `dia`: three years. -/
def listaEmVigor (inicio dia : Date) : Bool := decide (inicio ≤ dia) && decide (dia ≤ addMonths inicio 36)

/-! ## Arts. 388.º and 389.º: conciliation -/

/-- Who promotes the conciliation. -/
inductive Promotor
  | acordoDasPartes
  /-- one party; `avisoEscrito` is the day of its written notice to the other -/
  | umaParte (faltaDeRespostaAProposta : Bool) (avisoEscrito : Option Nat)

/-- Source: Lei 35/2014 [anexo] art. 388 n.º 1 (vigor 1900-01-01) and [decreto] art. 3. Whether
conciliation may be promoted on `dia`: by agreement at any time; by one party if its proposal (to
make or revise the agreement) had no reply, or otherwise after eight days' written notice.

`none`: the collective agreement regulates conciliation and the article does not apply. -/
def conciliacaoAdmissivel (C : Cal) (regulamentacaoConvencional : Bool) (dia : Nat)
    (p : Promotor) : Option Bool :=
  if regulamentacaoConvencional then none
  else some <| match p with
    | .acordoDasPartes => true
    | .umaParte true _ => true
    | .umaParte false (some a) => decide (addC C.biz a 8 < dia)
    | .umaParte false none => false

/-- Source: Lei 35/2014 [anexo] art. 388 n.ºs 2, 4 (vigor 1900-01-01). The request is in order: made to DGAEP and stating its object. -/
def requerimentoConciliacaoRegular (aDGAEP indicaObjeto : Bool) : Bool := aDGAEP && indicaObjeto

/-- Source: Lei 35/2014 [anexo] art. 388 n.ºs 2, 3 (vigor 1900-01-01) and [decreto] art. 3. Last day
for DGAEP to draw the conciliator from the presiding arbitrators: five working days from `inicio`
(the text does not name the event; naturally the request). -/
def fimSorteioConciliador (C : Cal) (inicio : Nat) : Nat := fimPrazo C inicio 5

/-- What the 15 days of art. 389.º n.º 1 limit. -/
inductive Leitura389
  /-- the day of the summons -/
  | convocatoria
  /-- the day on which the procedure starts -/
  | inicio
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 389 n.º 1 (vigor 1900-01-01) and [decreto] art. 3. The
conciliator summoned the parties in time: within 15 days of the request, and not before it. In both
readings the summons comes after the request, which it answers, and not after the start of the
procedure, for which it is made («para o início do procedimento»); the same day counts. -/
def convocatoriaEmTempo (C : Cal) (r : Leitura389) (pedido convocatoria inicio : Nat) : Bool :=
  decide (pedido ≤ convocatoria) && decide (convocatoria ≤ inicio) &&
    match r with
    | .convocatoria => decide (convocatoria ≤ fimPrazo C pedido 15)
    | .inicio => decide (inicio ≤ fimPrazo C pedido 15)

/-- A summons from the day before the request is refused, in both readings, and one from the same
day is accepted. -/
example (r : Leitura389) :
    convocatoriaEmTempo pt r 1000 999 1005 = false ∧
      convocatoriaEmTempo pt r 1000 1000 1005 = true := by
  cases r <;> decide +kernel

/-- A summons from the day after the start is refused, in both readings, and one from the day of the
start is accepted. -/
example (r : Leitura389) :
    convocatoriaEmTempo pt r 1000 1006 1005 = false ∧
      convocatoriaEmTempo pt r 1000 1005 1005 = true := by
  cases r <;> decide +kernel

/-- Source: Lei 35/2014 [anexo] art. 389 n.º 3 (vigor 1900-01-01). Whether the conciliator must invite someone who takes part in the negotiation: when the
conciliation is about the revision of an agreement and that party did not ask for it. -/
def deveConvidar (objetoRevisao parteNoProcessoNegocial requereu : Bool) : Bool :=
  objetoRevisao && parteNoProcessoNegocial && !requereu

/-- Source: Lei 35/2014 [anexo] art. 389 n.º 4 (vigor 1900-01-01) and [decreto] art. 3. Last day to
answer the invitation: five working days. -/
def fimRespostaConvite (C : Cal) (convite : Nat) : Nat := fimPrazo C convite 5

/-- Source: Lei 35/2014 [anexo] art. 389 n.º 5 (vigor 1900-01-01). A party breaches its duty if it does not attend a conciliation meeting. -/
def faltaAReuniao (parte compareceu : Bool) : Bool := parte && !compareceu

/-- If DGAEP draws the conciliator at the end of its five working days, and there is no tolerância
de ponto, ten counted days are left of the 15 of art. 389.º n.º 1. -/
theorem conciliador_tem_dez_dias (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (s : Nat) : fimPrazo C (fimSorteioConciliador C s) 10 = fimPrazo C s 15 := by
  have h5 := cpa_transfer_idle C ht ha s 4
  have h10 := cpa_transfer_idle C ht ha (addC C.biz s 5) 9
  have h15 := cpa_transfer_idle C ht ha s 14
  have soma := addC_add C.biz s 5 10
  unfold fimSorteioConciliador fimPrazo
  exact ((congrArg (cpaEnd C false · 10) h5).trans h10).trans (soma.symm.trans h15.symm)

/-! ## Arts. 391.º and 392.º: mediation -/

/-- Source: Lei 35/2014 [anexo] art. 391 n.ºs 1, 2, 3 (vigor 1900-01-01). Whether mediation may be requested on `dia`, stating its object: by agreement at any time;
failing agreement, by one party at DGAEP, one month after the conciliation started. -/
def mediacaoAdmissivel (acordo : Bool) (inicioConciliacao : Option Date) (dia : Date) (naDGAEP indicaObjeto : Bool) : Bool :=
  indicaObjeto && (acordo ||
    (naDGAEP && match inicioConciliacao with | some c => decide (addMonths c 1 < dia) | none => false))

/-- Source: Lei 35/2014 [anexo] art. 392 n.ºs 1, 2 (vigor 1900-01-01) and [decreto] art. 3. Last day
for DGAEP to draw the mediator from the presiding arbitrators: five working days from `inicio` (the
text does not name the event; naturally the request). -/
def fimSorteioMediador (C : Cal) (inicio : Nat) : Nat := fimPrazo C inicio 5

/-- Who settles the object of the mediation. -/
inductive FixaObjeto | partes | mediador
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 392 n.ºs 3, 4 (vigor 1900-01-01). The mediator must ask the other party about the object when only one party requested the
mediation; and who settles the object: the parties, or the mediator if they disagree. -/
def objetoDaMediacao (requeridaPorUmaSo discordam : Bool) : Bool × FixaObjeto :=
  (requeridaPorUmaSo, if discordam then .mediador else .partes)

/-- Source: Lei 35/2014 [anexo] art. 392 n.º 6 (vigor 1900-01-01). A party breaches its duty if it misses a meeting called by the mediator. -/
def faltaAReuniaoMediacao (convocadaPeloMediador compareceu : Bool) : Bool := convocadaPeloMediador && !compareceu

/-- Source: Lei 35/2014 [anexo] art. 392 n.º 8 (vigor 1900-01-01) and [decreto] art. 3. The proposal
was sent as it should: by registered letter, within 30 days of the mediator's appointment, and not
before it. -/
def propostaRegular (C : Cal) (nomeacao envio : Nat) (cartaRegistada : Bool) : Bool :=
  cartaRegistada && decide (nomeacao ≤ envio) && decide (envio ≤ fimPrazo C nomeacao 30)

/-- The proposal as one party dealt with it. -/
structure Resposta where
  recebida : Nat
  /-- day of a written acceptance; `none` for a refusal, silence or an oral acceptance -/
  aceiteEscrito : Option Nat

/-- Source: Lei 35/2014 [anexo] art. 392 n.º 9 (vigor 1900-01-01) and [decreto] art. 3. The proposal
is accepted only if both parties accept it in writing, each within 10 days of receiving it;
otherwise it counts as refused. -/
def propostaAceite (C : Cal) (a b : Resposta) : Bool :=
  emTempoDesde a.recebida a.aceiteEscrito (fimPrazo C a.recebida 10) &&
    emTempoDesde b.recebida b.aceiteEscrito (fimPrazo C b.recebida 10)

/-- Source: Lei 35/2014 [anexo] art. 392 n.º 10 (vigor 1900-01-01) and [decreto] art. 3. The
mediator told both parties the outcome as he should: at the same time, after the period to accept
has ended for both, and within the next five days. -/
def resultadoComunicadoRegularmente (C : Cal) (a b : Resposta) (comunicacaoA comunicacaoB : Nat) : Bool :=
  let fim := max (fimPrazo C a.recebida 10) (fimPrazo C b.recebida 10)
  comunicacaoA == comunicacaoB && decide (fim < comunicacaoA) &&
    decide (comunicacaoA ≤ fimPrazo C fim 5)

/-! ## Art. 395.º: who may call a strike -/

/-- "a maioria dos trabalhadores não esteja representada por associações sindicais". -/
inductive Leitura395
  /-- more than half are not represented -/
  | maioriaNaoRepresentada
  /-- it is not the case that more than half are represented -/
  | naoHaMaioriaRepresentada
  deriving DecidableEq, Repr

structure Assembleia where
  trabalhadores : Nat
  representadosPorSindicatos : Nat
  convocantes : Nat
  expressamenteConvocadaParaAGreve : Bool
  votantes : Nat
  aFavor : Nat
  votoSecreto : Bool

/-- The unions do not represent the majority of the workers of the body or service. -/
def semMaioriaSindical (r : Leitura395) (a : Assembleia) : Bool :=
  match r with
  | .maioriaNaoRepresentada => decide (a.trabalhadores < 2 * (a.trabalhadores - a.representadosPorSindicatos))
  | .naoHaMaioriaRepresentada => decide (2 * a.representadosPorSindicatos ≤ a.trabalhadores)

/-- Source: Lei 35/2014 [anexo] art. 395 (vigor 1900-01-01). The assembly validly decided a strike: the majority is not represented by unions; it was expressly called for
that by 20 % or 200 workers; most workers of the service voted; and most voters approved, by secret ballot. -/
def assembleiaDeclaraGreve (r : Leitura395) (a : Assembleia) : Bool :=
  semMaioriaSindical r a &&
    a.expressamenteConvocadaParaAGreve && (decide (a.trabalhadores ≤ 5 * a.convocantes) || decide (200 ≤ a.convocantes)) &&
    decide (a.trabalhadores < 2 * a.votantes) && a.votoSecreto && decide (a.votantes < 2 * a.aFavor)

/-- Source: Lei 35/2014 [anexo] art. 395 (vigor 1900-01-01). A strike may be called by a union, whose right is untouched, or by the assembly. -/
def greveDeclaradaPorQuemPode (r : Leitura395) (associacaoSindical : Bool) (assembleia : Option Assembleia) : Bool :=
  associacaoSindical || match assembleia with | some a => assembleiaDeclaraGreve r a | none => false

/-- The two readings differ exactly when the unions represent half of the workers. -/
theorem leituras395 (a : Assembleia) (h : a.representadosPorSindicatos ≤ a.trabalhadores) :
    semMaioriaSindical .maioriaNaoRepresentada a ≠ semMaioriaSindical .naoHaMaioriaRepresentada a ↔
      2 * a.representadosPorSindicatos = a.trabalhadores := by
  simp only [semMaioriaSindical, ne_eq, decide_eq_decide]
  omega

/-- A strike called by an assembly has in favour more than a quarter of all the workers of the service. -/
theorem greve_mais_de_um_quarto (r : Leitura395) (a : Assembleia) (h : assembleiaDeclaraGreve r a = true) :
    a.trabalhadores < 4 * a.aFavor := by
  simp [assembleiaDeclaraGreve] at h
  omega

/-! ## Art. 396.º: notice of the strike -/

/-- Source: Lei 35/2014 [anexo] art. 396 n.º 1 (vigor 1900-01-01). Working days of notice: 5, or 10 in bodies or services that meet imperative social needs. -/
def diasDeAviso (necessidadesImpreteriveis : Bool) : Nat := if necessidadesImpreteriveis then 10 else 5

/-- Source: Lei 35/2014 [anexo] art. 396 n.º 1 (vigor 1900-01-01) and [decreto] art. 3. First day on
which a strike announced on day `aviso` may start: the day after the working days of notice have
gone by. -/
def primeiroDiaDeGreve (C : Cal) (necessidadesImpreteriveis : Bool) (aviso : Nat) : Nat :=
  addC C.biz aviso (diasDeAviso necessidadesImpreteriveis) + 1

structure AvisoPrevio where
  dia : Nat
  porEntidadeComLegitimidade : Bool
  aoEmpregadorPublico : Bool
  aoGovernoAdministracaoPublica : Bool
  aosRestantesMembrosCompetentes : Bool
  /-- in writing, through the media, or otherwise suitable -/
  meioIdoneo : Bool
  propostaServicosSeguranca : Bool
  propostaServicosMinimos : Bool

/-- Source: Lei 35/2014 [anexo] art. 396 n.ºs 1, 2 (vigor 1900-01-01). The notice of a strike starting on day `inicioGreve` is in order: author, addressees, means,
working days, the proposal on safety and maintenance services and, where imperative social needs are at stake, one on minimum services. -/
def avisoRegular (C : Cal) (necessidadesImpreteriveis : Bool) (a : AvisoPrevio) (inicioGreve : Nat) : Bool :=
  a.porEntidadeComLegitimidade && a.aoEmpregadorPublico && a.aoGovernoAdministracaoPublica &&
    a.aosRestantesMembrosCompetentes && a.meioIdoneo &&
    decide (primeiroDiaDeGreve C necessidadesImpreteriveis a.dia ≤ inicioGreve) &&
    a.propostaServicosSeguranca && (!necessidadesImpreteriveis || a.propostaServicosMinimos)

/-! ## Art. 398.º: services to be kept during the strike -/

inductive Servicos
  /-- minimum services for imperative social needs (art. 397.º n.º 1) -/
  | minimos
  /-- safety and maintenance of equipment and premises (art. 397.º n.º 3) -/
  | segurancaEManutencao
  deriving DecidableEq, Repr

inductive Definicao
  /-- collective instrument or agreement with the workers' representatives -/
  | instrumentoOuAcordo
  /-- negotiation called by the member of the Government -/
  | negociacao
  | colegioArbitral
  /-- the article gives the power to define to nobody (the duty of art. 397.º n.º 3 still binds) -/
  | ninguem
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 398 n.ºs 1, 2, 3 (vigor 1900-01-01). Who defines, on day `dia`, the services to be kept in a strike announced on day `aviso`.

`acordo` is the day of an agreement. Minimum services not settled by instrument or agreement are negotiated until the end of the third day after the
notice, and then belong to an arbitral college of three. N.ºs 2 and 3 speak only of the minimum services of art. 397.º n.º 1. -/
def quemDefine (s : Servicos) (previstoEmInstrumento : Bool) (acordo : Option Nat) (aviso dia : Nat) : Definicao :=
  if previstoEmInstrumento || emTempo acordo dia then .instrumentoOuAcordo
  else match s with
    | .minimos => if dia ≤ aviso + 3 then .negociacao else .colegioArbitral
    | .segurancaEManutencao => .ninguem

/-- **Finding** (depends on a literal reading of n.ºs 2 and 3): no body is given the power to define the services exactly in the case of safety and maintenance
services with neither instrument nor agreement. Minimum services always have a body. The duty of art. 397.º n.º 3 still binds directly. -/
theorem seguranca_sem_orgao (s : Servicos) (p : Bool) (acordo : Option Nat) (aviso dia : Nat) :
    quemDefine s p acordo aviso dia = .ninguem ↔
      s = .segurancaEManutencao ∧ p = false ∧ emTempo acordo dia = false := by
  cases s <;> cases p <;> cases h : emTempo acordo dia <;> simp [quemDefine, h]
  split <;> simp

/-- Source: Lei 35/2014 [anexo] art. 398 n.º 4 (vigor 1900-01-01) and [decreto] art. 3. Last hour
for the public employer to tell DGAEP that the agreement of n.º 2 has to be negotiated: 24 hours
(one day) from receiving the notice. -/
def fimComunicacaoDGAEP (C : Cal) (rececaoAviso : Nat) : Nat := fimPrazoHoras C rececaoAviso 1

/-- Source: Lei 35/2014 [anexo] art. 398 n.º 5 (vigor 1900-01-01). The decision of the college has effect at hour `h`: from its notification to both the workers'
representatives and those of the public employers. -/
def decisaoProduzEfeitos (notificadaTrabalhadores notificadaEmpregadores : Option Nat) (h : Nat) : Bool :=
  emTempo notificadaTrabalhadores h && emTempo notificadaEmpregadores h

inductive Designante | representantesDosTrabalhadores | empregadorPublico
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 398 n.º 6 (vigor 1900-01-01) and [decreto] art. 3. Who
designates the workers that provide the services: their representatives, until 24 hours before the
strike starts; if they did not, the public employer. -/
def quemDesigna (C : Cal) (l : LeituraAntecedencia) (designacaoDosRepresentantes : Option Nat)
    (inicioGreve : Nat) : Designante :=
  match designacaoDosRepresentantes with
  | some d =>
    if comAntecedencia C l d inicioGreve 1 then .representantesDosTrabalhadores
    else .empregadorPublico
  | none => .empregadorPublico

/-- Source: Lei 35/2014 [anexo] art. 398 n.º 7 (vigor 1900-01-01). The definition of minimum services respects the three principles, which are for judgment. -/
def definicaoRespeitaPrincipios (necessaria adequada proporcional : Bool) : Bool := necessaria && adequada && proporcional

/-! ## Art. 400.º: the arbitral college -/

/-- Source: Lei 35/2014 [anexo] art. 400 n.º 1 (vigor 1900-01-01). Day on which the member of the Government declares the college constituted: the fourth after the notice. -/
def diaConstituicaoColegio (aviso : Nat) : Nat := aviso + 4

/-- Source: Lei 35/2014 [anexo] art. 400 n.ºs 2, 3 (vigor 1900-01-01). The numbered balls for one list: its arbitrators in alphabetical order (`antes`), leaving out those
legally barred in the case. Ball `i` is the arbitrator in position `i`. -/
def bolas {α : Type} (antes : α → α → Bool) (impedido : α → Bool) (lista : List α) : List α :=
  (lista.mergeSort antes).filter fun x => !impedido x

/-- Source: Lei 35/2014 [anexo] art. 400 n.ºs 3, 4 (vigor 1900-01-01). Outcome of a draw in which the balls came out in the order `ordem`: the first is the sitting
arbitrator, the others his substitutes. `none` if not every ball was drawn once, or there was none. -/
def resultadoSorteio {α : Type} (bs : List α) (ordem : List Nat) : Option (α × List α) :=
  if ordem.isPerm (List.range bs.length) then
    match ordem.filterMap (bs[·]?) with
    | [] => none
    | efetivo :: suplentes => some (efetivo, suplentes)
  else none

/-- Source: Lei 35/2014 [anexo] art. 400 n.º 5 (vigor 1900-01-01) and [decreto] art. 3. The
representatives were told of the day and hour of the draw at least 24 hours before. -/
def convocatoriaSorteioRegular (C : Cal) (l : LeituraAntecedencia) (notificacao sorteio : Nat) :
    Bool :=
  comAntecedencia C l notificacao sorteio 1

/-- Source: Lei 35/2014 [anexo] art. 400 n.º 6 (vigor 1900-01-01). Number of DGAEP workers designated to attend the draw: one for each absent representative. -/
def trabalhadoresDGAEPNoSorteio (presenteTrabalhadores presenteEmpregadores : Bool) : Nat :=
  (if presenteTrabalhadores then 0 else 1) + (if presenteEmpregadores then 0 else 1)

structure AmbitoGreve where
  inicio : Nat
  fim : Nat
  /-- areas and sectors covered, as codes -/
  areas : List Nat
  setores : List Nat

/-- Two strikes coincide, in whole or in part, in period, in area and in sector. -/
def coincidem (a b : AmbitoGreve) : Bool :=
  decide (a.inicio ≤ b.fim) && decide (b.inicio ≤ a.fim) && a.areas.any (b.areas.contains ·) && a.setores.any (b.setores.contains ·)

/-- Source: Lei 35/2014 [anexo] art. 400 n.º 9 (vigor 1900-01-01). The member of the Government may give the decision to the college of another strike: it is still pending there,
the strikes coincide at least in part, and that college agrees. -/
def podeRemeterAOutroColegio (estaGreve outraGreve : AmbitoGreve) (pendente parecerFavoravel : Bool) : Bool :=
  pendente && coincidem estaGreve outraGreve && parecerFavoravel

/-- For the college to be drawn by the end of the fourth day, the representatives must be told of the draw before the end of the third day, while the
agreement that would make it useless is still possible. -/
theorem convocatoria_antes_do_fim_da_negociacao (C : Cal) (l : LeituraAntecedencia)
    (aviso notificacao sorteio : Nat)
    (h1 : convocatoriaSorteioRegular C l notificacao sorteio = true)
    (h2 : sorteio ≤ ultimaHora (diaConstituicaoColegio aviso)) :
    quemDefine .minimos false none aviso (notificacao / 24) = .negociacao := by
  have h3 := addC_ge C.biz (notificacao / 24 - 1) 1
  simp only [ultimaHora, diaConstituicaoColegio] at h2
  have h4 : notificacao / 24 ≤ aviso + 3 := by
    cases l <;> simp [convocatoriaSorteioRegular, comAntecedencia] at h1 <;> omega
  simp [quemDefine, emTempo, h4]

/-! ## Art. 402.º: start and summary decision -/

/-- An earlier decision on minimum services, as compared with the case under way. -/
structure DecisaoAnterior where
  data : Date
  mesmasPartes : Bool
  elementosRelevantesIdenticos : Bool
  /-- decided as the tribunal now intends to decide -/
  mesmoSentido : Bool

/-- Source: Lei 35/2014 [anexo] art. 402 n.º 1 (vigor 1900-01-01). The arbitration may be under way at hour `h`: any day, from the notification of the arbitrators drawn. -/
def arbitragemIniciada (notificacaoArbitros h : Nat) : Bool := decide (notificacaoArbitros ≤ h)

/-- The tribunal may decide at once, without hearing the parties or taking evidence: at least three
decisions to the same effect, with the same parties and identical relevant elements, the last less
than three years old, and equal circumstances now.

Source: Lei 35/2014 [anexo] art. 402 n.º 5 (vigor 1900-01-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def decisaoImediataAdmissivel (anteriores : List DecisaoAnterior) (hoje : Date)
    (iguaisCircunstancias : Bool) : Bool :=
  let l := anteriores.filter fun d =>
    d.mesmasPartes && d.elementosRelevantesIdenticos && d.mesmoSentido
  decide (3 ≤ l.length) &&
    l.any (fun d => decide (d.data ≤ hoje) && decide (mesesAntes hoje 36 < d.data)) &&
    iguaisCircunstancias

/-- On 28 February 2027 a last decision of 29 February 2024 is less than three years old. -/
example :
    let d (x : Date) : DecisaoAnterior := ⟨x, true, true, true⟩
    let antigas := [d ⟨2022, 5, 2⟩, d ⟨2023, 5, 2⟩]
    decisaoImediataAdmissivel (d ⟨2024, 2, 29⟩ :: antigas) ⟨2027, 2, 28⟩ true = true ∧
    decisaoImediataAdmissivel (d ⟨2024, 2, 28⟩ :: antigas) ⟨2027, 2, 28⟩ true = false := by
  decide

/-! ## Art. 404.º: the decision -/

/-- Source: Lei 35/2014 [anexo] art. 404 n.º 1 (vigor 1900-01-01) and [decreto] art. 3. The decision
was notified in time: at least 48 hours before the strike starts. -/
def decisaoNotificadaEmTempo (C : Cal) (l : LeituraAntecedencia) (notificacao inicioGreve : Nat) :
    Bool :=
  comAntecedencia C l notificacao inicioGreve 2

structure DecisaoArbitral where
  arbitros : Nat
  assinaturas : Nat
  fundamentada : Bool
  escrita : Bool
  identificaPartes : Bool
  identificaObjeto : Bool
  identificaArbitros : Bool
  indicaLugarEData : Bool
  /-- names the arbitrators who could not sign -/
  indicaQuemNaoPodeAssinar : Bool
  haVotosDeVencido : Bool
  incluiVotosDeVencidoIdentificados : Bool

/-- Source: Lei 35/2014 [anexo] art. 404 n.ºs 2, 3 (vigor 1900-01-01). The final decision has the required form and content: reasons, writing, the mentions of a) to f), signatures of at least a
majority of the arbitrators, and the dissenting votes. Mention f) is needed only if some arbitrator did not sign. -/
def decisaoRegular (d : DecisaoArbitral) : Bool :=
  d.fundamentada && d.escrita && d.identificaPartes && d.identificaObjeto && d.identificaArbitros && d.indicaLugarEData &&
    decide (d.assinaturas ≤ d.arbitros) && decide (d.arbitros < 2 * d.assinaturas) &&
    (d.assinaturas == d.arbitros || d.indicaQuemNaoPodeAssinar) &&
    (!d.haVotosDeVencido || d.incluiVotosDeVencidoIdentificados)

/-- Source: Lei 35/2014 [anexo] art. 404 n.º 5 (vigor 1900-01-01). A party may ask the tribunal to clear up an obscurity or ambiguity of the decision or its grounds at hour `pedido`: within
12 hours of its notification. -/
def esclarecimentoEmTempo (notificacao pedido : Nat) : Bool :=
  decide (notificacao ≤ pedido) && decide (pedido ≤ notificacao + 12)

/-- In every calendar, where 10 working days of notice are due, the decision may still be notified at any time in the six days after the
college is constituted, in either reading of the 48 hours. -/
theorem janela_da_decisao (C : Cal) (l : LeituraAntecedencia) (aviso inicio n : Nat)
    (hi : primeiroDiaDeGreve C true aviso ≤ inicio)
    (hn : n ≤ ultimaHora (diaConstituicaoColegio aviso + 6)) :
    decisaoNotificadaEmTempo C l n (24 * inicio) = true := by
  have h1 := addC_sub C.biz bizW (fun z h => biz_sub_bizW C z h) aviso 7
  have h2 := (bizW_bounds aviso 7 (by decide)).1
  have h3 := addC_add C.biz aviso 7 2
  simp only [primeiroDiaDeGreve, diasDeAviso, ↓reduceIte] at hi
  simp only [ultimaHora, diaConstituicaoColegio] at hn
  have h4 : n / 24 - 1 ≤ addC C.biz aviso 7 := by omega
  have h5 := addC_mono_s C.biz h4 2
  have h6 := addC_ge C.biz (n / 24 - 1) 2
  have h7 : addC C.biz aviso 9 = addC C.biz (addC C.biz aviso 7) 2 := h3
  have h8 : addC C.biz aviso 9 < addC C.biz aviso 10 := addC_lt C.biz aviso 9
  cases l <;> simp only [decisaoNotificadaEmTempo, comAntecedencia, decide_eq_true_eq] <;> omega

/-- A clarification may be asked for 12 hours and, under DL 259/2009, art. 27.º, must be answered in
the 12 hours after those. An answer within these limits never comes after the last moment to
designate the workers, if both distances to the strike are read alike. -/
theorem esclarecimento_em_tempo (C : Cal) (l : LeituraAntecedencia)
    (notificacao resposta inicioGreve : Nat)
    (h1 : decisaoNotificadaEmTempo C l notificacao inicioGreve = true)
    (h2 : resposta ≤ notificacao + 12 + 12) :
    quemDesigna C l (some resposta) inicioGreve = .representantesDosTrabalhadores := by
  have h3 : resposta / 24 - 1 ≤ addC C.biz (notificacao / 24 - 1) 1 := by
    have := addC_ge C.biz (notificacao / 24 - 1) 1
    omega
  have h4 := addC_mono_s C.biz h3 1
  have h5 : addC C.biz (notificacao / 24 - 1) 2 =
      addC C.biz (addC C.biz (notificacao / 24 - 1) 1) 1 :=
    addC_add C.biz (notificacao / 24 - 1) 1 1
  refine if_pos ?_
  cases l <;> simp only [decisaoNotificadaEmTempo, comAntecedencia, decide_eq_true_eq] at h1 ⊢ <;>
    omega

/-- In real hours there is no slack: if the decision was notified at the last moment and both
periods of 12 hours are used up, one hour later only the public employer may designate. -/
theorem esclarecimento_sem_folga (C : Cal) (notificacao inicioGreve : Nat)
    (h : notificacao + 48 = inicioGreve) :
    quemDesigna C .horasSeguidas (some (notificacao + 12 + 12 + 1)) inicioGreve =
      .empregadorPublico := by
  simp [quemDesigna, comAntecedencia]
  omega

end Law.Acts.Lei_35_2014.P006
