import Law.Common

/-!
# Portaria 182/2018 (condições de trabalho dos trabalhadores administrativos não abrangidos por IRCT), part 7

## Articles formalized
Decreto: 3 (admission: minimum age 18 for caixa/cobrador/vigilante, SNQ preference and level IX placement,
qualification test for the técnico professions, employer exception, preference for workers with disability),
4 (access: change of category after three years, except técnico categories where the employer must weigh promotion
and justify a refusal), 5 (multiple professions: highest pay; substitution of 15+ consecutive days; right to the
higher profession after 90 consecutive / 120 interpolated days in 12 months if the impediment becomes definitive),
7 (40-hour week cap, one rest day besides the mandatory weekly rest), 10 (abono para falhas: 5 % of level IX),
11 (meal allowance € 6,15 per full day; part-time from five daily hours, pro rata; exclusion when meals are fully
provided or co-paid by at least € 6,15), 12 (diuturnidades: 3 % of level VII per three years, at most five, pro rata
for part-time, excluded for categories with automatic access, cease on change keeping the global pay),
13 (travel: board and lodging, overtime for travel and waiting, 28 % of the litre price per km, 25 % daily-pay
allowance for islands/abroad).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Pro rata amounts are floored to the cent (the text does not
  say how to round); the two fixed percentages (5 % of € 941, 3 % of € 960) are exact.
* Levels VII and IX of the anexo II table (outside the batch) are defined locally with their own Source line.
* Art. 3 n.º 4 «ensino secundário ... e formação específica na respetiva área ou seis anos de experiência
  profissional» is read as secondary education AND (training OR six years). The other grouping
  ((secondary ∧ training) ∨ six years) is also encoded; `tecnico_leituras_diferem` gives the case where they differ.
* Art. 4 n.º 1 «far-se-á» is read as automatic change; n.º 3 removes técnico categories from it (they get a duty to
  weigh promotion and justify a refusal instead).
* Art. 5 n.º 3 «Na situação referida no número anterior» is read as requiring the n.º 2 situation (a substitution of
  at least 15 consecutive days in a better-paid function) besides the 90/120-day counts.
* Art. 11 n.º 2: the pro rata is against the full-time weekly period (a parameter, at most 40 h by art. 7 n.º 1);
  the "usos da empresa" amount is an input and the more favourable one is taken.
* Art. 12 n.º 3/n.º 4: the number of diuturnidades is ⌊years/3⌋ capped at 5, counting from entry into the
  profession/category (counting from the last vencimento, n.º 4, gives the same count).
* Judgement facts (sufficient knowledge, equal conditions, "se for caso disso") are `Bool` inputs.

## Notes (not findings)
* Art. 3 n.º 3 places an SNQ-qualified assistente administrativo directly at level IX, skipping level X
  ("Assistente administrativo de 3.ª (até um ano)").
* Art. 11 n.º 4: the exclusion threshold is the full-time € 6,15 also for part-timers, whose own subsidy is lower;
  an employer co-payment of € 6,14 leaves the whole subsidy due (`refeicao_cliff_comparticipacao`).
* Art. 11 n.º 2: a part-timer working 4 h 59 min a day gets nothing, at 5 h the pro rata amount (`refeicao_cliff_5h`).
* Art. 4 n.º 1 and art. 12 n.º 3 do not overlap: a category with automatic access every three years never earns a
  diuturnidade (`diuturnidade_zero_se_acesso_automatico`).

## Findings
None.

## Left out
The definition of the professions (anexo I), the hourly-pay formula of art. 9 (not needed here), the documentary
proof of travel expenses (amounts are inputs), and the overtime rate for art. 13 n.º 3 b) (Código do Trabalho).
-/

namespace Law.Acts.Portaria_182_2018.P007

open Law

/-! ## Anexo II values used by the batch -/

/-- Source: Portaria 182/2018 [anexo2] art. Anexo II (vigor 2026-07-27). Minimum monthly pay, level VII: € 960,00. -/
def nivelVII : Cents := 96000

/-- Source: Portaria 182/2018 [anexo2] art. Anexo II (vigor 2026-07-27). Minimum monthly pay, level IX: € 941,00. -/
def nivelIX : Cents := 94100

/-! ## Art. 3 — admission -/

