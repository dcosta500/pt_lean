import Law.Common

/-!
# Portaria 174/2014 (RNCCI: operation, referral, admission, adhesion and coordination), part 7

## Articles formalized
[decreto] 5 (48-hour multidisciplinary assessment after admission and individual plan), 6 (ambulatory unit: daytime,
every working day, at least 8 hours a day), 9 (internal rules: sent before operation, 30 working-day approval),
19 (referral criteria by typology: 30 / 90 / more than 90 days, 90-day respite per year, home-team thresholds,
non-admission criteria), 20 (referral window up to 4 days before discharge, 2 working-day EGA check, 5-day USF/UCSP
deadline), 21 (1 working-day allocation and admission, consent and acceptance documents, 48-hour reassessment
request), 22 (reassessment periodicity, 8-day place reservation extendable to 12), 23 (5-day extension proposal,
priority readmission), 25 (10 working-day ECR opinion), 26 (30 working-day documents and final opinion, ARS/ISS
participation), 27 (decision competence and 15 working-day deadline), 32 (5 ECR, 3-year mandates, minimum
composition, incompatibility), 34 (ECL minimum composition, 3-year mandates, incompatibility with public-promoter
exception, at least one ECL per ACES / ULS without ACES), 36 (45-day tacit provisional authorisation, ERS
competence). Triaged: none.

## Modelling choices and readings
* Time is counted with plain `Nat` inputs: hours (art. 5, 21 n.º 6, 22 n.º 2), calendar days (19, 20, 22, 23, 36)
  and working days elapsed (9, 20 n.º 3, 21, 25, 26, 27). The calendar that turns dates into working days is outside
  these articles; callers supply the elapsed count.
* Typologies (`Tipologia`): convalescença, média duração e reabilitação, longa duração e manutenção, ambulatório
  (art. 19 n.º 6 calls it "unidades de dia e promoção de autonomia (UDPA)"; read as the same unit as art. 6) and
  equipas domiciliárias.
* Art. 19: a person is referable to a typology if no n.º 8 criterion applies and either the general profile of n.º 1,
  a general condition of n.º 2, or the typology-specific criterion of n.º 3-7 holds. Inside each specific criterion
  the lettered "que requeiram" items are read as alternatives (n.º 5 c), respite, can only be an alternative). The
  single input `expectedDays` stands for the recovery horizon (n.º 3-4) or the internment need (n.º 5).
  Judgement terms ("não possam ser prestados no domicílio", "fragilidade") are `Bool` inputs.
* Art. 19 n.º 7 a): the "mínimo de 3 dias por semana" is read as qualifying both alternatives.
* Art. 22 n.º 1 periodicity is given as `Periodicidade`; nominal day lengths (15 / 30 / 90) are used only for the
  comparison theorem with the art. 19 horizons.
* Art. 23 n.º 2 "até 5 dias antes do período de internamento máximo": the proposal day must be ≤ maximum − 5. Only
  convalescença (30) and média duração (90) have a maximum; longa duração has none (art. 19 n.º 5 is "superior a 90").
* Art. 36 n.º 2 does not say from when the 45 days run; the start day is an input (`diasDesdePedido`).

## Notes (not findings)
* Art. 20 n.º 2: the hospital referral window [admission, expected discharge − 4] is empty when the expected stay is
  under 4 days (`janelaReferenciacao_vazia`). This is a design choice, not an inconsistency.
* Art. 21 n.º 4 requires consent only for "unidades de internamento e equipas domiciliárias", yet n.º 5 speaks of
  "Para além do documento referido no número anterior" also for ambulatório. Read literally ambulatório needs the
  acceptance term but no consent (`ambulatorio_termo_sem_consentimento`); a drafting slip with no effect on a rule
  that is enforced elsewhere in these articles.
* Art. 21 n.º 6: the 48-hour pre-admission window can open before the 1 working-day ECR allocation of n.º 2 exists;
  the usable part is only allocation → admission. Kept as a note.
