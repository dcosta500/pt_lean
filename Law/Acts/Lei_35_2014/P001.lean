import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Compensacao
import Law.Trabalho.Contraordenacoes

/-!
# Lei 35/2014: approving act, arts. 7 to 43 (transition, sick leave); LTFP (annex), arts. 10, 16-F, 16-G, 17

## Articles formalized
* Approving act (ctx `decreto`): 7 (fixed-term research contracts), 9, 10 (application in time), 12 (compensation for
  contracts that straddle the new law), 41 (careers not yet revised), 43 (police staff of the PSP).
* Sick leave of staff in the "regime de proteção social convergente" (art. 14.º): 15 (pay), 17, 18, 19 (proof), 20 (home
  checks), 23, 24, 25, 28, 29 (medical board), 31, 32, 34, 37 (the 18-month limit and what follows).
* LTFP (ctx `anexo`): 10 (services contracts), 16-F, 16-G (health and safety fines), 17 (requirements of the worker).

## Modelling choices and readings
* Days are `Date.toDays` numbers and `C : Cal` is any holiday calendar (`Law.Prazos`). "Dias úteis" are Monday to Friday,
  not holidays; the day of the event is not counted. Art. 19 n.º 2 calls art. 72.º of the 1991 CPA, which is not in the
  database; the counting rule of art. 87.º of the present CPA (`cpaEnd`) is applied as the nearest text.
* For the periods in plain days of the approving act the law does not say whether the civil or the
  administrative rule applies. The choice is an argument (`Contagem`). Those of the LTFP are counted
  under the CPA (approving act, art. 3), so the 15 days of LTFP art. 370 n.º 4 are working days.
* LTFP art. 10 n.º 2 b): it is not certain that a notice ("aviso prévio de 60 dias") is a "prazo" in
  the sense of that art. 3, so its counting is also an argument. `P004` counts the notices of the
  LTFP in working days.
* Entry into force: first day of the second month after publication (20 June 2014), that is 1 August 2014 (`emVigor`).
* Art. 12 n.º 1 a): "por cada ano completo" is read as written, without a proportional part. What "a LTFP" gives for the time
  after the cut is an input. The figures of n.º 2 a) are those of art. 252.º n.ºs 4 and 5 of the RCTFP (annex to Lei 59/2008).
* Art. 15: "interrompida" (n.º 3) is read as a reset: the days are counted from the last return to work, so each spell starts again
  at day 1 (the alternative, that the three days of a) accumulate across spells although "interpoladas", is not modelled). "Nas situações a
  que se refere a alínea a)" (n.º 5) lifts only the loss of the first three days; the 10 % of days 4 to 30 still applies. N.º 2 a)
  takes "a totalidade da remuneração diária" and n.º 5 saves "a remuneração base diária"; the two readings are `Leitura15`.
* Arts. 17 n.º 6 and 19 n.º 4: "até à data da entrada" includes that day.
* Arts. 17 n.º 1 and 19 n.ºs 1 and 2 do not say what starts the period: it is taken to be the first day of absence (17) and the day
  the worker fell ill (19). In art. 18 n.º 4 it is the first day not covered by the previous declaration.
* Art. 20 n.º 5: the unjustified days start on the day after the three working days that follow the communication.
* Art. 24 n.º 1: the first day of absence is day 1, so the 60 days are complete on `inicio + 59`.
* Arts. 25 and 31: for absences that are not continuous the law does not say how many days 18 months are; the limit in days is
  an argument.
* Annex art. 17 n.º 1 c): "não inibição ... ou não interdição" is read as requiring both (see `leituras17c`).
* Facts left to judgment (proper grounds, justified impediment, signs of fraud, ...) are `Bool` inputs.

## Findings
None claimed as an error of the law.

## Observations
* `perda_maxima`, `partir_doenca_custa_mais`: a spell of sickness costs at most 5,7 days' pay, reached on day 30; from day 31
  the full pay is due; two spells never cost less than one of the same total length.
* `leituras15_diferem`: under the letter of art. 15 n.º 5 a worker in hospital keeps the base pay of the first three days but not
  the other components of the daily pay.
* `autodeclaracao_sem_remuneracao`: the days that a self-declaration can justify are, outside the cases of art. 15 n.ºs 5 and 7,
  days without pay.
* `entrega_um_dia_depois`: one day of delay in handing in the proof makes at least seven days unjustified.
* `dezoito_meses_em_dias`: 18 months are 546 to 550 days, never 540.
* `intervalo_longo_reinicia_contagem`: with more than 30 days between spells the 18-month count always starts again.
* Art. 25 n.º 1 says "sem prejuízo do disposto no artigo 36.º" (the worker may ask for the CGA board during the illness); this is
  not modelled. The extension for prolonged illness is art. 37.º n.º 1, which is modelled (`limiteMeses`).
* `ano_incompleto_antes_do_corte`: in art. 12 the fraction of a year before 1 August 2014 counts for fixed-term workers (n.º 2) but
  not, as written, for permanent ones (n.º 1).
* `coima_negligencia_acima_do_minimo_do_dolo`: doubling only the maximum makes the negligence and
  intent ranges overlap.
* `leituras17c`: if "ou" is read as "one of the two is absent", a person barred from all public functions, or only from the
  functions applied for, would pass; the module requires both.

## Left out
* Art. 17 n.ºs 2 and 3: the list of establishments is an enumeration, `Comprovativo`; the official form is an input.
* Art. 29 n.º 1 (communication on the same day), 34 n.º 9 (priority) and 37 n.º 2 (list of illnesses, set by order) as procedure.
* Art. 15 n.º 9: absences may be set against holidays instead (LTFP art. 135.º).
* Art. 41 n.º 1 b) ii), second part: Portaria 83-A/2009 art. 28 n.º 11 (a further period and fewer
  documents for candidates in special mobility whose application was made by the managing entity).
* Art. 41 n.º 2 (a to d): what the future revision of the careers must ensure; guidance for the legislator.
-/

namespace Law.Acts.Lei_35_2014.P001
open Law Law.Date Law.Prazos
open Law.Trabalho.Contraordenacoes (Grav Culpa Frame f555 pubA pubB)

/-! ## Common pieces -/

/-- First day of the second month after the month of `pub`. -/
def primeiroDoSegundoMes (pub : Date) : Date := addMonths ⟨pub.y, pub.m, 1⟩ 2

/-- Source: Lei 35/2014 [decreto] art. 44 n.º 1 (vigor 1900-01-01). "no primeiro dia do segundo mês seguinte ao da sua publicação" (20 June 2014). -/
def emVigor : Date := primeiroDoSegundoMes ⟨2014, 6, 20⟩

theorem emVigor_eq : emVigor = ⟨2014, 8, 1⟩ := by decide

/-- How a period in plain days is counted when the law does not say. -/
inductive Contagem
  /-- running days, CC art. 279.º -/
  | civil
  /-- working days, CPA art. 87.º -/
  | administrativa
  deriving DecidableEq, Repr

/-- Last day of a period of `n` days counted from the event on day `s`. -/
def fimPrazo (C : Cal) : Contagem → Nat → Nat → Nat
  | .civil, s, n => ccEnd C s n
  | .administrativa, s, n => cpaEnd C false s n

/-- Last day of a period of `k` months counted from the date `t` (CC art. 279.º c) and e)). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths t k).toDays

/-! ## Art. 7.º: fixed-term contracts for research projects -/

/-- Durations in months. -/
structure ContratoID where
  inicial : Nat
  renovacoes : List Nat
  /-- the term matches the foreseeable duration of the project -/
  correspondeAoProjeto : Bool

