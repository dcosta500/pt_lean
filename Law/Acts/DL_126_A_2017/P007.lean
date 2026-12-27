import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 126-A/2017 (prestação social para a inclusão, PSI), batch 007

## Articles formalized
art. 8 (third-party liability: complement withheld until the complement due reaches the loss-of-earning-capacity
indemnity, presumed 2/3 of the total), 9 (legal residence), 13 (24-month inhibition after false declarations),
14 (household: DL 70/2010 art. 4 n.º 1 with alínea b) cut down to adult relatives in straight line, 1st degree),
15 (general conditions: 60 % / 80 % with invalidity pension, the 55-year rules, n.º 9 civil-protection agents),
16 (complement conditions), 19 (monthly base component), 19-A (35 % single-parent increase for minors),
20 (accumulation threshold), 23 (start of the right), 25 (reassessment), 27 (suspension and resumption),
28 (cessation), 32 (10-working-day declaration duty), 35 (missing documents: 10 working days, one year),
36 n.os 4–5 (5 € accumulation, 1 € floor), 37 (five-year prescription), 47 (coima frames), 48 (conversion of
SMV / social invalidity pension), 52 (transitional rules).

Triaged: none.

## Modelling choices and readings
* Money in `Cents`; incapacity degrees in milli-percent (`Rate`, 60 % = 60000). Reference values (art. 18, 21),
  the art. 20 n.º 3 ceiling and the normal pension age are parameters (set by portaria / other acts).
* Art. 19/20 mix annual thresholds with monthly amounts; all amounts are taken annual here (monthly = annual / 12;
  the text does not say how to round). Exact percentages are kept as `scaled` (10⁻⁵ cent).
* Art. 19 n.º 2 "idade até 18 anos" is ambiguous at exactly 18; both readings are kept (`leituraInclusiva`).
  Art. 19-A and art. 16 a) use "inferior a 18" / "igual ou superior a 18" (`n19_dezoito_leituras`).
* Art. 19 n.º 2 (minors: 50 % "independentemente dos rendimentos") and n.º 6 (≥ 80 %: 100 %
  "independentemente dos rendimentos") overlap for a minor with ≥ 80 %; n.º 2 is applied as the special rule
  (`n19_menor80_colisao` shows the literal amounts differ). Note, not a finding: n.º 2 is the age-specific rule.
* Art. 19-A on top of n.º 2: 50 % × 135 % = 67,5 % of the reference value, exact.
* Art. 9 n.º 2 c): "salvo se ... estatuto de refugiado" waives the one-year stay only, not the title.
* Art. 15 n.º 6: a ≥ 80 % degree obtained by an aggravation requested at or after 55 counts as below 80 %.
* Art. 27 n.º 1 a): "requereu a reavaliação até 90 dias antes daquela data ... durante aquele período" is read as
  a request made within the 90 days before the expiry date (inclusive).
* Working days (arts. 32, 35) are counted by the caller; holidays are outside this text.
* "x meses/anos após" = same day of the month k months later, clamped to the month's last day.
* Art. 37: the day of the payment is not counted, so the five years end on its fifth anniversary; on
  a Sunday or holiday that end passes to the next working day (Código Civil, arts. 279 b), c), e)
  and 296, `passaFim`). The other reading: a prescription is a duration, and its end does not pass.
* Art. 28 n.º 4 refers to "o prazo previsto no artigo 32.º" = the 10 working days of art. 32 n.º 1 (read).
* Art. 13 cites "pessoas referidas no artigo 32.º", which in turn refers to the person of art. 31 (read);
  consistent with art. 27 n.º 1 f).
* Dates: publication 2017-10-06 (DB header); art. 54 n.º 1 effects 2017-10-01, n.º 2 complement 2018-10-01 (read).

## Notes (not findings)
* Art. 15 n.º 7 (onset before 55) covers most cases of n.os 4–5 (request before 55); kept separately as written.
* Art. 20 with work income: the work income is added to the threshold and to the income, so it cancels below the
  ceiling (`n20_trabalho_neutro`); if the portaria ceiling were below the complement reference value, the first
  cent of work income would lower the threshold (`n20_degrau_se_teto_baixo`).
* Art. 36: since every month counts at least 1 €, payment happens at least every 5 months (`n36_pagamento_5_meses`).
* Art. 52: the n.º 2 conversion deadline (2023-10-01) ends three months before the n.º 1 maintenance
  (2023-12-31) (`n52_prazo_antes_fim`). Art. 52 n.º 6 writes "complemento social para idosos" for the CSI
  (naming slip; n.º 5 and n.º 7 use "solidário"). Art. 52 n.os 5, 6 and 9 are spent (dates in 2018 / first semester).
