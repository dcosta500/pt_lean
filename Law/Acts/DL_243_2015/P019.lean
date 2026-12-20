import Law.Common

/-!
# DL 243/2015 (Estatuto profissional do pessoal com funções policiais da PSP): arts. 12 to 59 (batch 019)

## Articles formalized
12 (residence within 50 km), 22 (transport), 24 (uniform allowance), 25 (weapons), 32 (annual leave), 33 (leave in the
year of entry), 34 (leave map), 35 (scheduling), 36 (accumulation), 37 (change for imperative service need), 38 (change
for impediment), 40 (types and effects of absences), 41 (absences charged to leave), 42 (notice of absence), 43 (proof),
44 (effects of justified absences, sick pay), 47 (short unpaid leave), 48 (long unpaid leave), 51 and 52 (leave for
international organisations), 54 (leave for exceptional merit), 55 (installation leave), 57 (36-hour week), 59 (shifts).

## Modelling choices and readings
* Facts left to judgment (service prejudice, grounded despacho, imperative need, "motivo atendível", ...) are `Bool` inputs.
* Dates are `Law.Date`, compared through `Date.key`; day counts and working-day counts are `Nat` inputs.
* Art. 12: a residence on another island (autonomous regions) is read as needing authorization even within 50 km, since
  n.º 3 authorizes it "independentemente da distância".
* Art. 22 n.º 2: "até à distância de 50 km" is read all-or-nothing (a longer home-to-work trip is not free at all).
* Art. 33: "meses completos" are counted from the day of entry; an entry on the 1st of a month completes that month.
* Art. 35 n.º 3: "não podendo um dos períodos ser inferior a 11 dias úteis consecutivos" is read as "at least one
  period of 11 or more" (the usual reading); the literal alternative, every period >= 11, is not modelled.
* Arts. 36 n.º 3 and 37 n.º 2 say "11 dias", art. 35 n.º 3 "11 dias úteis consecutivos": the number is the same, the unit
  is taken from art. 35.
* Art. 44 n.º 2 b): day k of a sick spell loses 100 % (k <= 3), 10 % (4..30) or nothing (the text says nothing after
  day 30). iii)/iv) are modelled as a counter that resets on return to work only if the spell since the last reset
  contained three successive days of absence. N.º 3 ("descontam ... quando ultrapassem 30 dias") has two readings
  (all days, or only the excess): `Leitura44`.
* Art. 48 n.º 8: "período de duração máxima" is read as the five years of n.º 1.
* Art. 59 n.º 5: the reservation "sem prejuízo do disposto no artigo 150.º" is not modelled (art. 150.º not read).

## Findings
* `ingresso_1_janeiro_24_dias`, `ingresso_1_janeiro_excede_ate_20_anos`,
  `ingresso_noutro_dia_max_22` (depends on the reading): art. 33 n.º 1 gives 2 days per complete
  month and states no cap. If it is a special rule without one, a police officer who enters on 1
  January has 24 working days, more than the 22 (+1 per 10 years) of art. 32 for anyone with under
  20 years of service. If the 22 days of art. 32 n.º 2 are the limit of the year, which art. 33 only
  reduces in proportion, he has 22. Every other entry date gives at most 22.

## Observations (not findings)
* `ingresso_1_julho_sem_janela`: with "antes de decorrido o prazo" read strictly, an entry on 1 July completes six
  months exactly on 31 December, so n.º 3 of art. 33 does not apply and the days can only be taken from 1 January,
  after the deadline of art. 32 n.º 5. Every other entry date has a window (`ingresso_janela_existe`). A reader who
  treats "terminar antes de decorrido" as non-strict closes the gap.
* `transporte_gratuito_se_residencia_sem_autorizacao`, `autorizado_longe_nao_tem_transporte_gratuito`: arts. 12 and 22
  share the 50 km line, so an officer authorized to live farther away has no free commute (consistent with "nem
  acréscimo de encargos orçamentais").
* `aposentado_alcool_nao_suspenso`: for retired officers n.º 8 of art. 25 suspends only on a) to c) of n.º 3 (or a
  missing certificate); indications of alcohol or drugs (e) do not suspend.
* `teto_anual_vincula`: 2 absences per month reach the 13-day cap of art. 41 in the seventh month.
* `substituicao_max_dois_dias`: with 22 days, art. 41 n.º 4 lets at most 2 be swapped for absences.
* `antiguidade_salto`: under the "all days" reading of art. 44 n.º 3, the 31st sick day discounts 31 days at once.
* `perda_espaco_maxima`: a single sick spell costs at most 5,7 days' pay (art. 44 n.º 2 b)).
* `isolados_nao_reiniciam`, `tres_seguidos_reiniciam`: isolated sick days never restart the 3-day count.
* `longa_sempre_abre_vaga`, `um_ano_exato_sem_condicoes`: art. 48 n.º 10 ("igual ou superior a um ano") always applies,
  n.º 9 ("superior a um ano") never applies to a leave of exactly one year.