/-- Source: Lei 35/2014 [decreto] art. 7 n.ºs 1 e 2 (vigor 1900-01-01). At most six years in all; one renewal, not longer than the first period. -/
def admissivel7 (c : ContratoID) : Bool :=
  c.correspondeAoProjeto && decide (c.inicial ≤ 72) &&
    match c.renovacoes with
    | [] => true
    | [r] => decide (r ≤ c.inicial) && decide (c.inicial + r ≤ 72)
    | _ => false

/-- Source: Lei 35/2014 [decreto] art. 7 n.º 3 (vigor 1900-01-01). When the authorization of the Government is needed.

First component: at the conclusion (a); second: at the renewal, if there is one (b). -/
def autorizacao7 (c : ContratoID) : Bool × Bool :=
  (decide (36 < c.inicial), !c.renovacoes.isEmpty && decide (36 < c.inicial + c.renovacoes.sum))

/-- Source: Lei 35/2014 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Public research institutions of the national system have a special regime, to be enacted. -/
def aplicaSeArt7 (instituicaoDoSistemaCientifico regimeEspecialEmVigor : Bool) : Bool :=
  !(instituicaoDoSistemaCientifico && regimeEspecialEmVigor)

/-- A contract can reach at most twice its first period, and whoever passes three years needed an authorization at some point:
a short first period does not avoid it. -/
theorem autorizacao_inevitavel (c : ContratoID) (h : admissivel7 c = true) :
    c.inicial + c.renovacoes.sum ≤ 2 * c.inicial ∧ c.inicial + c.renovacoes.sum ≤ 72 ∧
      (36 < c.inicial + c.renovacoes.sum ↔ (autorizacao7 c).1 = true ∨ (autorizacao7 c).2 = true) := by
  obtain ⟨i, rs, p⟩ := c
  match rs with
  | [] => simp [admissivel7, autorizacao7] at *; omega
  | [r] => simp [admissivel7, autorizacao7] at *; omega
  | _ :: _ :: _ => simp [admissivel7] at h

/-! ## Arts. 9.º and 10.º: application in time -/

inductive LeiAplicavel | anterior | ltfp
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Law that governs an employment link or collective instrument.

Those set up before the entry into force pass to the LTFP, except for conditions of validity and for the effects of facts or
situations wholly earlier. -/
def leiAplicavel (constituicao : Date) (condicaoDeValidade efeitoDeFactoAnterior : Bool) : LeiAplicavel :=
  if constituicao < emVigor && (condicaoDeValidade || efeitoDeFactoAnterior) then .anterior else .ltfp

inductive Conteudo | clausula | normaLegal
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). What applies on day `t` where a collective instrument has a clause on the matter.

A clause contrary to a mandatory rule of the LTFP is replaced by the rule on the day the law enters into force. -/
def conteudoAplicavel (contrariaANormaImperativa : Bool) (t : Date) : Conteudo :=
  if contrariaANormaImperativa && decide (emVigor ≤ t) then .normaLegal else .clausula

/-- Source: Lei 35/2014 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The parties may partly revise an instrument to adapt it to the law within six months of the entry into force, whatever its term. -/
def revisaoParcialPermitida (C : Cal) (paraAdequarALei : Bool) (d : Nat) : Bool :=
  paraAdequarALei && decide (emVigor.toDays ≤ d) && decide (d ≤ fimMeses C emVigor 6)

/-- Source: Lei 35/2014 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Collective agreements in force may be denounced within one year of the entry into force. -/
def denunciaPermitida (C : Cal) (acordoEmVigorEm2014 : Bool) (d : Nat) : Bool :=
  acordoEmVigorEm2014 && decide (emVigor.toDays ≤ d) && decide (d ≤ fimMeses C emVigor 12)

/-- The dates on the national calendar: 1 February 2015 was a Sunday, so the six months ended on the 2nd; the year ended on 1
August 2015. -/
theorem datas9 : fimMeses pt emVigor 6 = toDays ⟨2015, 2, 2⟩ ∧ fimMeses pt emVigor 12 = toDays ⟨2015, 8, 1⟩ := by
  decide +kernel

/-- Source: Lei 35/2014 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last day to oppose the application of a collective agreement (LTFP art. 370.º n.º 3).

For an agreement in force on 1 August 2014: 60 days from that date, counted as `r` says. For later
ones: 15 days from their own entry into force (LTFP art. 370.º n.º 4), counted under the CPA
(approving act, art. 3). `vigencia` is the day the agreement entered into force. -/
def fimOposicao (C : Cal) (r : Contagem) (vigencia : Nat) : Nat :=
  if vigencia ≤ emVigor.toDays then fimPrazo C r emVigor.toDays 60 else
    fimPrazo C .administrativa vigencia 15

/-- Source: Lei 35/2014 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last day for a non-union worker to choose among several agreements (LTFP art. 370.º n.º 5).

LTFP art. 370.º sets no period for later agreements (`none`). -/
def fimOpcao (C : Cal) (r : Contagem) (vigencia : Nat) : Option Nat :=
  if vigencia ≤ emVigor.toDays then some (fimPrazo C r emVigor.toDays 60) else none

/-- Source: Lei 35/2014 [decreto] art. 10 n.ºs 1 e 2 (vigor 1900-01-01). Whether a collective agreement binds a worker of a covered public employer.

N.º 1 extends LTFP art. 370.º n.ºs 2 and 3 to the agreements already in force: members of a signatory union, and everybody else
unless the non-union worker, or an interested union for its members, opposed in time (`oposicao`: day of the opposition). -/
def acordoVincula (C : Cal) (r : Contagem) (vigencia : Nat) (filiadoEmOutorgante : Bool) (oposicao : Option Nat) : Bool :=
  filiadoEmOutorgante ||
    match oposicao with
    | some d => !decide (d ≤ fimOposicao C r vigencia)
    | none => true

/-- Source: Lei 35/2014 [decreto] art. 10 n.ºs 1 e 2 (vigor 1900-01-01). Agreement that applies to a non-union worker when several apply in the same employer.

The one chosen in time; otherwise the one that covers most workers (LTFP art. 370.º n.º 6). `opcao`: agreement chosen and day. -/
def acordoEscolhido {α : Type} (C : Cal) (r : Contagem) (vigencia : Nat) (opcao : Option (α × Nat)) (maisAbrangente : α) : α :=
  match opcao with
  | some (a, d) =>
    match fimOpcao C r vigencia with
    | some f => if d ≤ f then a else maisAbrangente
    | none => a
  | none => maisAbrangente

/-- Source: Lei 35/2014 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Extension regulations issued under the revoked legislation ended with the entry into force. -/
def regulamentoExtensaoVigente (emitidoAoAbrigoDaLeiRevogada : Bool) (t : Date) : Bool :=
  !emitidoAoAbrigoDaLeiRevogada || decide (t < emVigor)

/-! ## Art. 12.º: compensation when the contract straddles the new law -/

/-- Complete years between two dates. -/
def anosCompletos (a b : Date) : Nat := (b.key - a.key) / 10000

/-- Source: Lei 35/2014 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Compensation of a permanent contract concluded before the entry into force.

One month of base pay for each complete year of seniority up to 1 August 2014 (a), plus what the LTFP gives for the time after
it (b), `segundoALTFP`. Cents. -/
def compensacaoIndeterminado (inicio : Date) (remuneracaoBase segundoALTFP : Nat) : Nat :=
  anosCompletos inicio emVigor * remuneracaoBase + segundoALTFP