* Art. 19 n.º 8 e) excludes "necessidades de cuidados paliativos" while n.º 1 and n.º 7 admit persons "em fase
  avançada ou terminal" and art. 5 n.º 1 lists "ações paliativas" among the internment units' care. Whether a
  terminal-phase person has palliative needs is a judgement left as inputs; exclusion prevails in the model
  (`exclusao_prevalece`).
* Art. 23 n.º 1 cites "prazos de internamento fixados no artigo 19.º"; art. 19 gives them only as recovery horizons
  (30 / 90 days); read as those maxima.

## Findings
None.

## Left out
Lists of content without a decidable condition: 5 n.º 2, 6 n.º 3 a)-g), 9 n.º 1 a)-i), 20 n.º 1 / n.º 3 a)-e), 25 n.º 3
and 26 n.º 1 a)-l) / n.º 3 a)-i) (document lists, encoded only as "all delivered" flags where a deadline depends on
them); art. 25 n.º 1 a)-c) criteria are judgement inputs; the competences of DL 101/2006 arts. 10, 11 and 31 (not read).
-/

namespace Law.Acts.Portaria_174_2014.P007

/-! ## Typologies -/

inductive Tipologia
  | convalescenca
  | mediaDuracao
  | longaDuracao
  | ambulatorio
  | equipaDomiciliaria
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2014 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Typologies with social co-payment (média
duração, longa duração, ambulatório), for which the ISS also decides on adhesion. -/
def comComparticipacaoSocial : Tipologia → Bool
  | .mediaDuracao | .longaDuracao | .ambulatorio => true
  | _ => false

def isInternamento : Tipologia → Bool
  | .convalescenca | .mediaDuracao | .longaDuracao => true
  | _ => false

/-! ## Art. 5 — assessment after admission -/

/-- Source: Portaria 174/2014 [decreto] art. 5 n.º 3 (vigor 2018-09-07). Care requires a multidisciplinary assessment
done within 48 hours of admission and an individual intervention plan. -/
def avaliacaoConforme (horasAposAdmissao : Nat) (planoElaborado : Bool) : Bool :=
  horasAposAdmissao ≤ 48 && planoElaborado

/-! ## Art. 6 — ambulatory unit opening -/

/-- One working day of the ambulatory unit. -/
structure DiaFuncionamento where
  diaUtil : Bool
  aberto : Bool
  diurno : Bool
  horas : Nat

/-- Source: Portaria 174/2014 [decreto] art. 6 n.º 3 (vigor 2017-03-01). The ambulatory unit operates in daytime on
every working day for no less than 8 hours a day. Non-working days impose nothing. -/
def ambulatorioConforme (dias : List DiaFuncionamento) : Bool :=
  dias.all fun d => !d.diaUtil || (d.aberto && d.diurno && 8 ≤ d.horas)

/-- Possible hosts of an ambulatory unit. -/
inductive HospedeiroAmbulatorio
  | instituicaoComUMDR_ULDM
  | ipssOuEquiparada
  | privadaLucrativa
  | outro

/-- Source: Portaria 174/2014 [decreto] art. 6 n.º 4 (vigor 2017-03-01). Hosts in which an ambulatory unit may run. -/
def podeAlojarAmbulatorio : HospedeiroAmbulatorio → Bool
  | .outro => false
  | _ => true

/-! ## Art. 9 — internal rules -/

/-- Source: Portaria 174/2014 [decreto] art. 9 n.º 2 (vigor 2018-09-07). The promoter sends the internal rules to the
ECR before the unit starts operating; the ECR approves within at most 30 working days of receipt. Returns whether the
promoter complied and whether the ECR decided in time. -/
def regulamentoInterno (enviadoAntesFuncionamento : Bool) (diasUteisAteAprovacao : Nat) : Bool × Bool :=
  (enviadoAntesFuncionamento, diasUteisAteAprovacao ≤ 30)