* `regresso_antecipado_so_apos_um_ano`: art. 52 n.º 4 limits the early return of art. 48 n.º 6 to after one year,
  which is also the minimum length of the leave.
* `escala_quatro_dias_sem_regime`, `um_periodo_sem_regime`: art. 59 n.ºs 2 and 3 leave shifts on fewer than five weekdays
  or in a single daily period unclassified.
* `minimo_oito_dias_vincula`: the floor of 8 working days of art. 51 n.º 6.
* Art. 40 n.º 4 a) gives illness (d) the effects of the Código do Trabalho, while art. 44 n.º 2 sets its own pay rule;
  art. 44 ("sem prejuízo do disposto em lei especial") is treated as the specific rule. Art. 44 n.º 4 ("sempre") yields to
  n.º 6 (disability), which excludes "os números anteriores".

## Left out
Duties without a decidable condition (art. 12 n.ºs 1 and 4, art. 57 n.º 5), procedures of medical checks (art. 38
n.ºs 4 to 6, art. 43 n.ºs 2, 3, 5, 7), the content of portarias and despachos (uniform, transport, training,
time credit).
-/

namespace Law.Acts.DL_243_2015.P019

open Law

/-- `a` is on or before `b`. -/
def ate (a b : Date) : Bool := decide (a.key ≤ b.key)

/-! ## Art. 12: residence -/

/-- Source: DL 243/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Maximum distance (km) between habitual residence and the place of service. -/
def limiteResidenciaKm : Nat := 50

structure Residencia where
  distanciaKm : Nat
  regiaoAutonoma : Bool
  ilhaDiferente : Bool

/-- Source: DL 243/2015 [decreto] art. 12 n.ºs 2 e 3 (vigor 1900-01-01). Residence needs authorization: farther than 50 km, or on another island in an autonomous region. -/
def precisaAutorizacao (r : Residencia) : Bool :=
  decide (limiteResidenciaKm < r.distanciaKm) || (r.regiaoAutonoma && r.ilhaDiferente)

structure Autorizacao12 where
  despachoFundamentadoDN : Bool
  circunstanciasPermitem : Bool
  semPrejuizoDisponibilidade : Bool
  semAcrescimoEncargos : Bool

/-- Source: DL 243/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Authorization by the national director needs all four conditions. -/
def autorizacaoValida (a : Autorizacao12) : Bool :=
  a.despachoFundamentadoDN && a.circunstanciasPermitem && a.semPrejuizoDisponibilidade && a.semAcrescimoEncargos

/-- Source: DL 243/2015 [decreto] art. 12 n.ºs 2 e 3 (vigor 1900-01-01). The residence complies with the statute. -/
def residenciaConforme (r : Residencia) (a : Autorizacao12) : Bool :=
  !precisaAutorizacao r || autorizacaoValida a

/-! ## Art. 22: transport -/

inductive Deslocacao
  | dentroCircunscricao
  | residenciaServico (km : Nat)
  | outra

/-- Source: DL 243/2015 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Free access to public transport: identified and on duty. -/
def livreAcesso (identificado emMissao : Bool) : Bool := identificado && emMissao

/-- Source: DL 243/2015 [decreto] art. 22 n.ºs 2 e 3 (vigor 1900-01-01). Free use (paid by the PSP) inside the area, and home to work up to 50 km. -/
def transporteGratuito : Deslocacao → Bool
  | .dentroCircunscricao => true
  | .residenciaServico km => decide (km ≤ 50)
  | .outra => false

theorem transporte_gratuito_se_residencia_sem_autorizacao (r : Residencia) (h : precisaAutorizacao r = false) :
    transporteGratuito (.residenciaServico r.distanciaKm) = true := by
  simp [precisaAutorizacao, limiteResidenciaKm] at h
  simp [transporteGratuito]; omega

theorem autorizado_longe_nao_tem_transporte_gratuito (km : Nat) (h : limiteResidenciaKm < km) :
    transporteGratuito (.residenciaServico km) = false := by
  simp [limiteResidenciaKm] at h; simp [transporteGratuito]; omega

/-! ## Art. 24: uniforms -/

/-- Source: DL 243/2015 [decreto] art. 24 n.ºs 2 e 3 (vigor 1900-01-01). Annual uniform allowance of 600 euros, for officers in active service, once two years have passed since entry. -/
def comparticipacaoFardamento (ingresso hoje : Date) (efetividade : Bool) : Cents :=
  if efetividade && ate ⟨ingresso.y + 2, ingresso.m, ingresso.d⟩ hoje then 60000 else 0

/-! ## Art. 25: weapons -/