/-- Source: Lei 59/2008 [anexo] art. 252 n.ºs 3 a 5 (vigor 2014-08-01). Compensation of the RCTFP for `s` days of a fixed-term contract, in units of 1/10950 cent: 20 days of base pay per year, pro
rata; the base counts up to 20 times the minimum wage `rmmg`; at most 12 times the base; a day is 1/30 of the month. Art. 253.º n.º 4
applies it to contracts of uncertain term. Nothing when the end is due to the worker. -/
def compensacaoRCTFP (rmmg base s : Nat) (porVontadeDoTrabalhador : Bool) : Nat :=
  if porVontadeDoTrabalhador then 0 else min (20 * min base (20 * rmmg) * s) (12 * base * Law.Trabalho.Compensacao.den)

/-- Source: Lei 35/2014 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Compensation of a fixed-term contract, in units of 1/10950 cent.

Up to 1 August 2014 the rule of the RCTFP (a); after it, what the LTFP gives (b), `segundoALTFP`, in the same units. -/
def compensacaoTermo (inicio : Date) (rmmg base : Nat) (porVontadeDoTrabalhador : Bool) (segundoALTFP : Nat) : Nat :=
  compensacaoRCTFP rmmg base (emVigor.toDays - inicio.toDays) porVontadeDoTrabalhador + segundoALTFP

/-- A permanent contract that was less than one year old on 1 August 2014 gets nothing for that time, while a fixed-term contract of
the same age gets a proportional part. Depends on reading "ano completo" in n.º 1 a) without a proportional part. -/
theorem ano_incompleto_antes_do_corte (inicio : Date) (rmmg base x : Nat) (h : inicio < emVigor)
    (h1 : emVigor.key < inicio.key + 10000) (hd : inicio.toDays < emVigor.toDays) (hb : 0 < base) (hr : 0 < rmmg) :
    compensacaoIndeterminado inicio base x = x ∧ x < compensacaoTermo inicio rmmg base false x := by
  have h' : inicio.key < emVigor.key := h
  constructor
  · have : anosCompletos inicio emVigor = 0 := by unfold anosCompletos; omega
    simp [compensacaoIndeterminado, this]
  · have hm : 0 < min base (20 * rmmg) := by omega
    have h2 : 0 < 20 * min base (20 * rmmg) * (emVigor.toDays - inicio.toDays) :=
      Nat.mul_pos (Nat.mul_pos (by decide) hm) (by omega)
    have h3 : 0 < 12 * base * Law.Trabalho.Compensacao.den :=
      Nat.mul_pos (Nat.mul_pos (by decide) hb) (by decide)
    simp only [compensacaoTermo, compensacaoRCTFP, Bool.false_eq_true, ↓reduceIte]
    omega

/-! ## Art. 15.º: pay during sickness -/

/-- What art. 15 n.º 5 saves on the first three days. -/
inductive Leitura15
  /-- only "a remuneração base diária" -/
  | literal
  /-- the whole "remuneração diária" that n.º 2 a) takes away -/
  | ampla
  deriving DecidableEq, Repr

/-- Daily pay, in cents. -/
structure Remuneracao where
  base : Cents
  /-- other components of the daily pay -/
  suplementos : Cents
  subsidioRefeicao : Cents

/-- Source: Lei 35/2014 [decreto] art. 15 n.ºs 2 a 5 e 7 (vigor 2017-06-01). Pay lost on day `k` (from 1) of a spell of proven sickness, in 10⁻⁵ cent.

All of it on days 1 to 3, 10 % on days 4 to 30, nothing afterwards. `casoN5`: hospital stay, day surgery, tuberculosis, or
sickness that started during parental benefit and outlasts it. `porDeficiencia`: absence due to the worker's own disability. The
day number restarts with each return to work (n.º 3), so day 4 always comes after three successive days (n.º 4). -/
def perdaDiaria (l : Leitura15) (porDeficiencia casoN5 : Bool) (r : Remuneracao) (k : Nat) : Int :=
  if porDeficiencia || k == 0 then 0
  else if k ≤ 3 then
    if casoN5 then (match l with | .literal => scaled r.suplementos 100000 | .ampla => 0)
    else scaled (r.base + r.suplementos) 100000
  else if k ≤ 30 then scaled (r.base + r.suplementos) 10000
  else 0

/-- Source: Lei 35/2014 [decreto] art. 15 n.º 8 (vigor 2017-06-01). Total lost on day `k`: the pay of n.º 2 and, always, the meal allowance.

N.º 8 is outside the exception of n.º 7, so it also reaches absences due to disability. -/
def perdaComRefeicao (l : Leitura15) (porDeficiencia casoN5 : Bool) (r : Remuneracao) (k : Nat) : Int :=
  perdaDiaria l porDeficiencia casoN5 r k + scaled r.subsidioRefeicao 100000

/-- Pay lost in a spell of `n` days. -/
def perdaEpisodio (l : Leitura15) (porDeficiencia casoN5 : Bool) (r : Remuneracao) : Nat → Int
  | 0 => 0
  | n + 1 => perdaEpisodio l porDeficiencia casoN5 r n + perdaDiaria l porDeficiencia casoN5 r (n + 1)

/-- Tenths of a day's pay lost in an ordinary spell of `n` days. -/
def decimos (n : Nat) : Nat := 10 * min n 3 + (min n 30 - min n 3)

/-- Closed form of the loss in an ordinary spell. -/
theorem perda_fechada (l : Leitura15) (r : Remuneracao) (n : Nat) :
    perdaEpisodio l false false r n = (r.base + r.suplementos) * (10000 * (decimos n : Int)) := by
  induction n with
  | zero => simp [perdaEpisodio, decimos]
  | succ n ih =>
    simp only [perdaEpisodio, ih, perdaDiaria, scaled]
    generalize r.base + r.suplementos = b
    by_cases h1 : n + 1 ≤ 3
    · have : decimos (n + 1) = decimos n + 10 := by unfold decimos; omega
      simp [h1, this, Int.mul_add]
    · by_cases h2 : n + 1 ≤ 30
      · have : decimos (n + 1) = decimos n + 1 := by unfold decimos; omega
        simp [h1, h2, this, Int.mul_add]
      · have : decimos (n + 1) = decimos n := by unfold decimos; omega
        simp [h1, h2, this]

/-- One spell costs at most 5,7 days' pay, and exactly that from day 30 on. -/
theorem perda_maxima (n : Nat) : decimos n ≤ 57 ∧ (decimos n = 57 ↔ 30 ≤ n) := by
  unfold decimos; omega

/-- Two spells never cost less than one spell of the same total length; they cost more as soon as the total passes three days.
Going back to work for a day and falling ill again starts the three unpaid days anew. -/
theorem partir_doenca_custa_mais (a b : Nat) (ha : 0 < a) (hb : 0 < b) :
    decimos (a + b) ≤ decimos a + decimos b ∧ (decimos (a + b) < decimos a + decimos b ↔ 3 < a + b) := by
  unfold decimos; omega

