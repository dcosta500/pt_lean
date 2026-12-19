import Law.Common

/-!
# CP, E. P. E. (DL 137-A/2009): subconcession, partnerships, plans, entry into force; statutes: boards, reserves

## Articles formalized
DL 137-A/2009 [decreto] art. 7 (subconcession of passenger services: tender, authorization, contract contents, term
of 5 to 10 years), 8 (partnerships: counterparties, authorization, 12-year cap on autonomous entities), 14 (plans
and budget due by 30 November of the previous year; accounts as at 31 December), 17 (entry into force 30 days after
publication).
DL 137-A/2009 [anexo] (statutes) art. 7 (three-year mandate, at most three renewals, holdover, replacement), 11
(board and executive committee: meeting frequency, convocation, quorum, representation, majority, casting vote,
definitive absence), 14 (conselho fiscal composition, mandate, qualified independent member), 15 (conselho fiscal
opinions: monthly examination, loans above 50 % of capital, etc.), 16 (conselho fiscal meetings, notice, majority),
17 (designation and mandate of the ROC), 19 (conselho consultivo: composition, co-optation, meetings, notice,
majority), 27 (plan and budget: price proposal, 30 November deadline), 30 (legal reserve of 5 % of profits).

## Modelling choices and readings
* Durations of contracts are in months (decreto art. 7 n.º 3 f): 60..120 inclusive; art. 8: at most 144).
* Decreto art. 8 n.º 1: the list of public entities is "designadamente" (open); private entities must be non-profit.
  The 12-year cap is read as applying to the autonomous legal entities created for the partnership.
* Decreto art. 17: "30 dias após a sua publicação" is counted as publication date + 30 calendar days (DB date of the
  DR: 2009-06-12), giving 2009-07-12. Other counting conventions are not encoded.
* Mandates (anexo 7, 14, 17, 19) end on the same day and month three years later (`fimMandato`).
* Anexo 7 n.º 1 "renovável até ao máximo de três renovações": at most four consecutive mandates, 12 years;
  n.º 2 holdover means actual service can exceed 12 years (`holdover_excede_limite`); the cap is on mandates.
* Anexo 11 n.º 3 "presença da maioria": counted on members physically present (representation of n.º 4 counts for
  voting under n.º 6, "presentes ou representados", not for quorum). Majority of votes cast = more in favour than
  against; a tie is broken by the president's casting vote if the president voted (n.º 7). Same rule for the
  conselho fiscal (anexo 16 n.º 3, 14 n.º 4) and the conselho consultivo (anexo 19 n.º 5).
* Anexo 11 n.º 8: a year-period from designation is given as the ordered list of meetings, each flagged as an
  unjustified absence (justification not accepted). Two consecutive or four in total trigger the power (not the
  duty: "pode") to declare definitive absence.
* Anexo 11 n.º 2 "de 15 em 15 dias": no gap between consecutive executive-committee meetings longer than 15 days.
* Anexo 30: 5 % = 5000 milli-percent; the reserve is rounded down to the cent; no reserve on a loss or zero profit.

## Notes (not findings)
* Decreto art. 14 n.º 1 and anexo 27 n.º 3 set the same deadline (30 November of the previous year)
  (`prazos_planos_coincidem`).
* Decreto art. 14 n.º 2 takes its deadline from the rules for making accounts available to shareholders of
  sociedades anónimas: a parameter here.
* Anexo 16 n.º 2 does not define "urgência": a `Bool` input.

## Findings
None.

## Left out
Anexo art. 20 (competences of the conselho consultivo, triaged organisational); the purely descriptive competences
of anexo 15 n.º 2 b)-f), j), l) and n.º 3-4 (no decidable condition); anexo 19 n.º 7-8 (minutes, unpaid office).
-/

namespace Law.Acts.DL_137_A_2009.P007

open Law

/-! ## Shared helpers -/