* Art. 14: siblings (collateral 2nd degree), included by DL 70/2010 art. 4 n.º 1 b), are excluded for the PSI
  (`n14_irmaos_excluidos`).

## Findings
* Art. 47: the same false declaration (e.g. about residence: art. 27 n.º 1 b) and art. 32 n.º 1 d))
  falls in the letter of both numbers (`n47_sobreposicao`), and the article does not say how they
  combine. The result depends on the reading:
  - n.º 1 (which needs "concessão indevida") as the special rule: a declaration that obtained an
    undue grant is punished at most 250 €, and the same declaration with no undue grant (n.º 2 only)
    at least 250 € (`n47_inversao`);
  - both numbers in concurso: the coima "não pode ser inferior à mais elevada das coimas
    concretamente aplicadas" (DL 433/82 art. 19 n.º 3), so the undue grant is never punished below
    n.º 2 and the inversion disappears.

## Left out
Art. 36 n.os 1–3 (choice of payee: options, not a deterministic rule); 15 n.º 8 (competence of a certifying entity);
15 n.º 10 and 9 n.º 1 international-instrument exceptions (Bool inputs only).
-/

namespace Law.Acts.DL_126_A_2017.P007

open Law
open Law.Prazos (passaFim)

/-! ## Calendar helpers -/

/-- First day of the month of `t`. -/
def inicioMes (t : Date) : Date := ⟨t.y, t.m, 1⟩