/-- The two readings of n.º 5 differ exactly on the first three days of the cases it lists, when the daily pay has components other
than the base. -/
theorem leituras15_diferem (d c : Bool) (r : Remuneracao) (k : Nat) :
    perdaDiaria .literal d c r k ≠ perdaDiaria .ampla d c r k ↔
      d = false ∧ c = true ∧ 1 ≤ k ∧ k ≤ 3 ∧ r.suplementos ≠ 0 := by
  cases d <;> cases c <;> simp only [perdaDiaria, scaled, Bool.false_or, Bool.true_or, beq_iff_eq] <;>
    (repeat' split) <;> simp_all <;> omega

/-! ## Arts. 17.º and 18.º: proof of the sickness -/

/-- Who issued the proof (art. 17 n.ºs 2 to 5). -/
inductive Comprovativo
  /-- n.º 2: hospital, health centre or addiction treatment institution of the SNS -/
  | sns
  /-- n.º 3: the service's own doctor, a doctor of another public health establishment, or one under an agreement with a public health subsystem -/
  | medicoPublicoOuAcordo
  /-- n.º 4: private establishment licensed by the Ministry of Health -/
  | particularAutorizado
  /-- n.º 5: self-declaration on honour issued by the digital services of the SNS or of the regions -/
  | autodeclaracao
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 17 n.ºs 2 a 5 (vigor 2023-07-06). Whether a document proves a sickness of `dias` consecutive days.

`modeloAprovado`: on the official form (n.ºs 2 and 3). A private establishment only in case of hospital stay. A self-declaration only
up to three consecutive days and twice a year (`anterioresNoAno`: self-declarations already used in the year). -/
def comprova (c : Comprovativo) (modeloAprovado internamento : Bool) (dias anterioresNoAno : Nat) : Bool :=
  match c with
  | .sns => modeloAprovado
  | .medicoPublicoOuAcordo => modeloAprovado
  | .particularAutorizado => internamento
  | .autodeclaracao => decide (dias ≤ 3) && decide (anterioresNoAno < 2)

/-- Outside the cases of n.ºs 5 and 7 of art. 15, every day that a self-declaration can justify is a day without pay. -/
theorem autodeclaracao_sem_remuneracao (l : Leitura15) (r : Remuneracao) (m i : Bool) (dias ant k : Nat)
    (h : comprova .autodeclaracao m i dias ant = true) (h1 : 1 ≤ k) (h2 : k ≤ dias) :
    perdaDiaria l false false r k = scaled (r.base + r.suplementos) 100000 := by
  simp only [comprova, Bool.and_eq_true, decide_eq_true_eq] at h
  have h3 : k ≤ 3 := by omega
  have h0 : k ≠ 0 := by omega
  simp [perdaDiaria, h3, h0]

/-- Delivery of a document: day of entry in the service and, if sent by registered mail, day of dispatch. An electronic
transmission by the issuing entity (art. 17 n.º 8) is an entry on that day. -/
structure Entrega where
  expedicaoRegistada : Option Nat
  entrada : Nat

/-- Source: Lei 35/2014 [decreto] art. 17 n.º 7 (vigor 2023-07-06). Day that counts to see whether the period was met: the dispatch by registered mail, if the entry is after the limit. -/
def diaRelevante (limite : Nat) (e : Entrega) : Nat :=
  match e.expedicaoRegistada with
  | some x => if limite < e.entrada then x else e.entrada
  | none => e.entrada

/-- Absences from day `inicio` made unjustified by a late or missing delivery: all up to the entry. -/
def injustificadaPorAtraso (inicio limite : Nat) (e : Option Entrega) (fundamentada : Bool) (d : Nat) : Bool :=
  !fundamentada && decide (inicio ≤ d) &&
    match e with
    | none => true
    | some x => decide (limite < diaRelevante limite x) && decide (d ≤ x.entrada)

/-- Source: Lei 35/2014 [decreto] art. 17 n.º 1 (vigor 2023-07-06). Last day to say where the worker is and hand in the proof: five working days. -/
def limite17 (C : Cal) (inicio : Nat) : Nat := addC C.biz inicio 5

/-- Source: Lei 35/2014 [decreto] art. 17 n.º 6 (vigor 2023-07-06). Whether the absence on day `d` is unjustified because the proof was not handed in in time.

`fundamentada`: the failure has proper grounds. -/
def injustificada17 (C : Cal) (inicio : Nat) (e : Option Entrega) (fundamentada : Bool) (d : Nat) : Bool :=
  injustificadaPorAtraso inicio (limite17 C inicio) e fundamentada d

/-- A proof handed in on the last day leaves no absence unjustified. One day later, all the absences are unjustified, at least
seven calendar days. -/
theorem entrega_um_dia_depois (C : Cal) (inicio : Nat) :
    (∀ d, injustificada17 C inicio (some ⟨none, limite17 C inicio⟩) false d = false) ∧
    (∀ d, inicio ≤ d → d ≤ inicio + 6 →
      injustificada17 C inicio (some ⟨none, limite17 C inicio + 1⟩) false d = true) := by
  constructor
  · intro d; simp [injustificada17, injustificadaPorAtraso, diaRelevante]
  · intro d h1 h2
    have := addC_ge C.biz inicio 5
    simp [injustificada17, injustificadaPorAtraso, diaRelevante, limite17]
    omega

/-- Registered mail sent within the period always saves the absences, whenever it arrives. -/
theorem correio_em_prazo (C : Cal) (inicio x y d : Nat) (h : x ≤ limite17 C inicio) :
    injustificada17 C inicio (some ⟨some x, y⟩) false d = false := by
  simp only [injustificada17, injustificadaPorAtraso, diaRelevante]
  split <;> simp <;> omega

/-- Contents of a declaration of sickness (art. 18 n.º 1). -/
structure Declaracao where
  assinadaPeloMedico : Bool
  autenticada : Bool
  identificacaoDoMedico : Bool
  cedulaProfissional : Bool
  acordoComSubsistema : Bool
  documentoDoTrabalhador : Bool
  subsistemaEBeneficiario : Bool
  impossibilidadeDeComparencia : Bool
  /-- foreseeable duration in days -/
  duracaoPrevisivel : Option Nat
  indicacaoDeInternamento : Bool
  /-- says that the illness does not require staying at home -/
  mencaoDeNaoPermanencia : Bool

/-- Source: Lei 35/2014 [decreto] art. 18 n.ºs 1 e 3 (vigor 2023-07-06). Whether a doctor's declaration has what the law requires, with a duration of at most 30 days.

`casoN2`: issued by an entity of art. 17 n.º 2, which must authenticate it. `aoAbrigoDeAcordo`: issued under an agreement with a
health subsystem (c). `naoImplicaPermanencia`: the illness does not require staying in (i). -/
def declaracaoCompleta (x : Declaracao) (casoN2 aoAbrigoDeAcordo naoImplicaPermanencia : Bool) : Bool :=
  x.assinadaPeloMedico && (!casoN2 || x.autenticada) && x.identificacaoDoMedico && x.cedulaProfissional &&
  (!aoAbrigoDeAcordo || x.acordoComSubsistema) && x.documentoDoTrabalhador && x.subsistemaEBeneficiario &&
  x.impossibilidadeDeComparencia && (match x.duracaoPrevisivel with | some n => decide (n ≤ 30) | none => false) &&
  x.indicacaoDeInternamento && (!naoImplicaPermanencia || x.mencaoDeNaoPermanencia)

/-- Source: Lei 35/2014 [decreto] art. 18 n.º 2 (vigor 2023-07-06). Last day to hand in the proof when a hospital stay ended and the worker is not yet fit: counted from the day of discharge. -/
def limiteAposAlta (C : Cal) (alta : Nat) : Nat := limite17 C alta

/-- Source: Lei 35/2014 [decreto] art. 18 n.º 4 (vigor 2023-07-06). Sickness that goes on after the last day `fim` foreseen by the doctor: absences unjustified for lack of a new declaration (art. 17 n.ºs 1 and 6). -/
def injustificadaSemNovaDeclaracao (C : Cal) (fim : Nat) (e : Option Entrega) (fundamentada : Bool) (d : Nat) : Bool :=
  injustificada17 C (fim + 1) e fundamentada d

/-! ## Art. 19.º: sickness abroad -/

/-- Source: Lei 35/2014 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Last day to tell the service: seven working days. -/
def limiteComunicacao (C : Cal) (inicio : Nat) : Nat := addC C.biz inicio 7

/-- Source: Lei 35/2014 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Last day to hand in or send the documents: 20 working days, counted by the administrative procedure rules. -/
def limiteDocumentos (C : Cal) (inicio : Nat) : Nat := cpaEnd C false inicio 20

structure DoencaNoEstrangeiro where
  /-- day the worker fell ill -/
  inicio : Nat
  comunicacao : Option Entrega
  documentos : Option Entrega
  /-- documents stamped by the diplomatic or consular mission -/
  visados : Bool
  /-- reasons that make the stamp or the delivery impossible or too hard to be demanded -/
  impedimento : Bool
  /-- the failure has proper grounds -/
  fundamentada : Bool

/-- Source: Lei 35/2014 [decreto] art. 19 n.ºs 2 a 4 (vigor 1900-01-01). Whether the absence on day `d` is unjustified for lack of the communication or of the documents.

Until the communication is received or the documents arrive. Documents without the stamp count as not delivered, unless the
worker was prevented. The date of registered dispatch counts for both periods (n.º 3). -/
def injustificada19 (C : Cal) (x : DoencaNoEstrangeiro) (d : Nat) : Bool :=
  injustificadaPorAtraso x.inicio (limiteComunicacao C x.inicio) x.comunicacao x.fundamentada d ||
  (!x.impedimento &&
    injustificadaPorAtraso x.inicio (limiteDocumentos C x.inicio) (if x.visados then x.documentos else none) x.fundamentada d)

/-! ## Art. 20.º: check at home -/

/-- Source: Lei 35/2014 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Whether the head of the service may ask for a check at home.

Not in a hospital stay, with a certificate of art. 17 n.º 2, or for sickness abroad. -/
def podeVerificarNoDomicilio (internamento : Bool) (c : Comprovativo) (noEstrangeiro : Bool) : Bool :=
  !(internamento || c == .sns || noEstrangeiro)

/-- A period of availability, in minutes of the day. -/
structure Periodo where
  de : Nat
  ate : Nat

/-- Two and a half hours, between 9:00 and 19:00. -/
def periodoValido (p : Periodo) : Bool :=
  decide (540 ≤ p.de) && decide (p.ate ≤ 1140) && decide (p.ate = p.de + 150)

/-- A day offers two periods that do not overlap. -/
def diaValido (ps : List Periodo) : Bool :=
  ps.any fun p => ps.any fun q => periodoValido p && periodoValido q && decide (p.ate ≤ q.de)

/-- Source: Lei 35/2014 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The document must say so when the illness does not require staying at home. -/
def mencaoExigida (doencaImplicaPermanencia : Bool) : Bool := !doencaImplicaPermanencia

/-- Source: Lei 35/2014 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Whether the timetable for checks is in order when the illness does not require staying at home.

At least three days a week with two periods of two and a half hours between 9:00 and 19:00. `semana i` lists the periods of
weekday `i`. When the illness requires staying at home no timetable is needed. -/
def horarioEmOrdem (doencaImplicaPermanencia : Bool) (semana : Fin 7 → List Periodo) : Bool :=
  doencaImplicaPermanencia || decide (3 ≤ ((List.finRange 7).filter fun i => diaValido (semana i)).length)

/-- Source: Lei 35/2014 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Whether all the absences become unjustified because the worker was not found at home or at the place given.

By order of the top head of the service, unless the worker justifies the absence with adequate proof within two working days
of learning of it by registered letter. `justificacao`: day and whether the proof is adequate. -/
def todasInjustificadas20 (C : Cal) (encontrado despacho : Bool) (conhecimento : Nat) (justificacao : Option (Nat × Bool)) : Bool :=
  !encontrado && despacho &&
    match justificacao with
    | some (d, adequada) => !(adequada && decide (d ≤ addC C.biz conhecimento 2))
    | none => true

/-- Source: Lei 35/2014 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Whether the absence on day `d` is unjustified after a negative opinion of the inspecting doctor.

From the day after the communication of the result, counting a delay of three working days, until the worker resumes work
(`retoma`: first day back). -/
def injustificadaAposParecer (C : Cal) (parecerNegativo : Bool) (comunicacao : Nat) (retoma : Option Nat) (d : Nat) : Bool :=
  parecerNegativo && decide (addC C.biz comunicacao 3 < d) &&
    match retoma with
    | some r => decide (d < r)
    | none => true

/-! ## Arts. 23.º to 29.º: medical board -/

/-- Source: Lei 35/2014 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Whether the medical board steps in.

After 60 consecutive days of sickness without being fit (a), or on signs of fraud (b); never during a hospital stay or sickness
abroad. -/
def intervemJunta (internamento noEstrangeiro : Bool) (diasConsecutivos : Nat) (apto indiciosDeFraude : Bool) : Bool :=
  !internamento && !noEstrangeiro && ((decide (60 ≤ diasConsecutivos) && !apto) || indiciosDeFraude)

/-- Source: Lei 35/2014 [decreto] art. 23 n.º 2 (vigor 1900-01-01). A request based on signs of fraud must give reasons. -/
def pedidoRegular23 (porFraude fundamentado : Bool) : Bool := !porFraude || fundamentado

/-- Source: Lei 35/2014 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Day on which the 60 consecutive days are complete, counted without a break across calendar years. -/
def dia60 (inicio : Nat) : Nat := inicio + 59

/-- Source: Lei 35/2014 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Whether the service called the worker to the board in order.

In the five days just before the 60 days are complete, stating day, hour and place. -/
def notificacaoRegular24 (inicio notificacao : Nat) (indicaDiaHoraLocal : Bool) : Bool :=
  indicaDiaHoraLocal && decide (dia60 inicio ≤ notificacao + 5) && decide (notificacao < dia60 inicio)

/-- Source: Lei 35/2014 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Whether the absence on day `d` is justified by sickness because it falls between the end of the 60 days and the opinion that finds the worker fit. -/
def justificadaAteParecer (inicio parecer : Nat) (apto : Bool) (d : Nat) : Bool :=
  apto && decide (dia60 inicio < d) && decide (d ≤ parecer)

/-- Source: Lei 35/2014 [decreto] art. 37 n.ºs 1 e 3 (vigor 1900-01-01). Extra months added to the limit of art. 25.º for disabling illness that needs costly or long treatment.

`none`: absences under the assistance to civil servants with tuberculosis follow DL 48 359. -/
def prorrogacao37 (doencaProlongada assistenciaTuberculosos : Bool) : Option Nat :=
  if assistenciaTuberculosos then none else some (if doencaProlongada then 18 else 0)

/-- Source: Lei 35/2014 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Limit of sick leave that the board can justify, in months: 18, plus the extension of art. 37.º -/
def limiteMeses (doencaProlongada : Bool) : Nat := 18 + (prorrogacao37 doencaProlongada false).getD 0

/-- Source: Lei 35/2014 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Days the board can justify at a time: 30, within what is left of the limit. -/
def periodoConcedido (diasRestantes : Nat) : Nat := min 30 diasRestantes

/-- Source: Lei 35/2014 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The limit does not stop the service from ending a contract at its term, where the law allows it. -/
def podeDenunciarNoTermo (contratoTerminaNesteDia leiPermiteDenuncia : Bool) (_dentroDoLimiteDeFaltas : Bool) : Bool :=
  contratoTerminaNesteDia && leiPermiteDenuncia

/-- The days of `Date.toDays` before 1 March of year `y`. -/
def daysBeforeMarch (y : Nat) : Nat := 365 * y + y / 4 - y / 100 + y / 400

theorem daysBeforeMarch_step (y : Nat) :
    daysBeforeMarch y + 365 ≤ daysBeforeMarch (y + 1) ∧
      daysBeforeMarch (y + 1) ≤ daysBeforeMarch y + 366 ∧
      daysBeforeMarch y + 730 ≤ daysBeforeMarch (y + 2) ∧
      daysBeforeMarch (y + 2) ≤ daysBeforeMarch y + 731 := by
  unfold daysBeforeMarch
  omega

theorem toDays_eq_daysBeforeMarch (y m d : Nat) :
    toDays ⟨y, m, d⟩ = daysBeforeMarch (if m ≤ 2 then y - 1 else y) +
      (153 * (if m ≤ 2 then m + 9 else m - 3) + 2) / 5 + (d - 1) := rfl

theorem daysInMonth_february (y : Nat) :
    28 ≤ daysInMonth y 2 ∧ daysInMonth y 2 ≤ 29 := by
  cases h : isLeap y <;> simp [daysInMonth, h]

/-- Eighteen months counted on the calendar are 546 to 550 days, whatever the start. Reading them as 18 periods of 30 days (540)
would always cut the limit short. -/
theorem dezoito_meses_em_dias (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    546 ≤ (addMonths t (limiteMeses false)).toDays - t.toDays ∧
      (addMonths t (limiteMeses false)).toDays - t.toDays ≤ 550 := by
  have e : limiteMeses false = 18 := rfl
  rw [e]
  obtain ⟨y, m, d⟩ := t
  obtain ⟨z, rfl⟩ : ∃ z, y = z + 1 := ⟨y - 1, by simp only at hy; omega⟩
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h12⟩, hd⟩, hdm⟩ := hv
  have p0 := daysBeforeMarch_step z
  have p1 := daysBeforeMarch_step (z + 1)
  have f1 := daysInMonth_february (z + 1)
  have f3 := daysInMonth_february (z + 3)
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  all_goals simp only [addMonths, toDays_eq_daysBeforeMarch]
  all_goals simp [daysInMonth, Nat.add_assoc] at hdm f1 f3 p1 ⊢
  all_goals omega

/-- Source: Lei 35/2014 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Whether a worker who should go to the board may return to work before it.

Not when there are signs of fraud, nor when the board was ordered under art. 26.º because of the worker's behaviour. -/
def podeRegressarAntesDaJunta (indiciosDeFraude porArt26 : Bool) : Bool := !(indiciosDeFraude || porArt26)

/-- Source: Lei 35/2014 [decreto] art. 28 n.º 2 (vigor 1900-01-01). First unjustified day for a worker who was called to the board and did not come.

The day after the end of the period of absence granted before; none if there was a justified impediment. -/
def injustificadasDesde28 (compareceu impedimentoJustificado : Bool) (fimDoPeriodoConcedido : Nat) : Option Nat :=
  if compareceu || impedimentoJustificado then none else some (fimDoPeriodoConcedido + 1)

/-- Source: Lei 35/2014 [decreto] art. 28 n.º 3 (vigor 1900-01-01). First unjustified day for a worker sent to the board under art. 26.º who did not come.

The date set for the board, unless the failure is duly justified to the service within two working days (`justificacao`: day of
a due justification). -/
def injustificadasDesde28Art26 (C : Cal) (compareceu : Bool) (dataDaJunta : Nat) (justificacao : Option Nat) : Option Nat :=
  if compareceu then none
  else match justificacao with
    | some d => if d ≤ addC C.biz dataDaJunta 2 then none else some dataDaJunta
    | none => some dataDaJunta

/-- Opinion of the board. -/
inductive Parecer
  | apto
  /-- not fit: foreseeable duration in days, and day of the next board -/
  | naoApto (duracao : Option Nat) (novaJunta : Option Nat)

/-- Source: Lei 35/2014 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Whether the opinion has what it must have.

If the worker is not fit: the foreseeable duration, within the limit of art. 25.º, and the date of a new board. -/
def parecerRegular (diasRestantes : Nat) : Parecer → Bool
  | .apto => true
  | .naoApto (some n) (some _) => decide (n ≤ diasRestantes)
  | .naoApto _ _ => false

/-- Source: Lei 35/2014 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Whether the absence on day `d` counts as actual service.

When the board first lacked medical elements (art. 27.º n.º 1) and later finds the worker fit: from the request to go before the
board until the opinion. -/
def equiparadaAServico (faltaramElementos apto : Bool) (pedidoDaJunta parecer d : Nat) : Bool :=
  faltaramElementos && apto && decide (pedidoDaJunta ≤ d) && decide (d ≤ parecer)

/-! ## Art. 31.º: counting the absences -/

/-- A spell of sickness. -/
structure Episodio where
  /-- days since the previous spell ended -/
  intervalo : Nat
  /-- holidays (férias) taken in that interval -/
  ferias : Nat
  /-- days of sick leave -/
  dias : Nat
  /-- justified days between the end of 30 consecutive days of sickness and the opinion that finds the worker fit -/
  diasAteParecer : Nat

/-- Source: Lei 35/2014 [decreto] art. 31 (vigor 1900-01-01). Days that count for the 18-month limit, over the spells in order, whatever the calendar year.

Spells add up when the interval between them, without holidays, is not over 30 days (a); the days until the opinion of the board
also count (b). `antes` is what had been counted before the first spell of the list. -/
def diasContados (antes : Nat) : List Episodio → Nat
  | [] => antes
  | e :: es =>
    diasContados ((if 30 < e.intervalo - e.ferias then 0 else antes) + e.dias + e.diasAteParecer) es

/-- If the interval before the last spell, without holidays, is over 30 days, only that spell counts, whatever came before. -/
theorem intervalo_longo_reinicia_contagem (antes : Nat) (es : List Episodio) (u : Episodio)
    (h : 30 < u.intervalo - u.ferias) : diasContados antes (es ++ [u]) = u.dias + u.diasAteParecer := by
  induction es generalizing antes with
  | nil => simp [diasContados, h]
  | cons e es ih => simp only [List.cons_append, diasContados]; exact ih _

/-! ## Arts. 32.º and 34.º: what happens at the end of the 18 months -/

inductive DesfechoTermo
  /-- goes before the board of the CGA with a view to retirement -/
  | juntaCGA
  | rescisao
  | regresso
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 32 (vigor 1900-01-01). What happens to fixed-term staff at the end of the 18 months.

Those who cannot return go before the board of the CGA if they meet the requirements for retirement, unless they choose to end
the contract; those who do not meet them have the contract ended. -/
def desfechoTermo (podeRegressar reuneRequisitos optaPelaRescisao : Bool) : DesfechoTermo :=
  if podeRegressar then .regresso
  else if reuneRequisitos && !optaPelaRescisao then .juntaCGA
  else .rescisao

/-- Request of the worker after the 18 months, with its day. -/
inductive Pedido34
  | juntaCGA (dia : Nat)
  | licenca (dia : Nat)

inductive Situacao34
  /-- still on sick leave until the decision of the CGA board (n.º 2) -/
  | faltasAteDecisaoCGA
  /-- unpaid leave asked for by the worker (n.º 1 b)) -/
  | licencaPedida
  /-- unpaid leave imposed by law (n.ºs 3, 4 and 5) -/
  | licencaAutomatica
  | retomouFuncoes
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 34 n.º 1 a) (vigor 1900-01-01). Last day to ask for the CGA board: 30 days from the end of the 18 months. -/
def limitePedidoCGA (C : Cal) (r : Contagem) (fimDos18Meses : Nat) : Nat := fimPrazo C r fimDos18Meses 30