structure Motivos25 where
  interdicaoOuDesarmamento : Bool   -- a)
  suspensaoFuncoes : Bool           -- b)
  riscoSegurancaPropria : Bool      -- b) exception
  motivoSaude : Bool                -- c)
  semCertificacao : Bool            -- d)
  indiciosAlcoolDrogas : Bool       -- e)

/-- Source: DL 243/2015 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Grounds for suspending the right of an officer in service. -/
def motivoSuspensao (m : Motivos25) : Bool :=
  m.interdicaoOuDesarmamento || (m.suspensaoFuncoes && !m.riscoSegurancaPropria) || m.motivoSaude ||
    m.semCertificacao || m.indiciosAlcoolDrogas

inductive SituacaoPolicia | ativo | preAposentacao | aposentacao | expulso | licencaLongaDuracao
  deriving DecidableEq

inductive RegimeArma | semLicenca | suspenso | regimeGeral
  deriving DecidableEq

/-- Source: DL 243/2015 [decreto] art. 25 n.ºs 3, 6, 7, 8 e 10 (vigor 1900-01-01). Which weapons regime applies. In service, suspension takes a despacho of the national director; for the retired it is automatic on a) to c) or a missing certificate. -/
def regimeArma (s : SituacaoPolicia) (m : Motivos25) (despachoDN atestadoEmDia : Bool) : RegimeArma :=
  match s with
  | .ativo | .preAposentacao => if motivoSuspensao m && despachoDN then .suspenso else .semLicenca
  | .aposentacao =>
      if m.interdicaoOuDesarmamento || (m.suspensaoFuncoes && !m.riscoSegurancaPropria) || m.motivoSaude ||
        !atestadoEmDia then .suspenso else .semLicenca
  | .expulso | .licencaLongaDuracao => .regimeGeral

/-- Source: DL 243/2015 [decreto] art. 25 n.ºs 7 e 9 (vigor 1900-01-01). The retired officer's certificate is due five years after the change of situation (or acquisition of the weapon), and every five years. -/
def proximoAtestado (inicio : Date) (k : Nat) : Date := ⟨inicio.y + 5 * (k + 1), inicio.m, inicio.d⟩

theorem aposentado_alcool_nao_suspenso :
    regimeArma .aposentacao ⟨false, false, false, false, true, true⟩ true true = .semLicenca ∧
    regimeArma .ativo ⟨false, false, false, false, false, true⟩ true true = .suspenso := by decide

/-! ## Art. 32 and 33: annual leave -/

/-- Source: DL 243/2015 [decreto] art. 32 n.ºs 2, 3 e 4 (vigor 1900-01-01). Annual leave: 22 working days, plus one per 10 years of effective service, plus any performance reward. -/
def feriasAnuais (anosServico recompensa : Nat) : Nat := 22 + anosServico / 10 + recompensa

/-- Source: DL 243/2015 [decreto] art. 32 n.º 8 (vigor 1900-01-01). Working day for leave: Monday to Friday (`weekday < 5`), not a holiday; leave cannot start on a rest day. -/
def diaUtilFerias (d : Date) (feriado : Bool) : Bool := decide (d.weekday < 5) && !feriado

/-- Source: DL 243/2015 [decreto] art. 32 n.º 8 (vigor 1900-01-01). Leave may not start on the officer's rest day. -/
def inicioFeriasValido (diaDescanso : Bool) : Bool := !diaDescanso

/-- Source: DL 243/2015 [decreto] art. 32 n.ºs 1 e 5 (vigor 1900-01-01). Leave vests on 1 January and is taken by 31 December of that year (save cases of the decree-law). -/
def prazoGozoNormal (ano : Nat) : Date := ⟨ano, 12, 31⟩

/-- Source: DL 243/2015 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Complete months of service from the entry date to 31 December. -/
def mesesCompletosAte31Dez (i : Date) : Nat := if i.d ≤ 1 then 13 - i.m else 12 - i.m

/-- Source: DL 243/2015 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Year of entry: 2 working days per complete month, with no cap. -/
def feriasAnoIngresso (i : Date) : Nat := 2 * mesesCompletosAte31Dez i

/-- Source: DL 243/2015 [decreto] art. 33 n.º 2 (vigor 1900-01-01). First day the leave of the year of entry can be taken: after six complete months. -/
def primeiroDiaGozoIngresso (i : Date) : Date :=
  if i.m + 6 ≤ 12 then ⟨i.y, i.m + 6, i.d⟩ else ⟨i.y + 1, i.m - 6, i.d⟩

/-- Source: DL 243/2015 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Deadline: 31 December of the next year if the year ends before six complete months, else the normal deadline. -/
def prazoGozoIngresso (i : Date) : Date :=
  if mesesCompletosAte31Dez i < 6 then ⟨i.y + 1, 12, 31⟩ else prazoGozoNormal i.y