/-- Professions relevant to art. 3. -/
inductive Profissao where
  | caixa | cobrador | vigilante
  | assistenteAdministrativo
  | tecnicoAdministrativo | tecnicoApoioJuridico | tecnicoComputador | tecnicoContabilidade
  | tecnicoEstatistica | tecnicoRecursosHumanos | tecnicoSecretariado
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Minimum admission age: 18 for caixa,
cobrador and vigilante (other professions: the general rule, given as `idadeGeral`). -/
def idadeMinima (idadeGeral : Nat) : Profissao → Nat
  | .caixa | .cobrador | .vigilante => 18
  | _ => idadeGeral

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Professions where an SNQ diploma or
certificate is a preference factor. -/
def snqPreferencia : Profissao → Bool
  | .assistenteAdministrativo | .tecnicoAdministrativo | .tecnicoContabilidade | .tecnicoSecretariado => true
  | _ => false

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Admission level of an assistente
administrativo: level 9 (IX) if SNQ-qualified, otherwise as the employer's grading (`nivelSemSNQ`). -/
def nivelAdmissaoAssistente (temSNQ : Bool) (nivelSemSNQ : Nat) : Nat :=
  if temSNQ then 9 else nivelSemSNQ

/-- Professions covered by art. 3 n.º 4. -/
def profissaoTecnicaN4 : Profissao → Bool
  | .tecnicoAdministrativo | .tecnicoApoioJuridico | .tecnicoComputador | .tecnicoContabilidade
  | .tecnicoEstatistica | .tecnicoRecursosHumanos | .tecnicoSecretariado => true
  | _ => false

/-- Candidate qualifications for art. 3 n.º 4/5. -/
structure Candidato where
  secundario : Bool          -- 12.º ano or equivalent
  formacaoEspecifica : Bool  -- specific training in the area
  anosExperiencia : Nat
  exerceFuncoes : Bool       -- currently performs the corresponding functions (n.º 5)
  conhecimentosSuficientes : Bool  -- judgement (n.º 5)
  deriving Repr

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Qualification test, adopted reading:
secondary education AND (specific training OR six years of experience). -/
def qualificadoTecnico (c : Candidato) : Bool :=
  c.secundario && (c.formacaoEspecifica || decide (6 ≤ c.anosExperiencia))

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Alternative grouping:
(secondary AND training) OR six years of experience. -/
def qualificadoTecnicoAlt (c : Candidato) : Bool :=
  (c.secundario && c.formacaoEspecifica) || decide (6 ≤ c.anosExperiencia)

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 3 n.º 5 (vigor 1900-01-01).
May the candidate be integrated in a n.º 4 profession: qualified, or (n.º 5) already performing the functions with
sufficient knowledge. Other professions are not restricted by these numbers. -/
def podeIntegrar (p : Profissao) (c : Candidato) : Bool :=
  !profissaoTecnicaN4 p || qualificadoTecnico c || (c.exerceFuncoes && c.conhecimentosSuficientes)

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Admissibility by age. -/
def admissivelIdade (idadeGeral : Nat) (p : Profissao) (idade : Nat) : Bool :=
  decide (idadeMinima idadeGeral p ≤ idade)

/-- Source: Portaria 182/2018 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Preference of a worker with disability or
chronic illness: only if they meet the admission criteria, can perform the profession and are in equal conditions. -/
def preferenciaDeficiencia (deficienciaOuDoencaCronica podeDesempenhar cumpreCriterios igualdadeCondicoes : Bool) : Bool :=
  deficienciaOuDoencaCronica && podeDesempenhar && cumpreCriterios && igualdadeCondicoes

theorem tecnico_leituras_diferem :
    let c : Candidato := ⟨false, false, 6, false, false⟩
    qualificadoTecnico c = false ∧ qualificadoTecnicoAlt c = true := by decide

/-- The adopted reading is the stricter one. -/
theorem tecnico_adotada_implica_alt (c : Candidato) :
    qualificadoTecnico c = true → qualificadoTecnicoAlt c = true := by
  cases c with
  | mk s f a e k => cases s <;> cases f <;> simp [qualificadoTecnico, qualificadoTecnicoAlt]

/-! ## Art. 4 — access to the next category -/

/-- Outcome of art. 4 for a worker in a multi-category profession. -/
inductive Acesso where
  | promocaoAutomatica
  | ponderacaoObrigatoria   -- employer must weigh promotion and justify a refusal (n.º 3)
  | nenhum
  deriving DecidableEq, Repr