/-- Source: Lei 35/2014 [decreto] art. 34 n.ºs 1 a 4 (vigor 1900-01-01). Situation of the worker after the 18 months.

Who meets the minimum conditions for retirement may ask for the CGA board in 30 days, or for unpaid leave; with no request in
that time the leave is automatic (a later request for leave changes nothing). Who does not meet them may ask for leave; otherwise, once notified, must be back at work the
next day (`retomaNoDiaImediato`) or passes to automatic leave. -/
def situacao34 (C : Cal) (r : Contagem) (fimDos18Meses : Nat) (reuneCondicoes : Bool) (pedido : Option Pedido34)
    (retomaNoDiaImediato : Bool) : Situacao34 :=
  if reuneCondicoes then
    match pedido with
    | some (.juntaCGA d) => if d ≤ limitePedidoCGA C r fimDos18Meses then .faltasAteDecisaoCGA else .licencaAutomatica
    | some (.licenca d) => if d ≤ limitePedidoCGA C r fimDos18Meses then .licencaPedida else .licencaAutomatica
    | none => .licencaAutomatica
  else
    match pedido with
    | some (.licenca _) => .licencaPedida
    | _ => if retomaNoDiaImediato then .retomouFuncoes else .licencaAutomatica

/-- Source: Lei 35/2014 [decreto] art. 34 n.ºs 5 e 6 (vigor 1900-01-01). Whether a worker found fit by the CGA board who falls ill again passes to unpaid leave.