theorem ingresso_1_janeiro_24_dias (y : Nat) : feriasAnoIngresso ⟨y, 1, 1⟩ = 24 := rfl

theorem ingresso_1_janeiro_excede_ate_20_anos (y anos : Nat) (h : anos < 20) :
    feriasAnuais anos 0 < feriasAnoIngresso ⟨y, 1, 1⟩ := by
  rw [ingresso_1_janeiro_24_dias]; simp [feriasAnuais]; omega

theorem ingresso_noutro_dia_max_22 (i : Date) (hm : 1 ≤ i.m) (h : ¬ (i.m = 1 ∧ i.d ≤ 1)) :
    feriasAnoIngresso i ≤ 22 := by
  simp only [feriasAnoIngresso, mesesCompletosAte31Dez]; split <;> omega

theorem ingresso_1_julho_sem_janela (y : Nat) :
    ate (primeiroDiaGozoIngresso ⟨y, 7, 1⟩) (prazoGozoIngresso ⟨y, 7, 1⟩) = false := by
  simp [ate, primeiroDiaGozoIngresso, prazoGozoIngresso, mesesCompletosAte31Dez, prazoGozoNormal, Date.key]; omega

theorem ingresso_janela_existe (i : Date) (hm : 1 ≤ i.m ∧ i.m ≤ 12) (hd : 1 ≤ i.d ∧ i.d ≤ 31)
    (h : ¬ (i.m = 7 ∧ i.d = 1)) :
    ate (primeiroDiaGozoIngresso i) (prazoGozoIngresso i) = true := by
  simp only [ate, primeiroDiaGozoIngresso, prazoGozoIngresso, mesesCompletosAte31Dez, prazoGozoNormal, Date.key,
    decide_eq_true_eq]
  split <;> split <;> split <;> simp <;> omega

/-! ## Art. 34 to 37: leave map, scheduling, accumulation, change -/

/-- Source: DL 243/2015 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Officers state their leave by 31 March; the map is approved by 15 April. -/
def prazosMapa (ano : Nat) : Date × Date := (⟨ano, 3, 31⟩, ⟨ano, 4, 15⟩)

inductive MotivoAlteracao | acordo | casoPrevistoNoDL | conveniencia36 | imperiosa37 | unilateral
  deriving DecidableEq

/-- Source: DL 243/2015 [decreto] art. 34 n.º 2 (vigor 1900-01-01). After 15 April the map changes only by agreement, in cases of the decree-law, or under arts. 36 and 37. -/
def alteracaoMapaPermitida (ano : Nat) (data : Date) (m : MotivoAlteracao) : Bool :=
  ate data (prazosMapa ano).2 || m != .unilateral

/-- Source: DL 243/2015 [decreto] art. 35 n.º 3 (vigor 1900-01-01). A split of the leave (lengths in consecutive working days) is valid when it uses the entitlement and one period has at least 11 days. -/
def divisaoValida (direito : Nat) (periodos : List Nat) : Bool :=
  periodos.foldl (· + ·) 0 == direito && periodos.any (fun p => decide (11 ≤ p))

/-- Source: DL 243/2015 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Without agreement the 11-day period is fixed by the head of service between 1 May and 31 October. -/
def periodoFixadoValido (ano : Nat) (inicio fim : Date) : Bool :=
  ate ⟨ano, 5, 1⟩ inicio && ate inicio fim && ate fim ⟨ano, 10, 31⟩

/-- Source: DL 243/2015 [decreto] art. 36 n.ºs 1 e 2 (vigor 1900-01-01). Leave carried over (service convenience or agreement) is taken by 31 December of the next year. -/
def prazoAcumulacao (ano : Nat) : Date := ⟨ano + 1, 12, 31⟩

/-- Source: DL 243/2015 [decreto] art. 36 n.ºs 3 e 4 (vigor 1900-01-01). Carry-over for service convenience must be grounded and, without agreement, leave 11 days in the year itself. -/
def acumulacaoConvenienciaValida (fundamentada acordo : Bool) (direito gozadosNoAno : Nat) : Bool :=
  fundamentada && (acordo || decide (min 11 direito ≤ gozadosNoAno))

/-- Source: DL 243/2015 [decreto] art. 37 n.ºs 1 e 2 (vigor 1900-01-01). Change or interruption of marked leave: grounded despacho of the national director, imperative need, and 11 consecutive days still possible. -/
def alteracaoImperiosaValida (despachoDN exigenciaImperiosa : Bool) (maiorPeriodoSeguido : Nat) : Bool :=
  despachoDN && exigenciaImperiosa && decide (11 ≤ maiorPeriodoSeguido)