/-- Source: DL 137-A/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). End of a three-year mandate started on `inicio`. -/
def fimMandato (inicio : Date) : Date := { inicio with y := inicio.y + 3 }

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Majority of votes cast, with the president's
casting vote (n.º 7) breaking a tie when the president voted (`some true` = in favour). -/
def deliberacaoAprovada (aFavor contra : Nat) (votoPresidente : Option Bool) : Bool :=
  if aFavor > contra then true
  else if aFavor = contra then votoPresidente == some true
  else false

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Quorum: majority of the members present. -/
def quorum (membros presentes : Nat) : Bool := 2 * presentes > membros

/-! ## Decreto art. 7 — subconcession -/

/-- A proposed subconcession of passenger rail services by CP. -/
structure Subconcessao where
  procedimentoConcursal : Bool
  autorizacaoFinancasTransportes : Bool     -- n.º 2
  despachoConjuntoCondicoes : Bool          -- n.º 2: conditions, programa de concurso, caderno de encargos
  requisitosConcorrentes : Bool             -- n.º 3 a)
  servicosEBensAfectos : Bool               -- n.º 3 b)
  bensReversiveis : Bool                    -- n.º 3 c)
  contratosTrabalho : Bool                  -- n.º 3 d)
  condicoesExploracaoTarifarios : Bool      -- n.º 3 e)
  prazoMeses : Nat                          -- n.º 3 f)

/-- Source: DL 137-A/2009 [decreto] art. 7 n.º 3 f) (vigor 1900-01-01). Term between 5 and 10 years (in months). -/
def prazoSubconcessaoValido (meses : Nat) : Bool := 60 ≤ meses && meses ≤ 120

/-- Source: DL 137-A/2009 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Subconcession lawful: tender, joint
ministerial authorization and approval of conditions (n.º 2), mandatory contract contents and term (n.º 3). -/
def subconcessaoValida (s : Subconcessao) : Bool :=
  s.procedimentoConcursal && s.autorizacaoFinancasTransportes && s.despachoConjuntoCondicoes &&
  s.requisitosConcorrentes && s.servicosEBensAfectos && s.bensReversiveis && s.contratosTrabalho &&
  s.condicoesExploracaoTarifarios && prazoSubconcessaoValido s.prazoMeses

/-! ## Decreto art. 8 — partnerships -/

inductive Contraparte
  | publica                  -- municípios, associações, SEE/SEL, other public entities ("designadamente")
  | privadaSemFinsLucrativos
  | privadaComFinsLucrativos
  deriving DecidableEq, Repr

/-- Source: DL 137-A/2009 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Partnership lawful: admissible counterparty,
autonomous entity for at most 12 years, and ministerial authorization (n.º 2). -/
def parceriaValida (c : Contraparte) (entidadeAutonoma : Bool) (duracaoMeses : Nat) (autorizada : Bool) : Bool :=
  c != .privadaComFinsLucrativos && (!entidadeAutonoma || duracaoMeses ≤ 144) && autorizada

/-- The subconcession term range fits strictly inside the partnership cap. -/
theorem subconcessao_abaixo_limite_parceria (m : Nat) (h : prazoSubconcessaoValido m = true) : m < 144 := by
  simp [prazoSubconcessaoValido] at h; omega

theorem parceria_lucrativa_invalida (e : Bool) (d : Nat) (a : Bool) :
    parceriaValida .privadaComFinsLucrativos e d a = false := by
  simp [parceriaValida]

/-! ## Decreto art. 14 and anexo art. 27 — plans, budget, accounts -/

/-- Source: DL 137-A/2009 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Deadline for submitting the plans, budget and
investment programme for year `ano`: 30 November of the previous year. -/
def prazoPlanosDecreto (ano : Nat) : Date := ⟨ano - 1, 11, 30⟩

/-- Source: DL 137-A/2009 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Submission on `d` is timely. -/
def planosTempestivos (ano : Nat) (d : Date) : Bool := decide (d ≤ prazoPlanosDecreto ano)

/-- Source: DL 137-A/2009 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Accounts for year `ano` are referred to
31 December and sent to IGF and DGTF by the SA deadline (`prazoSA`, a parameter taken from DL 558/99 regime). -/
def contasTempestivas (ano : Nat) (prazoSA : Nat → Date) (envio : Date) : Bool × Date :=
  (decide (envio ≤ prazoSA ano), ⟨ano, 12, 31⟩)