Unless more than 30 consecutive days of service, without holidays, were done; not if in those 30 days there was a hospital stay,
outpatient treatment, or serious disabling illness confirmed by a medical board at the worker's request. -/
def licencaPorRecaida (aptoPelaCGA voltaAAdoecer : Bool) (diasDeServicoSemFerias : Nat)
    (internamento tratamentoAmbulatorio doencaGraveConfirmada : Bool) : Bool :=
  aptoPelaCGA && voltaAAdoecer && decide (diasDeServicoSemFerias ≤ 30) &&
    !(internamento || tratamentoAmbulatorio || doencaGraveConfirmada)

/-- Source: Lei 35/2014 [decreto] art. 34 n.º 7 (vigor 1900-01-01). First unjustified day for a worker who refuses the exams ordered by the CGA board: the date set for going before it. -/
def injustificadasPorRecusaDeExames (recusa : Bool) (dataFixada : Nat) : Option Nat :=
  if recusa then some dataFixada else none

/-- Source: Lei 35/2014 [decreto] art. 34 n.ºs 3 e 8 (vigor 1900-01-01). Whether a worker on unpaid leave may return now.

N.º 8: the leave asked for under n.º 1 b) is not tied to any waiting period. The post is still governed by LTFP art. 281.º: n.º 3
says so for the automatic leave (n.º 5: if the post is taken, wait for a vacant post in the staff plan); for the leave asked for,
n.º 4 gives the right to the post when the leave lasts under one year (`menosDeUmAno`), n.º 5 applies otherwise. -/
def podeRegressarDaLicenca (s : Situacao34) (menosDeUmAno postoOcupado postoVagoPrevisto : Bool) : Bool :=
  match s with
  | .licencaPedida => menosDeUmAno || !postoOcupado || postoVagoPrevisto
  | .licencaAutomatica => !postoOcupado || postoVagoPrevisto
  | _ => false