/-- Source: DL 243/2015 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Reimbursement of the expenses proved, when leave was changed or interrupted for imperative need. -/
def reembolso37 (alterada : Bool) (despesasComprovadas : Cents) : Cents := if alterada then despesasComprovadas else 0

/-! ## Art. 38: impediment during leave -/

/-- Source: DL 243/2015 [decreto] art. 38 n.ºs 1, 2 e 7 (vigor 1900-01-01). Days of leave to reschedule after an impediment: the impeded days, if the superior was told at once and the check was not opposed without good reason; otherwise they count as leave. -/
def diasAReagendar (diasImpedidos : Nat) (informadoDeImediato oposicaoSemMotivo : Bool) : Nat :=
  if informadoDeImediato && !oposicaoSemMotivo then diasImpedidos else 0

/-- Source: DL 243/2015 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Leave lost to impediment may be taken until 31 December of the next year, with the allowance. -/
def prazoGozoImpedimento (ano : Nat) : Date := ⟨ano + 1, 12, 31⟩

/-! ## Art. 40: absences -/

inductive Falta
  | casamento | falecimento | provasEnsino | impossibilidade | assistenciaFamilia | educacaoMenor
  | sindical | candidatoEleicoes | tratamentoAmbulatorio | isolamentoProfilatico | doacaoSangue
  | procedimentoConcursal | contaFerias | creditoHorario | outraPorLei | naoPrevista
  deriving DecidableEq

/-- Source: DL 243/2015 [decreto] art. 40 n.ºs 2 e 5 (vigor 1900-01-01). Justified absences are those of a) to o) of n.º 2; others are unjustified. -/
def justificada : Falta → Bool
  | .naoPrevista => false
  | _ => true

/-- Source: DL 243/2015 [decreto] art. 40 n.º 2 a) e f) (vigor 1900-01-01). Marriage: 15 consecutive days; school visit: up to 4 hours per quarter per minor. -/
def limitesFalta40 (menores : Nat) : Nat × Nat := (15, 4 * menores)

inductive EfeitoFalta | codigoTrabalho | semPerdaRemuneracao | regimeFuncaoPublica | injustificada
  deriving DecidableEq

/-- Source: DL 243/2015 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Effects: a)-h), o) as in the Código do Trabalho; i)-l), n) without loss of pay; m) as for other public workers. -/
def efeitoFalta : Falta → EfeitoFalta
  | .casamento | .falecimento | .provasEnsino | .impossibilidade | .assistenciaFamilia | .educacaoMenor
  | .sindical | .candidatoEleicoes | .outraPorLei => .codigoTrabalho
  | .tratamentoAmbulatorio | .isolamentoProfilatico | .doacaoSangue | .procedimentoConcursal
  | .creditoHorario => .semPerdaRemuneracao
  | .contaFerias => .regimeFuncaoPublica
  | .naoPrevista => .injustificada

/-- Source: DL 243/2015 [decreto] art. 44 n.º 7 (vigor 1900-01-01). Absences of e), g), h), j), l) and n) count as effective service. -/
def prestacaoEfetiva : Falta → Bool
  | .assistenciaFamilia | .sindical | .candidatoEleicoes | .isolamentoProfilatico | .procedimentoConcursal
  | .creditoHorario => true
  | _ => false

/-! ## Art. 41: absences charged to leave -/

/-- Source: DL 243/2015 [decreto] art. 41 n.º 1 (vigor 1900-01-01). At most 2 per month and 13 per year. -/
def faltasContaFeriasValidas (porMes : List Nat) : Bool :=
  porMes.all (fun k => decide (k ≤ 2)) && decide (porMes.foldl (· + ·) 0 ≤ 13)

/-- Source: DL 243/2015 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Notice of at least 24 hours and authorization (refusable, with grounds, for prejudice to the service). -/
def faltaContaFeriasAutorizavel (horasAntecedencia : Nat) (prejuizoFundamentado : Bool) : Bool :=
  decide (24 ≤ horasAntecedencia) && !prejuizoFundamentado

/-- Source: DL 243/2015 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Unpaid absences may be swapped one-for-one for leave days if 20 days (or the proportion, in the year of admission) are still taken. -/
def substituicaoPermitida (direito dias : Nat) (anoAdmissao : Bool) (proporcao : Nat) : Bool :=
  decide (dias ≤ direito) && decide ((if anoAdmissao then proporcao else 20) ≤ direito - dias)

theorem teto_anual_vincula :
    faltasContaFeriasValidas [2, 2, 2, 2, 2, 2] = true ∧
    faltasContaFeriasValidas [2, 2, 2, 2, 2, 2, 2] = false := by decide

theorem substituicao_max_dois_dias (k : Nat) :
    substituicaoPermitida (feriasAnuais 0 0) k false 0 = true ↔ k ≤ 2 := by
  simp [substituicaoPermitida, feriasAnuais]; omega