/-- Source: DL 137-A/2009 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Deadline for sending plans and budget for `ano`. -/
def prazoPlanosEstatutos (ano : Nat) : Date := ⟨ano - 1, 11, 30⟩

/-- Source: DL 137-A/2009 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Budget admissible: includes the reasoned
proposal of transport prices for the following year, and is sent by the deadline of n.º 3. -/
def orcamentoConforme (ano : Nat) (incluiPropostaPrecos : Bool) (envio : Date) : Bool :=
  incluiPropostaPrecos && decide (envio ≤ prazoPlanosEstatutos ano)

theorem prazos_planos_coincidem (ano : Nat) : prazoPlanosDecreto ano = prazoPlanosEstatutos ano := rfl

/-! ## Decreto art. 17 — entry into force -/

/-- Source: DL 137-A/2009 [decreto] art. 17 (vigor 1900-01-01). Publication date (DR 112/2009, 1.º supl., 2009-06-12). -/
def publicacao : Date := ⟨2009, 6, 12⟩

/-- Source: DL 137-A/2009 [decreto] art. 17 (vigor 1900-01-01). In force 30 days after publication. -/
def entradaEmVigor : Date := publicacao.addDays 30

theorem entradaEmVigor_data : entradaEmVigor = ⟨2009, 7, 12⟩ := by decide +kernel

/-! ## Anexo art. 7 — board mandate -/

/-- Source: DL 137-A/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). A renewal is allowed after `mandatosCumpridos`
consecutive mandates only while at most three renewals have been used. -/
def renovacaoPermitida (mandatosCumpridos : Nat) : Bool := 1 ≤ mandatosCumpridos && mandatosCumpridos ≤ 3

/-- Source: DL 137-A/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Maximum years by mandate (1 + 3 renewals). -/
def anosMaximosMandatos : Nat := 3 * (1 + 3)

theorem mandatos_maximo_doze (k : Nat) (h : renovacaoPermitida k = true) : 3 * (k + 1) ≤ anosMaximosMandatos := by
  simp [renovacaoPermitida, anosMaximosMandatos] at *; omega

/-- Source: DL 137-A/2009 [anexo] art. 7 n.º 2 (vigor 1900-01-01). A director stays in office after the mandate
ends until a new designation, unless dissolution, dismissal or resignation. -/
def emFuncoes (fim hoje : Date) (novaDesignacao : Option Date) (cessacao : Bool) : Bool :=
  !cessacao && (decide (hoje < fim) || match novaDesignacao with
    | none => true
    | some n => decide (hoje < n))

/-- The holdover of n.º 2 lets service run beyond the end of the last allowed mandate. -/
theorem holdover_excede_limite :
    emFuncoes ⟨2021, 1, 1⟩ ⟨2030, 1, 1⟩ none false = true := by decide

/-- Source: DL 137-A/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). A replacement serves only until the end of the
period of the sitting members. -/
def fimMandatoSubstituto (fimColegio : Date) (_designacaoSubstituto : Date) : Date := fimColegio

/-! ## Anexo art. 11 — board and executive committee -/

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Ordinary meetings at least monthly;
extraordinary meeting validly convened by the president or by two directors. -/
def reunioesConselhoConformes (ordinariasPorMes : Nat) : Bool := 1 ≤ ordinariasPorMes

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Extraordinary convocation. -/
def convocacaoExtraordinariaValida (pelPresidente : Bool) (administradoresConvocantes : Nat) : Bool :=
  pelPresidente || 2 ≤ administradoresConvocantes

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Executive committee: consecutive meetings
(day numbers, ascending) never more than 15 days apart. -/
def comissaoExecutivaConforme : List Nat → Bool
  | a :: b :: r => decide (b - a ≤ 15) && comissaoExecutivaConforme (b :: r)
  | _ => true

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Representation by letter is valid: the
instrument is used for the first time and, if an executive committee exists, an executive director is not
represented by a non-executive one (n.º 5). -/
def representacaoValida (usosAnteriores : Nat) (existeComissaoExecutiva representadoExecutivo
    representanteExecutivo : Bool) : Bool :=
  usosAnteriores = 0 && !(existeComissaoExecutiva && representadoExecutivo && !representanteExecutivo)

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Valid resolution of the board: quorum of n.º 3
and majority of votes cast by present or represented directors, with casting vote (n.º 7). -/
def deliberacaoConselho (membros presentes aFavor contra : Nat) (votoPresidente : Option Bool) : Bool :=
  quorum membros presentes && deliberacaoAprovada aFavor contra votoPresidente