/-! ## Art. 41.º: careers not yet revised -/

inductive EstadoCarreira | extinta | revista | subsistente | porRever
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 41 n.ºs 1, 4 e 5 (vigor 1900-01-01). Whether a career, or a pay level of a comissão de serviço, stays as it was, against any other rule or agreement (n.º 5). -/
def mantemSe (e : EstadoCarreira) : Bool := e == .porRever

inductive MateriaTransicao | modalidadeDoVinculo | mobilidadeGeral | outra
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 41 n.º 1 a) (vigor 1900-01-01). Whether the transition by nominal list is carried out: after the revision, except for the kind of employment link and general mobility. -/
def transicaoExecutada (jaRevista : Bool) : MateriaTransicao → Bool
  | .modalidadeDoVinculo => true
  | .mobilidadeGeral => true
  | .outra => jaRevista

inductive RegimeCarreira
  /-- rules applicable on 31 December 2008, as changed by LTFP arts. 156.º to 158.º, 166.º, 167.º and Lei 12-A/2008 art. 113.º -/
  | regras2008Adaptadas
  | revisao
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 41 n.º 1 b) i) (vigor 1900-01-01). Rules of the career until and after the start of the revision (`none`: not yet revised). -/
def regimeDaCarreira (inicioDaRevisao : Option Date) (t : Date) : RegimeCarreira :=
  match inicioDaRevisao with
  | some r => if r ≤ t then .revisao else .regras2008Adaptadas
  | none => .regras2008Adaptadas

/-- Source: Lei 35/2014 [decreto] art. 41 n.º 1 b) ii) (vigor 1900-01-01). Until the revision, recruitment follows the order of LTFP art. 37.º n.º 1 d): first those in requalification, then the others, each by final ranking.

`a` and `b` are (in requalification, final mark); true when `a` comes before `b`. -/
def recrutadoAntes (a b : Bool × Nat) : Bool :=
  (a.1 && !b.1) || (a.1 == b.1 && decide (b.2 < a.2))

/-- Source: Lei 35/2014 [decreto] art. 41 n.º 1 b) iii) (vigor 1900-01-01). Whether a recruitment procedure lapses under Lei 12-A/2008 art. 110.º n.º 3: only if pending when the revision takes effect. -/
def concursoCaduca (inicioDaRevisao : Option Date) (abertura : Date) (fim : Option Date) (t : Date) : Bool :=
  match inicioDaRevisao with
  | none => false
  | some r => decide (r ≤ t) && decide (abertura < r) && (match fim with | some f => decide (r < f) | none => true)

/-- Source: Lei 35/2014 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Last day of the recruitment reserve, 18 months, when a reasoned order provides for one. -/
def fimReservaRecrutamento (despachoFundamentado : Bool) (constituicao : Date) : Option Date :=
  if despachoFundamentado then some (addMonths constituicao 18) else none

/-! ## Art. 43.º: police staff of the PSP -/

inductive RegimePSP | leiAnteriorALTFP | leiEspecial
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Last day for approving the special law. -/
def limiteLeiPSP : Date := ⟨2014, 12, 31⟩

/-- Source: Lei 35/2014 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Law that governs the police staff of the PSP on day `t`: the earlier law until the special law enters into force, however late. -/
def regimePSP (vigorLeiEspecial : Option Date) (t : Date) : RegimePSP :=
  match vigorLeiEspecial with
  | some v => if v ≤ t then .leiEspecial else .leiAnteriorALTFP
  | none => .leiAnteriorALTFP

/-- Source: DL 243/2015 [decreto] art. 167 (vigor 1900-01-01). Entry into force of the PSP statute, published on 19 October 2015. -/
def vigorEstatutoPSP : Date := primeiroDoSegundoMes ⟨2015, 10, 19⟩