/-! ## Art. 42 and 43: notice and proof -/

inductive Previsibilidade | previsivel | imprevisivel

/-- Source: DL 243/2015 [decreto] art. 42 n.ºs 1 a 4 (vigor 1900-01-01). Foreseeable: in writing, with the reason, 5 working days ahead; unforeseeable: at once, formalized within 5 working days; renewed if extended. Failure makes the absence unjustified. -/
def comunicacaoCumprida (p : Previsibilidade) (escrita comMotivo deImediato reiterada : Bool)
    (diasUteisAntecedencia diasUteisAteFormalizar : Nat) : Bool :=
  comMotivo && reiterada &&
    match p with
    | .previsivel => escrita && decide (5 ≤ diasUteisAntecedencia)
    | .imprevisivel => deImediato && decide (diasUteisAteFormalizar ≤ 5)

/-- Source: DL 243/2015 [decreto] art. 43 n.º 1 (vigor 1900-01-01). The superior may demand proof within the 15 days after the communication. -/
def pedidoProvaTempestivo (diasDesdeComunicacao : Nat) : Bool := decide (diasDesdeComunicacao ≤ 15)

/-- Source: DL 243/2015 [decreto] art. 43 n.º 4 (vigor 1900-01-01). If social security names no doctor within 24 hours, the PSP designates one. -/
def pspDesignaMedico (horasSemIndicacao : Nat) : Bool := decide (24 < horasSemIndicacao)

/-- Source: DL 243/2015 [decreto] art. 43 n.º 6 (vigor 1900-01-01). An absence of a justified type stays justified only if notice and proof were given and the check was not opposed without good reason. -/
def faltaJustificadaFinal (f : Falta) (comunicacaoOk provaOk oposicaoSemMotivo : Bool) : Bool :=
  justificada f && comunicacaoOk && provaOk && !oposicaoSemMotivo

/-! ## Art. 44: sick pay -/

/-- Source: DL 243/2015 [decreto] art. 44 n.º 2 b) i) e ii) (vigor 1900-01-01). Share of the daily pay lost on day k of temporary incapacity (milli-percent). -/
def perdaDia (k : Nat) : Rate := if k ≤ 3 then 100000 else if k ≤ 30 then 10000 else 0

/-- Source: DL 243/2015 [decreto] art. 44 n.º 2 b) i) e ii) (vigor 1900-01-01). Total lost over the first n days of a spell (in milli-percent of one day's pay). -/
def perdaAcumulada : Nat → Rate
  | 0 => 0
  | n + 1 => perdaAcumulada n + perdaDia (n + 1)

theorem perdaAcumulada_forma (n : Nat) :
    perdaAcumulada n = if n ≤ 3 then 100000 * (n : Int) else if n ≤ 30 then 300000 + 10000 * ((n : Int) - 3)
      else 570000 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [perdaAcumulada, ih, perdaDia]
    unfold Rate at *
    split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

theorem perda_espaco_maxima (n : Nat) : perdaAcumulada n ≤ 570000 := by
  rw [perdaAcumulada_forma]; unfold Rate; split <;> (try split) <;> omega

structure Estado44 where
  contagem : Nat
  seguidos : Nat
  houveTres : Bool

/-- Source: DL 243/2015 [decreto] art. 44 n.º 2 b) iii) e iv) (vigor 1900-01-01). One working day (true = sick absence): the count restarts on return to work only after three successive days of absence. Returns the new state and the loss of that day. -/
def passo44 (e : Estado44) (ausente : Bool) : Estado44 × Rate :=
  if ausente then
    let c := e.contagem + 1
    let s := e.seguidos + 1
    (⟨c, s, e.houveTres || decide (3 ≤ s)⟩, perdaDia c)
  else if e.houveTres then (⟨0, 0, false⟩, 0) else (⟨e.contagem, 0, false⟩, 0)

/-- Source: DL 243/2015 [decreto] art. 44 n.º 2 b) iii) e iv) (vigor 1900-01-01). Losses of each day of a sequence. -/
def perdas44 : Estado44 → List Bool → List Rate
  | _, [] => []
  | e, d :: ds => let r := passo44 e d; r.2 :: perdas44 r.1 ds

/-- Source: DL 243/2015 [decreto] art. 44 n.º 2 a) e b) v) e n.º 6 (vigor 1900-01-01). Loss on a sick day: all pay if covered by a social-security sickness scheme; none for hospital, day surgery, tuberculosis or disability-related illness; else the scale of b). -/
def perdaDiaDoenca (regimeSS excecaoV deficiencia : Bool) (perdaEscala : Rate) : Rate :=
  if deficiencia then 0 else if regimeSS then 100000 else if excecaoV then 0 else perdaEscala