/-- First day of the month after `t`. -/
def inicioMesSeguinte (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- `t` plus `k` calendar months, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` plus `k` years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Source: DL 126-A/2017 [corpo] art. 54 n.º 1 (vigor 1900-01-01). The decree produces effects on 1 October 2017. -/
def producaoEfeitos : Date := ⟨2017, 10, 1⟩

/-- Source: DL 126-A/2017 [corpo] art. 54 n.º 2 (vigor 1900-01-01). Complement rules in force from 1 October 2018. -/
def inicioComplemento : Date := ⟨2018, 10, 1⟩

/-- Incapacity thresholds (milli-percent). -/
def pct60 : Rate := 60000
def pct80 : Rate := 80000

/-! ## Art. 8 — third-party civil liability -/

/-- Source: DL 126-A/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Loss-of-earning-capacity indemnity, times 3
(exact): the discriminated amount, or else two thirds of the total indemnity. -/
def indemnizacaoPCGx3 (discriminada : Option Cents) (total : Cents) : Int :=
  match discriminada with
  | some v => 3 * v
  | none => 2 * total

/-- Source: DL 126-A/2017 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The complement is not paid while there is
third-party liability for the fact causing a ≥ 60 % disability and the sum of complement due has not yet reached the
loss-of-earning-capacity indemnity. -/
def complementoRetido (terceiroResponsavel : Bool) (incapacidade : Rate) (somaDevida : Cents)
    (discriminada : Option Cents) (total : Cents) : Bool :=
  terceiroResponsavel && decide (pct60 ≤ incapacidade) &&
    decide (3 * somaDevida < indemnizacaoPCGx3 discriminada total)

/-! ## Art. 9 — legal residence -/

inductive Nacionalidade
  | nacional
  | ueEeeLivreCirculacao
  | outroEstado
  | apatrida
  deriving DecidableEq, Repr

structure Residencia where
  nac : Nacionalidade
  residenciaHabitualPT : Bool
  certificadoRegistoUE : Bool
  /-- holds a temporary-stay visa, residence visa, temporary or permanent residence permit -/
  tituloResidencia : Bool
  emTerritorioNacional : Bool
  mesesComTitulo : Nat
  refugiado : Bool
  /-- an international instrument or special legislation provides otherwise -/
  instrumentoInternacional : Bool

/-- Source: DL 126-A/2017 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Legal residents in Portugal: nationals with
habitual residence; EU/EEA/free-movement nationals with registration certificate; others and stateless persons with a
title, present in the territory and with at least one year with the title, unless granted refugee status. -/
def residenteLegal (r : Residencia) : Bool :=
  match r.nac with
  | .nacional => r.residenciaHabitualPT
  | .ueEeeLivreCirculacao => r.certificadoRegistoUE
  | .outroEstado | .apatrida =>
      r.tituloResidencia && r.emTerritorioNacional && (decide (12 ≤ r.mesesComTitulo) || r.refugiado)

/-- Source: DL 126-A/2017 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Residence requirement for the right. -/
def requisitoResidencia (r : Residencia) : Bool := r.instrumentoInternacional || residenteLegal r

/-! ## Art. 13 — false declarations -/

/-- Source: DL 126-A/2017 [corpo] art. 13 (vigor 1900-01-01). False declarations (by the holder or the art. 31/32
person) that cause or may cause undue grant or payment bar access to the right for 24 months after knowledge. -/
def inibido (falsaDeclaracao resultaOuPodeResultarIndevido : Bool) (conhecimento hoje : Date) : Bool :=
  falsaDeclaracao && resultaOuPodeResultarIndevido &&
    decide (conhecimento ≤ hoje) && decide (hoje < addMonths conhecimento 24)

/-! ## Art. 14 — household -/

/-- Relations listed in DL 70/2010 art. 4 n.º 1 (read this session). -/
inductive Relacao
  | conjugeOuUniao2Anos
  /-- alínea b): adult relative or in-law, straight line, degree `g` -/
  | parenteMaiorRecta (g : Nat)
  /-- alínea b): adult relative or in-law, collateral line, degree `g` -/
  | parenteMaiorColateral (g : Nat)
  | parenteMenor
  | adotanteTutorConfiado
  | adotadoTuteladoConfiado
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 70/2010 [corpo] art. 4 n.º 1 (vigor 2017-07-29). General household: spouse/partner > 2 years, adult
relatives up to the 3rd degree (straight and collateral), minor relatives, adopters/tutors, adoptees/wards, living in
economia comum. -/
def membroDL70 (rel : Relacao) (economiaComum : Bool) : Bool :=
  economiaComum &&
    match rel with
    | .conjugeOuUniao2Anos => true
    | .parenteMaiorRecta g => decide (1 ≤ g ∧ g ≤ 3)
    | .parenteMaiorColateral g => decide (2 ≤ g ∧ g ≤ 3)
    | .parenteMenor | .adotanteTutorConfiado | .adotadoTuteladoConfiado => true
    | .outra => false

/-- Source: DL 126-A/2017 [corpo] art. 14 n.º 2 (vigor 1900-01-01). PSI household: as DL 70/2010 art. 4 n.º 1,
except alínea b), where only adult relatives in straight line up to the 1st degree count. -/
def membroAgregadoPSI (rel : Relacao) (economiaComum : Bool) : Bool :=
  match rel with
  | .parenteMaiorRecta g => economiaComum && decide (g = 1)
  | .parenteMaiorColateral _ => false
  | r => membroDL70 r economiaComum

theorem n14_irmaos_excluidos :
    membroDL70 (.parenteMaiorColateral 2) true = true ∧
    membroAgregadoPSI (.parenteMaiorColateral 2) true = false := by decide

theorem n14_psi_subconjunto (rel : Relacao) (e : Bool) :
    membroAgregadoPSI rel e = true → membroDL70 rel e = true := by
  cases rel <;> cases e <;> simp [membroAgregadoPSI, membroDL70] <;> omega

/-! ## Art. 15 — general conditions -/

structure Condicoes where
  residenciaArt9 : Bool
  incapacidade : Rate
  /-- holds an invalidity pension of a compulsory scheme (n.º 2) -/
  pensaoInvalidez : Bool
  /-- the ≥ 80 % degree results from an aggravation whose certification was requested at or after 55 (n.º 6) -/
  agravamento80Tardio : Bool
  idade : Nat
  certificacaoRequeridaAntes55 : Bool
  recursoJuntaRequeridaAntes55 : Bool
  inicioDeficiencia60Antes55 : Bool
  /-- n.º 9: firefighter, security forces, armed forces, maritime police, INEM or forest sapper -/
  agenteProtecao : Bool
  /-- n.º 9: disability directly and exclusively from a registered accident in a protection/rescue mission
  occurring between 55 and the normal pension age -/
  acidenteMissaoEntreIdades : Bool
  idadeNormalPensao : Nat

/-- Source: DL 126-A/2017 [corpo] art. 15 n.º 6 (vigor 2021-02-09). Degree that counts: an aggravation to ≥ 80 %
requested at or after 55 does not count as ≥ 80 %. -/
def incapacidadeRelevante (c : Condicoes) : Rate :=
  if pct80 ≤ c.incapacidade ∧ c.agravamento80Tardio then pct80 - 1 else c.incapacidade

/-- Source: DL 126-A/2017 [corpo] art. 15 n.º 2 (vigor 2021-02-09). Threshold: 80 % with an invalidity pension,
60 % otherwise (n.º 1). -/
def limiarIncapacidade (pensaoInvalidez : Bool) : Rate := if pensaoInvalidez then pct80 else pct60

/-- Source: DL 126-A/2017 [corpo] art. 15 n.º 4 (vigor 2021-02-09). Age condition: under 55, or (n.os 4, 5, 7)
certification / appeal requested before 55 or onset before 55, or (n.º 9) a protection agent aged between 55 and the
normal pension age disabled by a mission accident in that age range. -/
def condicaoIdade (c : Condicoes) : Bool :=
  decide (c.idade < 55) || c.certificacaoRequeridaAntes55 || c.recursoJuntaRequeridaAntes55 ||
    c.inicioDeficiencia60Antes55 ||
    (c.agenteProtecao && c.acidenteMissaoEntreIdades && decide (55 ≤ c.idade ∧ c.idade ≤ c.idadeNormalPensao))

/-- Source: DL 126-A/2017 [corpo] art. 15 n.º 1 (vigor 2021-02-09). Right to the PSI: art. 9 residence, certified
degree at or above the applicable threshold, and the age condition. -/
def direitoPrestacao (c : Condicoes) : Bool :=
  c.residenciaArt9 && decide (limiarIncapacidade c.pensaoInvalidez ≤ incapacidadeRelevante c) && condicaoIdade c

/-- A pensioner whose 80 % comes from a late aggravation never qualifies through n.º 2. -/
theorem n15_agravamento_tardio_pensionista (c : Condicoes) (hp : c.pensaoInvalidez = true)
    (ha : c.agravamento80Tardio = true) : direitoPrestacao c = false := by
  unfold direitoPrestacao incapacidadeRelevante limiarIncapacidade pct80
  simp only [hp, ha]
  by_cases h : (80000 : Int) ≤ c.incapacidade <;> simp [h] <;> omega

/-! ## Art. 16 — complement conditions -/

/-- Source: DL 126-A/2017 [corpo] art. 16 (vigor 2019-09-07). Complement: age ≥ 18, not institutionalised in a
State-funded facility or foster family, not in pre-trial detention or serving a prison sentence. Applies from
1 October 2018 (art. 54 n.º 2). -/
def condicoesComplemento (idade : Nat) (institucionalizado preso : Bool) (hoje : Date) : Bool :=
  decide (inicioComplemento ≤ hoje) && decide (18 ≤ idade) && !institucionalizado && !preso

/-! ## Art. 20 — accumulation threshold -/

/-- Source: DL 126-A/2017 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Annual accumulation threshold of the base
component (holders with 60–80 %, n.º 5): the complement reference value without work income; with work income
(n.º 4: incl. previdencial sickness/unemployment/parental benefits) the lesser of reference + work income and the
portaria ceiling (n.os 2, 3). -/
def limiarAcumulacao (refComplemento rendTrabalho tetoPortaria : Cents) : Cents :=
  if rendTrabalho ≤ 0 then refComplemento else min (refComplemento + rendTrabalho) tetoPortaria

theorem n20_trabalho_neutro (refC outros w teto : Cents) (hw : 0 < w) (ht : refC + w ≤ teto) :
    limiarAcumulacao refC w teto - (outros + w) = limiarAcumulacao refC 0 teto - outros := by
  unfold Cents at *
  unfold limiarAcumulacao
  rw [if_neg (show ¬ (w ≤ 0) by omega), if_pos (Int.le_refl 0), Int.min_eq_left ht]
  omega

theorem n20_degrau_se_teto_baixo (refC w teto : Cents) (hw : 0 < w) (ht : teto < refC) :
    limiarAcumulacao refC w teto < limiarAcumulacao refC 0 teto := by
  unfold Cents at *
  unfold limiarAcumulacao
  rw [if_neg (show ¬ (w ≤ 0) by omega), if_pos (Int.le_refl 0)]
  have := Int.min_le_right (refC + w) teto
  omega

/-! ## Arts. 19 and 19-A — base component -/

structure Base where
  idade : Nat
  incapacidade : Rate
  /-- annual reference income of art. 10 (includes the work income) -/
  rendimentos : Cents
  /-- annual work income (art. 20 n.os 2, 4) -/
  rendTrabalho : Cents
  refBase : Cents
  refComplemento : Cents
  tetoPortaria : Cents
  /-- art. 19-A: single adult relative / adopter / tutor / ... exercising parental responsibilities -/
  monoparental : Bool
  /-- art. 19-A n.º 2: entrusted within a residential response -/
  respostaResidencial : Bool

/-- Source: DL 126-A/2017 [corpo] art. 19-A (vigor 2019-09-07). +35 % for minors in a single-parent household,
not in residential care. -/
def acrescimoMonoparental (b : Base) : Bool :=
  decide (b.idade < 18) && b.monoparental && !b.respostaResidencial

/-- Source: DL 126-A/2017 [corpo] art. 19 n.º 2 (vigor 2019-09-07). Annual base component in units of 10⁻⁵ cent
(`scaled`): minors (n.º 2, reading inclusive or strict at 18) 50 % (67,5 % with the art. 19-A increase); ≥ 80 %
(n.º 6) or no income (n.º 1) the full reference value; 60–80 % with income (n.º 3) the threshold minus the income,
capped at the reference value; nothing below 60 %. -/
def componenteBase (leituraInclusiva : Bool) (b : Base) : Int :=
  let menor := if leituraInclusiva then decide (b.idade ≤ 18) else decide (b.idade < 18)
  if menor then scaled b.refBase (if acrescimoMonoparental b then 67500 else 50000)
  else if pct80 ≤ b.incapacidade then scaled b.refBase 100000
  else if b.incapacidade < pct60 then 0
  else if b.rendimentos ≤ 0 then scaled b.refBase 100000
  else
    scaled (max 0 (min (limiarAcumulacao b.refComplemento b.rendTrabalho b.tetoPortaria - b.rendimentos)
      b.refBase)) 100000

/-- Literal n.º 6 amount (≥ 80 %: full reference value), to compare with n.º 2 for minors. -/
def componenteN6 (b : Base) : Int := scaled b.refBase 100000

theorem n19_menor80_colisao (b : Base) (hi : b.idade < 18) (hm : acrescimoMonoparental b = false)
    (_h80 : pct80 ≤ b.incapacidade) (hr : 0 < b.refBase) :
    componenteBase false b < componenteN6 b := by
  have hr' : (0 : Int) < b.refBase := hr
  unfold componenteBase componenteN6 scaled
  simp [hi, hm]
  omega

theorem n19_dezoito_leituras (b : Base) (h18 : b.idade = 18) (h80 : pct80 ≤ b.incapacidade)
    (hr : 0 < b.refBase) :
    componenteBase true b < componenteBase false b ∧ acrescimoMonoparental b = false := by
  have hr' : (0 : Int) < b.refBase := hr
  unfold componenteBase acrescimoMonoparental scaled
  simp [h18]
  simp [h80]
  omega

/-! ## Art. 23 — start of the right -/

structure Requerimento where
  dataRequerimento : Date
  /-- date the last supporting document is presented (n.º 2) -/
  dataUltimoDocumento : Date
  outrosDocumentosCompletos : Bool
  /-- n.os 3, 5: proof of a certification request made before 55 -/
  pedidoCertificacaoAntes55 : Bool
  /-- n.º 4: aged 55+, proof of congenital disability or acquired before 55 -/
  congenitaOuAntes55 : Bool
  /-- n.º 4, 6: aged 55+, proof of an appeal against the medical board -/
  recursoJunta : Bool
  /-- later certification of a ≥ 60 % degree -/
  certificado60 : Bool

/-- Source: DL 126-A/2017 [corpo] art. 23 n.º 2 (vigor 2025-01-01). Date the application counts as fully
instructed: the last document's date; with a certification request (n.º 3) or an appeal (n.º 4) and nothing else
missing, the application date, provided ≥ 60 % is later certified; with proof of congenital/pre-55 disability
(n.º 4), the application date. `none` if the conditional certification fails. -/
def dataInstruido (r : Requerimento) : Option Date :=
  if r.outrosDocumentosCompletos && r.congenitaOuAntes55 then some r.dataRequerimento
  else if r.outrosDocumentosCompletos && (r.pedidoCertificacaoAntes55 || r.recursoJunta) then
    if r.certificado60 then some r.dataRequerimento else none
  else some (if r.dataRequerimento ≤ r.dataUltimoDocumento then r.dataUltimoDocumento else r.dataRequerimento)

/-- Source: DL 126-A/2017 [corpo] art. 23 n.º 1 (vigor 2025-01-01). The PSI is due from the start of the month in
which the application was fully instructed (n.os 5, 6: the month of the application with the board request). -/
def inicioDireito (r : Requerimento) : Option Date := (dataInstruido r).map inicioMes

/-! ## Art. 25 — reassessment -/

/-- Source: DL 126-A/2017 [corpo] art. 25 n.º 1 (vigor 2018-05-16). Reassessment due: 12 months after the start or
the last reassessment, or (n.os 2, 3) on a communicated change of household, income or degree, or of the reference
values / ceilings of arts. 18, 20, 21. -/
def reavaliacaoDevida (ultima hoje : Date) (alteracaoComunicada alteracaoValoresReferencia : Bool) : Bool :=
  decide (addMonths ultima 12 ≤ hoje) || alteracaoComunicada || alteracaoValoresReferencia

/-! ## Art. 27 — suspension and resumption -/

structure Suspensao where
  hoje : Date
  validadeAtestado : Date
  /-- date the reassessment of the certificate was requested, if any -/
  pedidoReavaliacao : Option Date
  impossibilitadoDoenca : Bool
  perdeuResidencia : Bool
  diasAusenciaAno : Nat
  ausenciaJustificada : Bool
  incapacidade : Rate
  naoFaculteRendimentos : Bool
  naoDisponibilizaProvas : Bool
  provasFalsasDeclaracoes : Bool

/-- Source: DL 126-A/2017 [corpo] art. 27 n.º 1 a) (vigor 2025-01-01). Certificate expiry suspends unless the
reassessment was requested within the 90 days before expiry, or illness prevented it. -/
def suspensaoAtestado (s : Suspensao) : Bool :=
  decide (s.validadeAtestado ≤ s.hoje) && !s.impossibilitadoDoenca &&
    !(match s.pedidoReavaliacao with
      | some p => decide (s.validadeAtestado.toDays ≤ p.toDays + 90 ∧ p ≤ s.validadeAtestado)
      | none => false)

/-- Source: DL 126-A/2017 [corpo] art. 27 n.º 1 (vigor 2025-01-01). Suspension of the base component: a) expired
certificate, b) loss of residence, c) absence > 30 days a year not for health/studies/training, d) income info not
given with degree < 80 %, e) proofs not given, f) proof of false declarations. -/
def suspendeBase (s : Suspensao) : Bool :=
  suspensaoAtestado s || s.perdeuResidencia || (decide (30 < s.diasAusenciaAno) && !s.ausenciaJustificada) ||
    (s.naoFaculteRendimentos && decide (s.incapacidade < pct80)) || s.naoDisponibilizaProvas ||
    s.provasFalsasDeclaracoes

/-- Source: DL 126-A/2017 [corpo] art. 27 n.º 2 (vigor 2025-01-01). Suspension of the complement: base suspended,
proofs not given, prison, institutionalisation. -/
def suspendeComplemento (s : Suspensao) (naoProvasComplemento preso institucionalizado : Bool) : Bool :=
  suspendeBase s || naoProvasComplemento || preso || institucionalizado

/-- Source: DL 126-A/2017 [corpo] art. 27 n.º 4 (vigor 2025-01-01). Suspension and resumption take effect the
month after the managing entity learns the facts (or receives the resumption request). -/
def efeitoSuspensaoRetoma (conhecimento : Date) : Date := inicioMesSeguinte conhecimento

theorem n27_ausencia_30_dias (s : Suspensao) (h : s.diasAusenciaAno = 30)
    (ha : suspensaoAtestado s = false) (hr : s.perdeuResidencia = false) (hd : s.naoFaculteRendimentos = false)
    (he : s.naoDisponibilizaProvas = false) (hf : s.provasFalsasDeclaracoes = false) :
    suspendeBase s = false := by
  simp [suspendeBase, h, ha, hr, hd, he, hf]

/-! ## Art. 28 — cessation -/

structure Cessacao where
  condicaoPerdidaSemSuspensao : Bool
  incapacidade : Rate
  pensaoInvalidez : Bool
  inicioSuspensao : Option Date
  causaSuprida : Bool
  desistencia : Bool
  morte : Bool
  hoje : Date

/-- Source: DL 126-A/2017 [corpo] art. 28 n.º 1 (vigor 2019-09-07). Cessation: a) loss of a condition that does not
lead to suspension, b) degree below the art. 15 n.os 1–2 threshold, c) 180 days after the start of a suspension not
cured, d) withdrawal, e) death. -/
def cessa (c : Cessacao) : Bool :=
  c.condicaoPerdidaSemSuspensao || decide (c.incapacidade < limiarIncapacidade c.pensaoInvalidez) ||
    (match c.inicioSuspensao with
     | some d => !c.causaSuprida && decide (d.addDays 180 ≤ c.hoje)
     | none => false) ||
    c.desistencia || c.morte

/-- Source: DL 126-A/2017 [corpo] art. 28 n.º 2 (vigor 2019-09-07). Cessation of the base component entails
cessation of the complement. -/
def cessaComplemento (cessaBase cessaPropria : Bool) : Bool := cessaBase || cessaPropria

/-- Source: DL 126-A/2017 [corpo] art. 28 n.º 3 (vigor 2019-09-07). Effects from the start of the month after the
cause; for a change of degree (n.º 4) from the start of the month after the end of the art. 32 10-working-day term
(`termoArt32`, computed by the caller). -/
def efeitoCessacao (causa : Date) (alteracaoGrau : Bool) (termoArt32 : Date) : Date :=
  if alteracaoGrau then inicioMesSeguinte termoArt32 else inicioMesSeguinte causa

/-! ## Art. 32 — duties of beneficiaries -/

/-- Source: DL 126-A/2017 [corpo] art. 32 n.º 1 (vigor 2019-09-07). A change, suspension or cessation situation
(household, income, degree, residence, work, social response) must be declared within 10 working days of its
occurrence (`diasUteis` counted by the caller). -/
def declaracaoTempestiva (diasUteis : Nat) : Bool := decide (diasUteis ≤ 10)

/-! ## Art. 35 — missing documents -/

/-- Source: DL 126-A/2017 [corpo] art. 35 n.º 2 (vigor 1900-01-01). The award procedure is suspended if a missing
document is not delivered within 10 working days of notification; if the missing document is the multi-use
certificate and the certification request was delivered (n.º 3), only one year after that request (n.º 4). -/
def procedimentoSuspenso (faltaAtestado pedidoCertificacaoEntregue : Bool) (diasUteisDesdeNotificacao : Nat)
    (dataPedidoCertificacao hoje : Date) : Bool :=
  if faltaAtestado && pedidoCertificacaoEntregue then decide (addYears dataPedidoCertificacao 1 ≤ hoje)
  else decide (10 < diasUteisDesdeNotificacao)

/-! ## Art. 36 — payment -/

/-- Source: DL 126-A/2017 [corpo] art. 36 n.º 5 (vigor 2021-02-09). A monthly amount under 1 € is raised to 1 €. -/
def montanteMensalEfetivo (a : Cents) : Cents := if a < 100 then 100 else a

/-- Source: DL 126-A/2017 [corpo] art. 36 n.º 4 (vigor 2021-02-09). Amounts under 5 € are paid only once the
accumulated monthly amounts reach 5 €. -/
def pagaAgora (acumulado : Cents) : Bool := decide (500 ≤ acumulado)

theorem n36_minimo (a : Cents) : (100 : Int) ≤ montanteMensalEfetivo a := by
  unfold montanteMensalEfetivo
  split <;> rename_i h <;> simp only [Cents] at * <;> omega

theorem n36_pagamento_5_meses (a1 a2 a3 a4 a5 : Cents) :
    pagaAgora (montanteMensalEfetivo a1 + montanteMensalEfetivo a2 + montanteMensalEfetivo a3 +
      montanteMensalEfetivo a4 + montanteMensalEfetivo a5) = true := by
  have := n36_minimo a1; have := n36_minimo a2; have := n36_minimo a3; have := n36_minimo a4
  have := n36_minimo a5
  unfold pagaAgora
  simp only [decide_eq_true_eq]
  simp only [Cents] at *
  omega

/-! ## Art. 37 — prescription -/

/-- Source: DL 126-A/2017 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Instalments due prescribe five
years counted from the day after they were placed for payment with the creditor's knowledge (n.º 2),
the end passed from a Sunday or holiday; those suspended for the holder's default count as placed
(n.º 3). -/
def prescrita (colocacaoPagamento hoje : Date) : Bool :=
  decide (passaFim (Law.Prazos.addMonths colocacaoPagamento 60) < hoje)

/-- Placed for payment on 8 March 2021: the five years end on Sunday, 8 March 2026. Placed on 28
February 2024, the eve of the leap day: they end on 28 February 2029, a Wednesday. -/
example : [9, 10].map (fun d => prescrita ⟨2021, 3, 8⟩ ⟨2026, 3, d⟩) = [false, true] ∧
    prescrita ⟨2024, 2, 28⟩ ⟨2029, 2, 28⟩ = false ∧
    prescrita ⟨2024, 2, 28⟩ ⟨2029, 3, 1⟩ = true := by
  decide +kernel

/-! ## Art. 47 — coimas -/

/-- Articles whose situations a false declaration may concern. -/
inductive Situacao
  | art27 | art28 | art30 | art33 | art32 | art34
  deriving DecidableEq, Repr

structure Infracao where
  situacoes : List Situacao
  omissao : Bool
  concessaoIndevida : Bool

/-- Source: DL 126-A/2017 [corpo] art. 47 n.º 1 (vigor 2017-10-07). False declarations or omissions on situations of
arts. 27, 28, 30, 33 resulting in undue grant: coima 100 € to 250 €. -/
def n1Aplica (i : Infracao) : Bool :=
  i.concessaoIndevida && i.situacoes.any (fun s => s ∈ [.art27, .art28, .art30, .art33])
def coimaN1 : Cents × Cents := (10000, 25000)

/-- Source: DL 126-A/2017 [corpo] art. 47 n.º 2 (vigor 2017-10-07). False declarations on situations of arts. 32
and 34: coima 250 € to 2 494 €. -/
def n2Aplica (i : Infracao) : Bool :=
  !i.omissao && i.situacoes.any (fun s => s ∈ [.art32, .art34])
def coimaN2 : Cents × Cents := (25000, 249400)

/-- Frame under the reading "n.º 1 is special": n.º 1 if it applies, else n.º 2. -/
def moldura (i : Infracao) : Option (Cents × Cents) :=
  if n1Aplica i then some coimaN1 else if n2Aplica i then some coimaN2 else none

/-- A false declaration about residence concerns both art. 27 n.º 1 b) and art. 32 n.º 1 d). -/
def falsaResidencia (indevida : Bool) : Infracao := ⟨[.art27, .art32], false, indevida⟩

theorem n47_sobreposicao : n1Aplica (falsaResidencia true) = true ∧ n2Aplica (falsaResidencia true) = true := by
  decide

/-- Finding that depends on the reading: with n.º 1 as the special rule (`moldura`), the declaration
that obtained an undue grant has the lighter frame. With both numbers in concurso it does not. -/
theorem n47_inversao :
    moldura (falsaResidencia true) = some coimaN1 ∧ moldura (falsaResidencia false) = some coimaN2 ∧
    coimaN1.2 ≤ coimaN2.1 ∧ coimaN1.2 < coimaN2.2 := by decide

/-! ## Art. 48 — conversion -/

inductive PrestacaoAnterior
  | subsidioMensalVitalicio
  | pensaoSocialInvalidez
  deriving DecidableEq, Repr

/-- Source: DL 126-A/2017 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Ex-officio conversion date (also for pending
applications, n.º 5): SMV from the art. 54 n.º 1 date, social / agricultural invalidity pension from 1 January 2018
(n.º 2), with the base reference value guaranteed. -/
def dataConversao : PrestacaoAnterior → Date
  | .subsidioMensalVitalicio => producaoEfeitos
  | .pensaoSocialInvalidez => ⟨2018, 1, 1⟩

/-- Source: DL 126-A/2017 [corpo] art. 48 n.º 3 (vigor 1900-01-01). Converted social invalidity pensioners: income
reassessed ex officio three years after conversion and yearly after that, unless a certificate shows ≥ 80 %. -/
def reavaliacaoRendimentosConversao (atribuicao hoje : Date) (incapacidadeCertificada : Option Rate) : Bool :=
  match incapacidadeCertificada with
  | some g => if pct80 ≤ g then false else decide (addYears atribuicao 3 ≤ hoje)
  | none => decide (addYears atribuicao 3 ≤ hoje)

/-- Source: DL 126-A/2017 [corpo] art. 48 n.º 4 (vigor 1900-01-01). For converted holders the complement needs a
≥ 60 % certified degree and the art. 11 income assessment. -/
def complementoConvertido (incapacidadeCertificada : Option Rate) (rendimentosAvaliados : Bool) : Bool :=
  rendimentosAvaliados && match incapacidadeCertificada with
    | some g => decide (pct60 ≤ g)
    | none => false

/-! ## Art. 52 — transitional rules -/

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 1 (vigor 2018-05-16). CGA (convergent scheme) SMV holders keep it
until 31 December 2023. -/
def fimSMVConvergente : Date := ⟨2023, 12, 31⟩

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 2 (vigor 2018-05-16). Conversion must be requested within six years of
the art. 54 n.º 1 date. -/
def prazoPedidoConversao : Date := addYears producaoEfeitos 6

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 3 (vigor 2018-05-16). The PSI is due from the month after approval of
the conversion. -/
def inicioPSIConvertida (deferimento : Date) : Date := inicioMesSeguinte deferimento

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 5 (vigor 2018-05-16). CSI may be requested by PSI holders until
30 September 2018 (n.º 6: kept until then); from 1 October 2018 (n.os 7, 8) holders without CSI may only request the
complement, and those with CSI may keep it if the complement would be lower. -/
def podeRequererCSI (hoje : Date) : Bool := decide (hoje ≤ ⟨2018, 9, 30⟩)

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 7 (vigor 2018-05-16). From 1 October 2018 a holder accumulating with
the CSI who requests the complement may keep the CSI if the complement is lower. -/
def podeManterCSI (hoje : Date) (titularCSI : Bool) (valorComplemento valorCSI : Cents) : Bool :=
  decide (⟨2018, 10, 1⟩ ≤ hoje) && titularCSI && decide (valorComplemento < valorCSI)

/-- Source: DL 126-A/2017 [corpo] art. 52 n.º 9 (vigor 2018-05-16). In the first semester of the PSI, applicants
with ≥ 80 % have precedence. -/
def precedencia (hoje : Date) (incapacidade : Rate) : Bool :=
  decide (hoje < addMonths producaoEfeitos 6) && decide (pct80 ≤ incapacidade)

theorem n52_prazo_antes_fim :
    prazoPedidoConversao = ⟨2023, 10, 1⟩ ∧ prazoPedidoConversao < fimSMVConvergente := by decide

end Law.Acts.DL_126_A_2017.P007