/-! ## Art. 19 — referral criteria -/

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 1 e 2 (vigor 2018-09-07). Facts of the general
profile and of the general admission conditions. -/
structure CondicoesGerais where
  -- n.º 1 profile
  limitacaoFuncional : Bool
  doencaCronicaOuAgudaAvancada : Bool
  necessidadesSaudeESocial : Bool
  -- n.º 2 general conditions a)-f)
  alimentacaoEnterica : Bool
  ulcerasFeridas : Bool
  estomas : Bool
  terapeuticaParenterica : Bool
  suporteRespiratorio : Bool
  ajusteTerapeuticoSupervisionado : Bool

structure Utente extends CondicoesGerais where
  -- shared facts for n.º 3-6
  sequenciaDoencaAguda : Bool
  reagudizacaoCronica : Bool
  perdaFuncionalidadeTransitoria : Bool
  perdaFuncionalidade : Bool
  naoPrestavelNoDomicilio : Bool
  expectedDays : Nat
  cuidadosMedEnfPermanentes : Bool
  reabIntensiva : Bool
  cuidadosMedDiariosEnfPermanentes : Bool
  reabFuncional : Bool
  cuidadosMedRegularesEnfPermanentes : Bool
  reabManutencao : Bool
  descansoCuidador : Bool
  diasDescansoNoAno : Nat
  podePermanecerDomicilio : Bool
  -- n.º 7 home teams
  dependenciaENaoDeslocaAutonomo : Bool
  fragilidadeOuDoencaSevera : Bool
  condicoesNoDomicilio : Bool
  cuidadosPorDia : Nat
  minutosPorDia : Nat
  diasPorSemana : Nat
  foraHorarioEquipaFamiliar : Bool
  reabDiferenciada : Bool
  suporteCuidadorInformal : Bool
  -- n.º 8 non-admission
  faseAguda : Bool
  apenasApoioSocial : Bool
  estudoDiagnostico : Bool
  antibioticoHospitalar : Bool
  cuidadosPaliativos : Bool

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 1 (vigor 2018-09-07). General referral profile. -/
def perfilGeral (u : Utente) : Bool :=
  u.limitacaoFuncional && u.doencaCronicaOuAgudaAvancada && u.necessidadesSaudeESocial

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 2 (vigor 2018-09-07). General admission conditions a)-f) valid in
every typology. -/
def condicaoGeral (u : Utente) : Bool :=
  u.alimentacaoEnterica || u.ulcerasFeridas || u.estomas || u.terapeuticaParenterica ||
  u.suporteRespiratorio || u.ajusteTerapeuticoSupervisionado

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 5 c) (vigor 2018-09-07). Respite internment in longa duração for
at most 90 days a year. -/
def descansoAdmissivel (u : Utente) : Bool :=
  u.descansoCuidador && u.diasDescansoNoAno ≤ 90

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 7 a) (vigor 2018-09-07). Health care more than once a day, or
more than 1 h 30 min a day, on at least 3 days a week. -/
def intensidadeDomiciliaria (u : Utente) : Bool :=
  (1 < u.cuidadosPorDia || 90 < u.minutosPorDia) && 3 ≤ u.diasPorSemana

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 3 (vigor 2018-09-07). Convalescença: after an acute episode,
transitory loss of function, not deliverable at home, recovery expected within 30 consecutive days, needing permanent
medical and nursing care or intensive rehabilitation.
Source: Portaria 174/2014 [decreto] art. 19 n.º 4 (vigor 2018-09-07). Média duração: after acute illness or chronic
relapse, loss of function, not deliverable at home, gains expected within 90 days, needing daily medical and permanent
nursing care or rehabilitation.
Source: Portaria 174/2014 [decreto] art. 19 n.º 5 (vigor 2018-09-07). Longa duração: not deliverable at home and
internment needed for more than 90 days, needing regular medical and permanent nursing care or maintenance
rehabilitation, or respite (c).
Source: Portaria 174/2014 [decreto] art. 19 n.º 6 (vigor 2018-09-07). UDPA: could stay home but care cannot be
secured there.
Source: Portaria 174/2014 [decreto] art. 19 n.º 7 (vigor 2018-09-07). Home teams: dependent, cannot move autonomously,
frailty or severe illness, home conditions, and one of a)-d). -/
def criterioEspecifico (u : Utente) : Tipologia → Bool
  | .convalescenca =>
      u.sequenciaDoencaAguda && u.perdaFuncionalidadeTransitoria && u.naoPrestavelNoDomicilio &&
      u.expectedDays ≤ 30 && (u.cuidadosMedEnfPermanentes || u.reabIntensiva)
  | .mediaDuracao =>
      (u.sequenciaDoencaAguda || u.reagudizacaoCronica) && u.perdaFuncionalidade && u.naoPrestavelNoDomicilio &&
      u.expectedDays ≤ 90 && (u.cuidadosMedDiariosEnfPermanentes || u.reabFuncional)
  | .longaDuracao =>
      (u.naoPrestavelNoDomicilio && 90 < u.expectedDays &&
        (u.cuidadosMedRegularesEnfPermanentes || u.reabManutencao)) || descansoAdmissivel u
  | .ambulatorio => u.podePermanecerDomicilio && u.naoPrestavelNoDomicilio
  | .equipaDomiciliaria =>
      u.dependenciaENaoDeslocaAutonomo && u.fragilidadeOuDoencaSevera && u.condicoesNoDomicilio &&
      (intensidadeDomiciliaria u || u.foraHorarioEquipaFamiliar || u.reabDiferenciada || u.suporteCuidadorInformal)

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 8 (vigor 2018-09-07). Non-admission criteria a)-e). -/
def naoAdmissao (u : Utente) : Bool :=
  u.faseAguda || u.apenasApoioSocial || u.estudoDiagnostico || u.antibioticoHospitalar || u.cuidadosPaliativos