/-- Source: Portaria 182/2018 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 4 n.º 3 (vigor 1900-01-01).
Access after three years in the category: automatic for non-técnico categories with a higher category; for técnico
categories the employer must weigh promotion. -/
def acesso (temCategoriaSuperior categoriaTecnico : Bool) (anosNaCategoria : Nat) : Acesso :=
  if temCategoriaSuperior && decide (3 ≤ anosNaCategoria) then
    if categoriaTecnico then .ponderacaoObrigatoria else .promocaoAutomatica
  else .nenhum

/-- Source: Portaria 182/2018 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 4 n.º 2 (vigor 1900-01-01).
A técnico not promoted after three years is owed a justification "se for caso disso" (judgement input); the factors
of n.º 2 (competence, education, training, seniority) feed that judgement. -/
def deveJustificarNaoPromocao (categoriaTecnico promovido seForCasoDisso : Bool) (anosNaCategoria : Nat) : Bool :=
  categoriaTecnico && decide (3 ≤ anosNaCategoria) && !promovido && seForCasoDisso

/-! ## Art. 5 — several professions and substitution -/

/-- Source: Portaria 182/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Pay of a worker performing several
professions: the highest of their pays. -/
def retribuicaoDiversas (base : Cents) (outras : List Cents) : Cents :=
  outras.foldl max base

/-- Source: Portaria 182/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Pay during a substitution: the higher pay
of the substituted function if the substitution lasts 15 or more consecutive days, until the absent worker returns. -/
def retribuicaoSubstituicao (propria funcaoSubstituida : Cents) (diasConsecutivos : Nat) (ausenteRegressou : Bool) :
    Cents :=
  if decide (15 ≤ diasConsecutivos) && decide (propria < funcaoSubstituida) && !ausenteRegressou
  then funcaoSubstituida else propria

/-- Source: Portaria 182/2018 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Right to enter the higher profession or
category: n.º 2 situation, 90 consecutive or 120 interpolated days within 12 months, and definitive impediment. -/
def direitoIngresso (propria funcaoSubstituida : Cents) (maiorPeriodoConsecutivo diasInterpolados12m : Nat)
    (impedimentoDefinitivo : Bool) : Bool :=
  decide (15 ≤ maiorPeriodoConsecutivo) && decide (propria < funcaoSubstituida) &&
  (decide (90 ≤ maiorPeriodoConsecutivo) || decide (120 ≤ diasInterpolados12m)) && impedimentoDefinitivo

/-- Source: Portaria 182/2018 [decreto] art. 5 n.º 4 (vigor 1900-01-01). A worker who entered the higher profession
under n.º 3 may still regularly perform functions of the former profession. -/
def podeExercerAnterior (ingressouNos3 : Bool) : Bool := ingressouNos3

theorem diversas_ge_base (b : Cents) (l : List Cents) : b ≤ retribuicaoDiversas b l := by
  unfold retribuicaoDiversas
  induction l generalizing b with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl]
    exact Int.le_trans (Int.le_max_left b x) (ih (max b x))

/-- Substitution never lowers pay. -/
theorem substituicao_nao_reduz (p f : Cents) (d : Nat) (r : Bool) : p ≤ retribuicaoSubstituicao p f d r := by
  unfold retribuicaoSubstituicao
  split
  · rename_i h; simp at h; unfold Cents at *; omega
  · exact Int.le_refl p

/-! ## Art. 7 — working time -/

/-- Source: Portaria 182/2018 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Normal weekly period at most 40 hours. -/
def horarioSemanalValido (horas : Nat) : Bool := decide (horas ≤ 40)

/-- Source: Portaria 182/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Weekly rest: the mandatory day plus one
more day (continuous or not), so at least 2 rest days a week. -/
def descansoSemanalValido (diasDescanso : Nat) : Bool := decide (2 ≤ diasDescanso)

/-! ## Art. 10 — abono para falhas -/

/-- Source: Portaria 182/2018 [decreto] art. 10 (vigor 1900-01-01). Monthly cash-shortage allowance: 5 % of level IX
for workers handling payments and/or receipts. -/
def abonoFalhas (funcoesPagamentoRecebimento : Bool) : Cents :=
  if funcoesPagamentoRecebimento then nivelIX * 5000 / 100000 else 0