/-- Two consecutive unjustified absences in the list. -/
def duasSeguidas : List Bool → Bool
  | true :: true :: _ => true
  | _ :: r => duasSeguidas r
  | [] => false

/-- Source: DL 137-A/2009 [anexo] art. 11 n.º 8 (vigor 1900-01-01). Within one year from designation, two
consecutive or four interpolated unjustified absences allow the board to declare definitive absence. -/
def podeDeclararFaltaDefinitiva (faltasInjustificadas : List Bool) : Bool :=
  duasSeguidas faltasInjustificadas || 4 ≤ faltasInjustificadas.count true

theorem tres_interpoladas_nao_bastam :
    podeDeclararFaltaDefinitiva [true, false, true, false, true] = false := by decide

theorem empate_sem_presidente_rejeita (n : Nat) : deliberacaoAprovada n n none = false := by
  simp [deliberacaoAprovada]

theorem empate_presidente_decide (n : Nat) (v : Bool) :
    deliberacaoAprovada n n (some v) = v := by
  cases v <;> simp [deliberacaoAprovada]

/-! ## Anexo art. 14-16 — conselho fiscal -/

structure MembroFiscal where
  cursoSuperiorAdequado : Bool
  conhecimentosAuditoriaContabilidade : Bool
  independente : Bool

/-- Source: DL 137-A/2009 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Composition: exactly three members designated
by joint order, one of them president; at least one qualified independent member (n.º 3). -/
def conselhoFiscalConforme (membros : List MembroFiscal) (despachoConjunto : Bool) : Bool :=
  membros.length = 3 && despachoConjunto &&
  membros.any (fun m => m.cursoSuperiorAdequado && m.conhecimentosAuditoriaContabilidade && m.independente)

/-- Matters on which the conselho fiscal must give an opinion or act. -/
inductive Materia
  | subscricaoParticipacoes              -- n.º 2 g)
  | imovel (previstoNoOrcamento : Bool)  -- n.º 2 h)
  | emprestimo (valor capital : Cents)   -- n.º 2 i)
  | relatorioEContas                     -- n.º 2 d)

/-- Source: DL 137-A/2009 [anexo] art. 15 n.º 2 i) (vigor 2012-03-15). Whether the opinion of the conselho fiscal is
required: g) participations, h) immovables not in approved budgets, i) loans above 50 % of capital, d) accounts. -/
def exigeParecerFiscal : Materia → Bool
  | .subscricaoParticipacoes => true
  | .imovel previsto => !previsto
  | .emprestimo valor capital => decide (2 * valor > capital)
  | .relatorioEContas => true

/-- Source: DL 137-A/2009 [anexo] art. 15 n.º 2 a) (vigor 2012-03-15). Bookkeeping examined at least monthly. -/
def exameEscrituracaoConforme (examesNoMes : Nat) : Bool := 1 ≤ examesNoMes

theorem emprestimo_metade_sem_parecer (c : Cents) : exigeParecerFiscal (.emprestimo c (2 * c)) = false := by
  simp [exigeParecerFiscal]

/-- Source: DL 137-A/2009 [anexo] art. 16 n.º 1 (vigor 1900-01-01). At least one meeting every quarter. -/
def reunioesFiscalConformes (reunioesPorTrimestre : List Nat) : Bool := reunioesPorTrimestre.all (1 ≤ ·)