/-- Source: Portaria 174/2014 [decreto] art. 19 n.º 1 (vigor 2018-09-07). Referable to a typology: not excluded by
n.º 8 and meeting n.º 1, n.º 2 or the typology criterion. -/
def referenciavel (u : Utente) (t : Tipologia) : Bool :=
  !naoAdmissao u && (perfilGeral u || condicaoGeral u || criterioEspecifico u t)

/-- Any n.º 8 criterion blocks referral to every typology, whatever else holds. -/
theorem exclusao_prevalece (u : Utente) (t : Tipologia) (h : naoAdmissao u = true) :
    referenciavel u t = false := by
  simp [referenciavel, h]

/-- The duration horizons of n.º 4 (≤ 90) and n.º 5 (> 90) partition all durations: no gap, no overlap. -/
theorem horizontes_particao (n : Nat) : (n ≤ 90 ∨ 90 < n) ∧ ¬ (n ≤ 90 ∧ 90 < n) := by
  omega

/-- Respite: 90 days in the year qualify, 91 do not. -/
theorem descanso_limite (u : Utente) (h : u.descansoCuidador = true) :
    descansoAdmissivel u = decide (u.diasDescansoNoAno ≤ 90) := by
  simp [descansoAdmissivel, h]

/-- Home-team intensity: exactly 1 visit a day and exactly 90 minutes a day do not qualify ("superior a"). -/
theorem domiciliaria_fronteira (u : Utente) (h1 : u.cuidadosPorDia = 1) (h2 : u.minutosPorDia = 90) :
    intensidadeDomiciliaria u = false := by
  simp [intensidadeDomiciliaria, h1, h2]

/-! ## Art. 20 — referral from hospitals and primary care -/

/-- Source: Portaria 174/2014 [decreto] art. 20 n.º 2 (vigor 2017-03-01). Hospital referral may be made from the start
of internment (day 0) until 4 days before the expected discharge day. -/
def referenciacaoNoPrazo (diaReferenciacao diaAltaPrevista : Nat) : Bool :=
  diaReferenciacao + 4 ≤ diaAltaPrevista

/-- With an expected stay shorter than 4 days no referral day exists. -/
theorem janelaReferenciacao_vazia (alta : Nat) (h : alta < 4) (d : Nat) :
    referenciacaoNoPrazo d alta = false := by
  simp [referenciacaoNoPrazo]; omega