/-- € 47,05, exact. -/
theorem abonoFalhas_valor : abonoFalhas true = 4705 ∧ nivelIX * 5000 % 100000 = 0 := by decide

/-! ## Art. 11 — meal allowance -/

/-- Source: Portaria 182/2018 [decreto] art. 11 n.º 1 (vigor 2026-07-27). Meal allowance per full working day: € 6,15. -/
def subsidioRefeicao : Cents := 615

/-- Source: Portaria 182/2018 [decreto] art. 11 n.º 4 (vigor 2026-07-27). The allowance is not due when the employer
fully provides meals or co-pays at least the n.º 1 amount. -/
def excluidoPorRefeicaoEmpregador (forneceIntegralmente : Bool) (comparticipacao : Cents) : Bool :=
  forneceIntegralmente || decide (subsidioRefeicao ≤ comparticipacao)

/-- Source: Portaria 182/2018 [decreto] art. 11 n.º 1 (vigor 2026-07-27). Source: Portaria 182/2018 [decreto] art. 11 n.º 2 (vigor 2026-07-27).
Daily meal allowance in cents. Full-time: € 6,15 per full day. Part-time (weekly `horasSemana` below
`horasTempoCompleto`): only if daily work ≥ 5 h (`minutosDia` ≥ 300), the more favourable of € 6,15 and the
company-usage amount, pro rata to the weekly period (floored). Excluded under n.º 4. -/
def refeicaoDiaria (tempoParcial diaCompleto : Bool) (minutosDia horasSemana horasTempoCompleto : Nat)
    (usosEmpresa : Cents) (forneceIntegralmente : Bool) (comparticipacao : Cents) : Cents :=
  if excluidoPorRefeicaoEmpregador forneceIntegralmente comparticipacao then 0
  else if !tempoParcial then (if diaCompleto then subsidioRefeicao else 0)
  else if minutosDia < 300 || horasTempoCompleto = 0 then 0
  else max subsidioRefeicao usosEmpresa * (horasSemana : Int) / (horasTempoCompleto : Int)

/-- Source: Portaria 182/2018 [decreto] art. 11 n.º 3 (vigor 2026-07-27). The meal allowance is excluded from the
base of the holiday and Christmas subsidies. -/
def baseSubsidiosFeriasNatal (retribuicaoBase _subsidioRefeicaoMensal : Cents) : Cents := retribuicaoBase

theorem refeicao_cliff_5h :
    refeicaoDiaria true false 299 25 40 0 false 0 = 0 ∧
    refeicaoDiaria true false 300 25 40 0 false 0 = 384 := by decide

theorem refeicao_cliff_comparticipacao :
    refeicaoDiaria false true 480 40 40 0 false 614 = 615 ∧
    refeicaoDiaria false true 480 40 40 0 false 615 = 0 := by decide

/-- A part-timer never gets more than the full-time amount, absent a more favourable company usage. -/
theorem refeicao_parcial_le (m h H : Nat) (c : Cents) (f : Bool) (hH : h ≤ H) :
    refeicaoDiaria true false m h H 0 f c ≤ subsidioRefeicao := by
  unfold refeicaoDiaria
  simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  split
  · decide
  · split
    · decide
    · rename_i h2
      have hH0 : (H : Int) ≠ 0 := by simp at h2; omega
      have : max subsidioRefeicao (0 : Cents) = 615 := by decide
      rw [this]
      have hpos : (0 : Int) < H := by omega
      apply Int.ediv_le_of_le_mul hpos
      show 615 * (h : Int) ≤ 615 * H
      omega

/-! ## Art. 12 — diuturnidades -/

/-- Source: Portaria 182/2018 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 12 n.º 4 (vigor 1900-01-01).
Number of diuturnidades: one per three years in the same profession/category, at most five; none for a category with
automatic access to a higher one. -/
def numDiuturnidades (acessoAutomatico : Bool) (anosNaProfissao : Nat) : Nat :=
  if acessoAutomatico then 0 else min 5 (anosNaProfissao / 3)

/-- Source: Portaria 182/2018 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 12 n.º 2 (vigor 1900-01-01).
Value of one diuturnidade: 3 % of level VII, pro rata to the weekly period for part-time (floored). -/
def valorDiuturnidade (horasSemana horasTempoCompleto : Nat) : Cents :=
  if horasTempoCompleto = 0 then 0
  else nivelVII * 3000 * (min horasSemana horasTempoCompleto : Int) / (100000 * (horasTempoCompleto : Int))