/-- Source: DL 137-A/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Notice of at least five days, three if urgent. -/
def convocatoriaFiscalValida (antecedenciaDias : Nat) (urgencia : Bool) : Bool :=
  decide ((if urgencia then 3 else 5) ≤ antecedenciaDias)

/-- Source: DL 137-A/2009 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Majority of votes, president's casting vote
(also anexo art. 14 n.º 4). -/
def deliberacaoFiscal (aFavor contra : Nat) (votoPresidente : Option Bool) : Bool :=
  deliberacaoAprovada aFavor contra votoPresidente

/-! ## Anexo art. 17 — ROC -/

/-- Source: DL 137-A/2009 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Designation of the ROC valid only on a proposal
of the conselho fiscal and by joint order; returns the end of its three-year mandate (n.º 2). -/
def designacaoROC (propostaConselhoFiscal despachoConjunto : Bool) (inicio : Date) : Option Date :=
  if propostaConselhoFiscal && despachoConjunto then some (fimMandato inicio) else none

/-! ## Anexo art. 19 — conselho consultivo -/

/-- Source: DL 137-A/2009 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Base composition: 2 government representatives,
IMTT, AMT Lisboa, AMT Porto, workers' representative. -/
def membrosBaseConsultivo : Nat := 2 + 1 + 1 + 1 + 1

/-- Source: DL 137-A/2009 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Co-optation: reasoned resolution by absolute
majority of the members (not merely of those present). -/
def cooptacaoValida (membros votosAFavor : Nat) (fundamentada : Bool) : Bool :=
  fundamentada && decide (2 * votosAFavor > membros)

theorem cooptacao_base_exige_quatro (v : Nat) :
    cooptacaoValida membrosBaseConsultivo v true = true ↔ 4 ≤ v := by
  simp [cooptacaoValida, membrosBaseConsultivo]; omega

/-- Source: DL 137-A/2009 [anexo] art. 19 n.º 5 (vigor 1900-01-01). At least two meetings a year; simple majority
with casting vote; convened at least five days ahead with date, time, place and agenda (n.º 6). -/
def consultivoConforme (reunioesNoAno antecedenciaDias : Nat) (convocatoriaCompleta : Bool) : Bool :=
  2 ≤ reunioesNoAno && 5 ≤ antecedenciaDias && convocatoriaCompleta

/-- Source: DL 137-A/2009 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Simple majority, president's casting vote. -/
def deliberacaoConsultivo (aFavor contra : Nat) (votoPresidente : Option Bool) : Bool :=
  deliberacaoAprovada aFavor contra votoPresidente

/-- Source: DL 137-A/2009 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Three-year mandate of consultative members. -/
def fimMandatoConsultivo (inicio : Date) : Date := fimMandato inicio

/-! ## Anexo art. 30 — legal reserve -/

/-- Source: DL 137-A/2009 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Legal reserve rate: 5 % (milli-percent). -/
def taxaReservaLegal : Rate := 5000

/-- Source: DL 137-A/2009 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Mandatory legal reserve on a year's profit
(none on zero profit or a loss), rounded down to the cent. -/
def reservaLegal (lucro : Cents) : Cents :=
  if lucro ≤ 0 then 0 else scaled lucro taxaReservaLegal / 100000

/-- Source: DL 137-A/2009 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Covering a year's losses is a permitted use of
the legal reserve. -/
def usoReservaPermitido (cobrePrejuizos : Bool) : Bool := cobrePrejuizos

theorem reserva_entre_zero_e_lucro (l : Cents) : 0 ≤ reservaLegal l ∧ reservaLegal l ≤ max l 0 := by
  unfold reservaLegal scaled taxaReservaLegal
  simp only [Cents, Rate] at *
  split <;> omega

theorem reserva_monotona (a b : Cents) (h : a ≤ b) : reservaLegal a ≤ reservaLegal b := by
  unfold reservaLegal scaled taxaReservaLegal
  simp only [Cents, Rate] at *
  split <;> split <;> omega

end Law.Acts.DL_137_A_2009.P007