theorem isolados_nao_reiniciam :
    perdas44 ⟨0, 0, false⟩ [true, false, true, false, true, false, true] = [100000, 0, 100000, 0, 100000, 0, 10000] := by
  decide

theorem tres_seguidos_reiniciam :
    perdas44 ⟨0, 0, false⟩ [true, true, true, false, true] = [100000, 100000, 100000, 0, 100000] := by decide

inductive Leitura44 | todosOsDias | soOExcesso

/-- Source: DL 243/2015 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Sick days discounted from seniority when they exceed 30 in the calendar year. -/
def diasDescontadosAntiguidade : Leitura44 → Nat → Nat
  | .todosOsDias, d => if 30 < d then d else 0
  | .soOExcesso, d => d - 30

/-- Source: DL 243/2015 [decreto] art. 44 n.º 4 e 6 (vigor 1900-01-01). Sick absences always lose the meal allowance, except disability-related ones. -/
def perdeSubsidioRefeicao (deficiencia : Bool) : Bool := !deficiencia

theorem antiguidade_salto :
    diasDescontadosAntiguidade .todosOsDias 30 = 0 ∧ diasDescontadosAntiguidade .todosOsDias 31 = 31 ∧
    diasDescontadosAntiguidade .soOExcesso 31 = 1 := by decide

/-! ## Art. 47 and 48: unpaid leave -/

/-- Source: DL 243/2015 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Short unpaid leave: at least 30 days and less than a year (days of the year as an input). -/
def duracaoCurtaValida (dias diasAno : Nat) : Bool := decide (30 ≤ dias) && decide (dias < diasAno)

structure Pedido47 where
  diasLicencaUltimos12Meses : Nat
  prejuizoServico : Bool
  diasAntecedencia : Nat
  formacaoUltimos24Meses : Bool
  anosAntiguidadePSP : Nat
  cargoDirecaoSemSubstitutoGravePrejuizo : Bool

/-- Source: DL 243/2015 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Grounds on which the national director may refuse short unpaid leave. -/
def podeRecusar47 (p : Pedido47) : Bool :=
  decide (90 ≤ p.diasLicencaUltimos12Meses) || p.prejuizoServico || decide (p.diasAntecedencia < 30) ||
    p.formacaoUltimos24Meses || decide (p.anosAntiguidadePSP < 3) || p.cargoDirecaoSemSubstitutoGravePrejuizo

/-- Source: DL 243/2015 [decreto] art. 48 n.ºs 1 e 2 (vigor 1900-01-01). Long unpaid leave: 1 to 5 years (in months), after 10 years in the officer career or 5 in the others. -/
def licencaLongaAdmissivel (meses : Nat) (carreiraOficial : Bool) (anosNaCarreira : Nat) : Bool :=
  decide (12 ≤ meses) && decide (meses ≤ 60) && decide ((if carreiraOficial then 10 else 5) ≤ anosNaCarreira)

/-- Source: DL 243/2015 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Grounds to refuse or not propose long unpaid leave. -/
def podeRecusar48 (formacao24Meses : Bool) (diasLicencaUltimos12Meses : Nat) (prejuizo : Bool)
    (diasAntecedencia : Nat) (cargoSemSubstitutoPrejuizoSerio : Bool) : Bool :=
  formacao24Meses || decide (90 ≤ diasLicencaUltimos12Meses) || prejuizo || decide (diasAntecedencia < 60) ||
    cargoSemSubstitutoPrejuizoSerio

/-- Source: DL 243/2015 [decreto] art. 48 n.º 9 (vigor 1900-01-01). Return from a leave longer than one year needs medical clearance, fitness and integrity, and a vacancy. -/
def regressoPermitido48 (meses : Nat) (inspecao aptidao vaga : Bool) : Bool :=
  !decide (12 < meses) || (inspecao && aptidao && vaga)

/-- Source: DL 243/2015 [decreto] art. 48 n.º 10 (vigor 1900-01-01). A long leave of one year or more opens a vacancy. -/
def abreVaga48 (meses : Nat) : Bool := decide (12 ≤ meses)

/-- Source: DL 243/2015 [decreto] art. 48 n.º 8 (vigor 1900-01-01). The employment ends when the five-year maximum runs out without a request to return. -/
def cessaRelacao48 (mesesDecorridos : Nat) (pediuRegresso : Bool) : Bool := decide (60 ≤ mesesDecorridos) && !pediuRegresso

theorem longa_sempre_abre_vaga (m a : Nat) (o : Bool) (h : licencaLongaAdmissivel m o a = true) : abreVaga48 m = true := by
  simp [licencaLongaAdmissivel, abreVaga48] at *; omega

theorem um_ano_exato_sem_condicoes : regressoPermitido48 12 false false false = true := by decide