/-- Source: Portaria 182/2018 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Monthly pay: diuturnidades are added to the
actual pay. -/
def retribuicaoComDiuturnidades (efetiva : Cents) (acessoAutomatico : Bool) (anos horasSemana horasTempoCompleto : Nat) :
    Cents :=
  efetiva + (numDiuturnidades acessoAutomatico anos : Int) * valorDiuturnidade horasSemana horasTempoCompleto

/-- Source: Portaria 182/2018 [decreto] art. 12 n.º 6 (vigor 1900-01-01). On change of profession/category the
diuturnidades cease, but the worker keeps the previous global pay. -/
def retribuicaoAposMudanca (novaBase globalAnterior : Cents) : Cents := max novaBase globalAnterior

theorem diuturnidade_valor : valorDiuturnidade 40 40 = 2880 := by decide

theorem diuturnidades_teto (a : Bool) (n : Nat) : numDiuturnidades a n ≤ 5 := by
  unfold numDiuturnidades; split <;> omega

/-- Maximum total: five diuturnidades of € 28,80, i.e. € 144,00 (full time). -/
theorem diuturnidades_max (n : Nat) (h : 15 ≤ n) :
    retribuicaoComDiuturnidades 0 false n 40 40 = 14400 := by
  have : numDiuturnidades false n = 5 := by unfold numDiuturnidades; simp; omega
  simp [retribuicaoComDiuturnidades, this, diuturnidade_valor]

/-- Art. 4 n.º 1 and art. 12 n.º 3 do not overlap: a category with automatic access never earns a diuturnidade. -/
theorem diuturnidade_zero_se_acesso_automatico (n : Nat) (h : 3 ≤ n) :
    acesso true false n = .promocaoAutomatica ∧ numDiuturnidades true n = 0 := by
  simp [acesso, numDiuturnidades, h]

theorem mudanca_nao_reduz (n g : Cents) : g ≤ retribuicaoAposMudanca n g := Int.le_max_right n g

/-! ## Art. 13 — travel -/

/-- Source: Portaria 182/2018 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Source: Portaria 182/2018 [decreto] art. 13 n.º 2 (vigor 1900-01-01).
A trip is "deslocação em serviço" when work is done outside the workplace (the usual establishment, or the seat or
branch the worker is assigned to if the workplace is not fixed). -/
def deslocacaoEmServico (localFixo noEstabelecimentoHabitual naSedeOuDelegacao : Bool) : Bool :=
  if localFixo then !noEstabelecimentoHabitual else !naSedeOuDelegacao

/-- Source: Portaria 182/2018 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Own-car allowance: 28 % of the price of a
litre of the cheapest fuel used, per km, when authorised to use the own car for lack of an employer vehicle (floored). -/
def subsidioViaturaPropria (autorizado semViaturaEmpregador : Bool) (precoLitro : Cents) (km : Nat) : Cents :=
  if autorizado && semViaturaEmpregador then precoLitro * 28000 * (km : Int) / 100000 else 0

/-- Source: Portaria 182/2018 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Amounts due on a domestic trip: documented
board and lodging if the worker cannot sleep at home, overtime for work/travel/waiting outside working hours (valued
by `valorHorasSuplementares`), and transport or the own-car allowance. -/
def deslocacaoContinente (naoPodePernoitar : Bool) (despesasAlimAlojComprovadas valorHorasSuplementares
    transporte : Cents) (autorizado semViatura : Bool) (precoLitro : Cents) (km : Nat) : Cents :=
  (if naoPodePernoitar then despesasAlimAlojComprovadas else 0) + valorHorasSuplementares +
  (if autorizado && semViatura then subsidioViaturaPropria autorizado semViatura precoLitro km else transporte)

/-- Source: Portaria 182/2018 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Trips between the mainland and the
autonomous regions or abroad: daily allowance of 25 % of the daily pay, plus documented transport, lodging and food. -/
def deslocacaoIlhasEstrangeiro (retribuicaoDiaria : Cents) (dias : Nat) (despesasComprovadas : Cents) : Cents :=
  retribuicaoDiaria * 25000 * (dias : Int) / 100000 + despesasComprovadas

example : subsidioViaturaPropria true true 170 100 = 4760 := by decide

end Law.Acts.Portaria_182_2018.P007