/-- Source: Portaria 174/2014 [decreto] art. 20 n.º 3 (vigor 2017-03-01). The EGA assesses and confirms the referral
within 2 working days. -/
def egaNoPrazo (diasUteis : Nat) : Bool := diasUteis ≤ 2

/-- Source: Portaria 174/2014 [decreto] art. 20 n.º 6 (vigor 2017-03-01). USF/UCSP send the proposal to the ECL within
at most 5 days after the referral starts. -/
def usfNoPrazo (dias : Nat) : Bool := dias ≤ 5

/-! ## Art. 21 — admission -/

/-- Source: Portaria 174/2014 [decreto] art. 21 n.º 2 (vigor 2018-09-07). ECR allocates the place within 1 working day
(subject to available places); n.º 3: admission within 1 working day. -/
def admissaoNosPrazos (vagaDisponivel : Bool) (diasUteisAlocacao diasUteisAdmissao : Nat) : Bool :=
  !vagaDisponivel || (diasUteisAlocacao ≤ 1 && diasUteisAdmissao ≤ 1)

/-- Source: Portaria 174/2014 [decreto] art. 21 n.º 4 (vigor 2018-09-07). Prior informed consent (utente or legal
representative) needed for internment units and home teams. -/
def exigeConsentimento (t : Tipologia) : Bool :=
  isInternamento t || t == .equipaDomiciliaria

/-- Source: Portaria 174/2014 [decreto] art. 21 n.º 5 (vigor 2018-09-07). Média duração, longa duração and ambulatório
also need the signed co-payment acceptance term and acknowledgement of the service contract. -/
def exigeTermoAceitacao (t : Tipologia) : Bool := comComparticipacaoSocial t

/-- Source: Portaria 174/2014 [decreto] art. 21 n.º 4 (vigor 2018-09-07). Admission documents complete. -/
def documentosAdmissao (t : Tipologia) (consentimento termo : Bool) : Bool :=
  (!exigeConsentimento t || consentimento) && (!exigeTermoAceitacao t || termo)

theorem ambulatorio_termo_sem_consentimento :
    exigeConsentimento .ambulatorio = false ∧ exigeTermoAceitacao .ambulatorio = true := by decide

/-- Source: Portaria 174/2014 [decreto] art. 21 n.º 6 (vigor 2018-09-07). The unit may ask the ECL for a reassessment,
duly reasoned, within the 48 hours before admission. -/
def reavaliacaoAdmissivel (horasAntesAdmissao : Nat) (fundamentada : Bool) : Bool :=
  horasAntesAdmissao ≤ 48 && fundamentada

/-! ## Art. 22 — continuity, reservation of place -/

inductive Periodicidade | quinzenal | mensal | trimestral
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2014 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Reassessment periodicity by typology
(intermediate assessments always allowed). -/
def periodicidadeReavaliacao : Tipologia → Periodicidade
  | .convalescenca => .quinzenal
  | .mediaDuracao => .mensal
  | .longaDuracao => .trimestral
  | .ambulatorio => .mensal
  | .equipaDomiciliaria => .mensal

def diasNominais : Periodicidade → Nat
  | .quinzenal => 15 | .mensal => 30 | .trimestral => 90

/-- Convalescença (30-day horizon) and média duração (90) each get at least two scheduled reassessments within their
art. 19 horizon. -/
theorem reavaliacoes_dentro_do_horizonte :
    2 * diasNominais (periodicidadeReavaliacao .convalescenca) ≤ 30 ∧
    2 * diasNominais (periodicidadeReavaliacao .mediaDuracao) ≤ 90 := by decide

/-- Source: Portaria 174/2014 [decreto] art. 22 n.º 2 (vigor 1900-01-01). When an inpatient needs SNS hospital care
for more than 24 hours, the place may be reserved for 8 days; n.º 3: up to 12 days in exceptional, clinically
justified cases with ECL authorisation. Returns the maximum reservation (0 if hospital stay ≤ 24 h). -/
def reservaMaxima (horasHospital : Nat) (excecionalJustificado autorizacaoECL : Bool) : Nat :=
  if horasHospital ≤ 24 then 0
  else if excecionalJustificado && autorizacaoECL then 12 else 8