/-- Source: DL 243/2015 [decreto] art. 52 n.º 4 (vigor 1900-01-01). An officer on long unpaid leave may ask to return only after one year in that situation. -/
def podePedirRegresso52 (mesesEmLicenca : Nat) : Bool := decide (12 ≤ mesesEmLicenca)

theorem regresso_antecipado_so_apos_um_ano (m : Nat) (h : podePedirRegresso52 m = true) : abreVaga48 m = true := by
  simpa [podePedirRegresso52, abreVaga48] using h

/-! ## Art. 51, 52: international organisations -/

/-- Source: DL 243/2015 [decreto] art. 51 n.ºs 5 e 6 (vigor 1900-01-01). Leave in the year of return and the next: proportional to service in the year of suspension (months/12), at least 8 working days. -/
def feriasRegresso51 (direitoAnual mesesServicoAnoSuspensao : Nat) : Nat :=
  max 8 (direitoAnual * mesesServicoAnoSuspensao / 12)

/-- Source: DL 243/2015 [decreto] art. 51 n.ºs 2 e 7 (vigor 1900-01-01). Precarious-function leave: no pay, service time counts; a vacancy opens if granted for more than two years (in months). -/
def abreVaga51 (mesesConcedidos : Nat) : Bool := decide (24 < mesesConcedidos)

/-- Source: DL 243/2015 [decreto] art. 52 n.ºs 1 e 2 (vigor 1900-01-01). Leave to join an international organisation's staff always opens a vacancy; on return the officer is supernumerary until one is free. -/
def supranumerario52 (vagaNaCategoria : Bool) : Bool := !vagaNaCategoria

theorem minimo_oito_dias_vincula : feriasRegresso51 22 3 = 8 ∧ feriasRegresso51 22 6 = 11 := by decide

/-! ## Art. 54, 55: merit and installation leave -/

/-- Source: DL 243/2015 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Merit leave: at most 15 consecutive days, taken within 12 months of the grant. -/
def licencaMeritoValida (dias mesesDesdeConcessao : Nat) : Bool := decide (dias ≤ 15) && decide (mesesDesdeConcessao < 12)

inductive Colocacao
  | continente (km : Nat)
  | entreIlhasMesmaRegiao
  | continenteRegiaoOuEntreRegioes

/-- Source: DL 243/2015 [decreto] art. 55 n.ºs 1 e 2 (vigor 1900-01-01). Installation leave (working days): 5 on the mainland beyond 50 km or between islands of a region, 10 between mainland and regions or between regions; needs internal mobility or commission and an effective move. -/
def dispensaInstalacao (c : Colocacao) (mobilidadeOuComissao mudouResidencia : Bool) : Nat :=
  if mobilidadeOuComissao && mudouResidencia then
    match c with
    | .continente km => if 50 < km then 5 else 0
    | .entreIlhasMesmaRegiao => 5
    | .continenteRegiaoOuEntreRegioes => 10
  else 0

/-- Source: DL 243/2015 [decreto] art. 55 n.ºs 3 e 4 (vigor 1900-01-01). Taken right before the reporting date, unless the national director authorizes otherwise in exceptional cases. -/
def momentoDispensaValido (imediatamenteAntes autorizacaoExcecional : Bool) : Bool :=
  imediatamenteAntes || autorizacaoExcecional

/-! ## Art. 57, 59: working time -/

/-- Source: DL 243/2015 [decreto] art. 57 n.ºs 1 e 3 (vigor 1900-01-01). Normal work is 36 hours a week; hours beyond are compensated by time credit (amount by despacho). -/
def horasParaCredito (horasSemana : Nat) : Nat := horasSemana - 36

inductive RegimeTurnos | permanente | semanalProlongado | semanal
  deriving DecidableEq

/-- Source: DL 243/2015 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Shift regime from the days worked (Monday..Friday, Saturday, Sunday). -/
def regimeTurnos (diasUteis : List Bool) (sabado domingo : Bool) : Option RegimeTurnos :=
  if diasUteis.length == 5 && diasUteis.all id then
    if sabado && domingo then some .permanente
    else if sabado || domingo then some .semanalProlongado
    else some .semanal
  else none

/-- Source: DL 243/2015 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Total with three or more daily periods, partial with two. -/
def turnosTotal (periodos : Nat) : Option Bool :=
  if 3 ≤ periodos then some true else if periodos = 2 then some false else none

/-- Source: DL 243/2015 [decreto] art. 59 n.º 5 (vigor 1900-01-01). Officers aged 55 or more are exempt from night shifts on request. -/
def dispensaNoturno (idade : Nat) (requereu : Bool) : Bool := decide (55 ≤ idade) && requereu

theorem escala_quatro_dias_sem_regime : regimeTurnos [true, true, true, true, false] true true = none := by decide

theorem um_periodo_sem_regime : turnosTotal 1 = none := by decide

end Law.Acts.DL_243_2015.P019