/-- The special law came after the date set for it. The earlier law covered the gap, until 30 November 2015. -/
theorem estatuto_psp_tardio : limiteLeiPSP < (⟨2015, 10, 19⟩ : Date) ∧ vigorEstatutoPSP = ⟨2015, 12, 1⟩ ∧
    regimePSP (some vigorEstatutoPSP) ⟨2015, 11, 30⟩ = .leiAnteriorALTFP ∧
    regimePSP (some vigorEstatutoPSP) ⟨2015, 12, 1⟩ = .leiEspecial := by decide

/-! ## Annex, art. 10.º: services contracts -/

inductive ModalidadeServico
  /-- specific and exceptional work; `termoInicial` is the end first agreed, `fim` the actual end -/
  | tarefa (trabalhosEspecificos excecional : Bool) (termoInicial fim : Nat)
  /-- successive services in a liberal profession for a fixed monthly fee -/
  | avenca (prestacoesSucessivas profissaoLiberal retribuicaoCertaMensal : Bool)

/-- Source: Lei 35/2014 [anexo] art. 10 n.ºs 1 e 2 (vigor 1900-01-01). Whether a services contract fits one of the two forms.

Without subjection to the discipline, direction or working hours of the service; a tarefa cannot go beyond the term first
agreed. -/
def prestacaoRegular (disciplina direcao horario : Bool) (m : ModalidadeServico) : Bool :=
  !disciplina && !direcao && !horario &&
    match m with
    | .tarefa e x t f => e && x && decide (f ≤ t)
    | .avenca s l r => s && l && r

/-- Source: Lei 35/2014 [anexo] art. 10 n.º 2 b) (vigor 1900-01-01). Either party may end an avença at any time with 60 days' notice, even with a clause of tacit renewal; no compensation is due.

Whether the end on day `fim` respects the notice given on day `aviso`, and the compensation due.
«com aviso prévio de 60 dias» is a period that runs from the notice, not a minimum counted back, and
`fim` is the last day of the contract, so it may be the 60th day itself. The 60 days are running
days or, if the notice is a period under art. 3 of the approving act, working days. -/
def cessacaoAvenca (C : Cal) (r : Contagem) (aviso fim : Nat)
    (_clausulaDeProrrogacaoTacita : Bool) : Bool × Cents :=
  match r with
  | .civil => (decide (aviso + 60 ≤ fim), 0)
  | .administrativa => (decide (addC C.biz aviso 60 ≤ fim), 0)

structure EfeitosPrestacao where
  nulo : Bool
  /-- an employment link with the public employer comes into being -/
  vinculo : Bool
  /-- the contract has its full effects on the day considered -/
  efeitos : Bool
  /-- civil, financial and disciplinary liability of the person responsible may arise -/
  responsabilidade : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 10 n.ºs 3 e 4 (vigor 1900-01-01). Effects of legal subordination in a services contract.

The contract is void and never becomes a public employment link, but keeps its full effects for the time it was carried out. -/
def efeitos10 (subordinacaoJuridica emExecucao : Bool) : EfeitosPrestacao :=
  ⟨subordinacaoJuridica, false, emExecucao, subordinacaoJuridica⟩

/-! ## Annex, arts. 16.º-F and 16.º-G: health and safety fines -/

/-- Source: Lei 35/2014 [anexo] art. 16-F n.ºs 1 a 3 (vigor 1900-01-01). Limits of the fine, in half-UC: those of CT art. 555.º, with the maximum doubled for very serious infractions. -/
def coima16F (g : Grav) (c : Culpa) : Frame :=
  let f := f555 g c
  if g = .mg then ⟨f.lo, 2 * f.hi⟩ else f

/-- Source: Lei 35/2014 [anexo] art. 16-F n.º 4 (vigor 1900-01-01). Whether the infraction is made public as an additional penalty.

Same words as CT art. 562.º n.º 1, so the same two readings. `qualificadorComum`: "praticada com dolo ou negligência grosseira" also
governs the very serious infraction, not only the repeated serious one. -/
def publicidade16F (qualificadorComum : Bool) (g : Grav) (c : Culpa) (negligenciaGrosseira reincidencia : Bool) : Bool :=
  if qualificadorComum then pubA g c negligenciaGrosseira reincidencia else pubB g c negligenciaGrosseira reincidencia

/-- The readings differ exactly for a very serious infraction by simple negligence. -/
theorem leituras16F : ∀ (g : Grav) (c : Culpa) (grosseira reinc : Bool),
    publicidade16F true g c grosseira reinc ≠ publicidade16F false g c grosseira reinc ↔
      g = .mg ∧ c = .neg ∧ grosseira = false := by
  intro g c a b; cases g <;> cases c <;> cases a <;> cases b <;> decide

/-- In CT art. 555.º the ranges for negligence and intent only touch (25 UC). Here a very serious infraction by negligence may be
fined up to 50 UC, twice the minimum for intent. -/
theorem coima_negligencia_acima_do_minimo_do_dolo :
    (f555 .mg .neg).hi = (f555 .mg .dolo).lo ∧ (coima16F .mg .neg).hi = 2 * (coima16F .mg .dolo).lo := by decide

/-- Source: Lei 35/2014 [anexo] art. 16-G (vigor 1900-01-01). Who gets a fine of `x` cents, in 10⁻⁵ cent: labour inspectorate (50 %), social security budget (25 %), State budget (25 %). -/
def destino16G (x : Cents) : Int × Int × Int := (scaled x 50000, scaled x 25000, scaled x 25000)

/-- The three shares exhaust the fine. -/
theorem destino_total (x : Cents) :
    (destino16G x).1 + (destino16G x).2.1 + (destino16G x).2.2 = scaled x 100000 := by
  simp only [destino16G, scaled]; omega

/-! ## Annex, art. 17.º: requirements of the worker -/

structure Candidato where
  nascimento : Date
  nacionalidadePortuguesa : Bool
  /-- nationality waived by the Constitution, an international convention or a special law -/
  nacionalidadeDispensada : Bool
  /-- barred from public functions -/
  inibido : Bool
  /-- barred from the functions applied for -/
  interdito : Bool
  robustezEPerfil : Bool
  vacinacaoObrigatoria : Bool

/-- Source: Lei 35/2014 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Whether Portuguese nationality may be demanded at all.

Only in the situations of art. 15.º n.º 2 of the Constitution: functions not mainly technical, or reserved to citizens by the
Constitution or the law. -/
def nacionalidadeExigivel (predominantementeTecnica reservadaACidadaos : Bool) : Bool :=
  !predominantementeTecnica || reservadaACidadaos

/-- Source: Lei 35/2014 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Whether the worker meets the general requirements for a public employment link on day `t`.

Special requirements set by other laws are not included. Alínea c) is read as excluding both the person barred from public
functions and the one barred from these functions. -/
def reuneRequisitos17 (x : Candidato) (predominantementeTecnica reservadaACidadaos : Bool) (t : Date) : Bool :=
  (x.nacionalidadePortuguesa || x.nacionalidadeDispensada ||
    !nacionalidadeExigivel predominantementeTecnica reservadaACidadaos) &&
  decide (addMonths x.nascimento 216 ≤ t) && (!x.inibido && !x.interdito) && x.robustezEPerfil && x.vacinacaoObrigatoria

/-- "não inibição ... ou não interdição": taken literally as "one or the other is absent" it would admit whoever is only barred from
all public functions, or only from these. The readings differ exactly there. -/
theorem leituras17c (inibido interdito : Bool) :
    (!inibido && !interdito) ≠ (!inibido || !interdito) ↔ inibido ≠ interdito := by
  cases inibido <;> cases interdito <;> decide

end Law.Acts.Lei_35_2014.P001