/-- Source: Portaria 174/2014 [decreto] art. 23 n.º 7 (vigor 2018-09-07). Inpatients whose SNS hospital stay exceeds
the art. 22 n.º 2-3 reservation get priority readmission. -/
def prioridadeReadmissao (horasHospital diasHospital : Nat) (excecionalJustificado autorizacaoECL : Bool) : Bool :=
  24 < horasHospital && reservaMaxima horasHospital excecionalJustificado autorizacaoECL < diasHospital

/-- Reservation and readmission priority dovetail: a stay within the reservation keeps the place and has no priority. -/
theorem reserva_ou_prioridade (h d : Nat) (e a : Bool) (hh : 24 < h) :
    (d ≤ reservaMaxima h e a) ↔ prioridadeReadmissao h d e a = false := by
  simp [prioridadeReadmissao, hh]

/-- The reservation never exceeds 12 days. -/
theorem reserva_le_12 (h : Nat) (e a : Bool) : reservaMaxima h e a ≤ 12 := by
  unfold reservaMaxima; split <;> (try split) <;> omega

/-! ## Art. 23 — extension -/

/-- Source: Portaria 174/2014 [decreto] art. 23 n.º 1 (vigor 2018-09-07). Maximum internment period by typology,
taken from the art. 19 horizons (none for longa duração and non-internment typologies). -/
def internamentoMaximo : Tipologia → Option Nat
  | .convalescenca => some 30
  | .mediaDuracao => some 90
  | _ => none

/-- Source: Portaria 174/2014 [decreto] art. 23 n.º 2 (vigor 2018-09-07). The reasoned extension proposal must be
submitted to the ECR by 5 days before the maximum period. -/
def propostaProrrogacaoNoPrazo (t : Tipologia) (diaProposta : Nat) : Bool :=
  match internamentoMaximo t with
  | some m => diaProposta + 5 ≤ m
  | none => false

/-! ## Arts. 25-27 — adhesion -/

/-- Source: Portaria 174/2014 [decreto] art. 25 n.º 1 (vigor 1900-01-01). ECR opinion on the adhesion request within
at most 10 working days of receipt. -/
def parecerAdesaoNoPrazo (diasUteis : Nat) : Bool := diasUteis ≤ 10

/-- Source: Portaria 174/2014 [decreto] art. 26 n.º 1 (vigor 1900-01-01). After the final technical visit the promoter
delivers documents a)-l) within 30 working days of notification. -/
def documentosFinaisNoPrazo (diasUteis : Nat) : Bool := diasUteis ≤ 30

/-- Source: Portaria 174/2014 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Final ECR opinion within 30 working days of
receiving the documents. -/
def parecerFinalNoPrazo (diasUteis : Nat) : Bool := diasUteis ≤ 30

/-- Source: Portaria 174/2014 [decreto] art. 26 n.º 4 (vigor 1900-01-01). ARS and ISS services must take part when
the opinion concerns média duração, longa duração or ambulatório units. -/
def participacaoARS_ISS_obrigatoria (t : Tipologia) : Bool := comComparticipacaoSocial t

inductive Decisor | cdARS | cdISS
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2014 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The ARS board decides adhesion; n.º 2: the
ISS board also decides for média duração, longa duração and ambulatório. -/
def decisores (t : Tipologia) : List Decisor :=
  if comComparticipacaoSocial t then [.cdARS, .cdISS] else [.cdARS]

/-- Source: Portaria 174/2014 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Decision within 15 working days of the
final opinion. -/
def decisaoNoPrazo (diasUteis : Nat) : Bool := diasUteis ≤ 15

/-- The ARS board decides in every typology. -/
theorem ars_decide_sempre (t : Tipologia) : Decisor.cdARS ∈ decisores t := by
  cases t <;> decide

/-- Administration-side maximum of the adhesion path once the promoter's documents are in: 10 + 30 + 15 working days. -/
theorem prazo_administrativo_max (a b c : Nat)
    (ha : parecerAdesaoNoPrazo a = true) (hb : parecerFinalNoPrazo b = true) (hc : decisaoNoPrazo c = true) :
    a + b + c ≤ 55 := by
  simp [parecerAdesaoNoPrazo, parecerFinalNoPrazo, decisaoNoPrazo] at *; omega

/-! ## Arts. 32 and 34 — coordination teams -/

structure Equipa where
  medicos : Nat
  enfermeiros : Nat
  assistentesTecnicos : Nat
  tecnicosSuperioresSociais : Nat
  tecnicosAutarquia : Nat
  mandatoAnos : Nat
  algumPrestadorRede : Bool

/-- Source: Portaria 174/2014 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Regional coordination by five ECR. -/
def numeroECR : Nat := 5

/-- Source: Portaria 174/2014 [decreto] art. 32 n.º 2 (vigor 1900-01-01). ECR minimum: a doctor, a nurse and a
technical assistant (health) and a senior technician (social); n.º 1: 3-year renewable mandates; n.º 6: no member may
also provide care in the Network. -/
def ecrConforme (e : Equipa) : Bool :=
  1 ≤ e.medicos && 1 ≤ e.enfermeiros && 1 ≤ e.assistentesTecnicos && 1 ≤ e.tecnicosSuperioresSociais &&
  e.mandatoAnos == 3 && !e.algumPrestadorRede

/-- Source: Portaria 174/2014 [decreto] art. 34 n.º 1 (vigor 1900-01-01). ECL minimum: a doctor, a nurse, a senior
social technician and, when necessary, a local-authority technician; n.º 2: 3-year renewable mandates; n.º 6: members
may not provide RNCCI care unless the promoter is public. -/
def eclConforme (e : Equipa) (tecnicoAutarquiaNecessario promotorPublico : Bool) : Bool :=
  1 ≤ e.medicos && 1 ≤ e.enfermeiros && 1 ≤ e.tecnicosSuperioresSociais &&
  (!tecnicoAutarquiaNecessario || 1 ≤ e.tecnicosAutarquia) &&
  e.mandatoAnos == 3 && (!e.algumPrestadorRede || promotorPublico)

/-- Source: Portaria 174/2014 [decreto] art. 34 n.º 7 (vigor 1900-01-01). At least one ECL in each ACES and in each
ULS without an ACES. -/
def coberturaECL (eclsPorArea : List Nat) : Bool := eclsPorArea.all (1 ≤ ·)

/-- The ECL minimum is weaker than the ECR one: it drops the technical assistant, and the incompatibility rule has an
exception. An ECR-conforming team that never needs a local technician is ECL-conforming. -/
theorem ecr_implica_ecl (e : Equipa) (p : Bool) (h : ecrConforme e = true) : eclConforme e false p = true := by
  simp only [ecrConforme, eclConforme, Bool.and_eq_true, decide_eq_true_eq] at *
  simp_all

/-! ## Art. 36 — operating authorisation -/

inductive EstadoAutorizacao | pendente | tacitaProvisoria | emitida
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2014 [decreto] art. 36 n.º 2 (vigor 2017-03-01). If the ERS issues no authorisation within
45 days it is tacitly granted, provisionally, until the ERS issues it (n.º 1: ERS competence, on prior ECR opinion). -/
def estadoAutorizacao (emitidaPelaERS : Bool) (diasDesdePedido : Nat) : EstadoAutorizacao :=
  if emitidaPelaERS then .emitida
  else if 45 ≤ diasDesdePedido then .tacitaProvisoria else .pendente

/-- Tacit authorisation is reached once 45 days have elapsed, and never before. -/
theorem tacita_desde_45_dias (d : Nat) :
    estadoAutorizacao false d = .tacitaProvisoria ↔ 45 ≤ d := by
  unfold estadoAutorizacao; split <;> simp_all

end Law.Acts.Portaria_174_2014.P007
