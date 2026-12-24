import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 34/2013 (private security) — batch 001

## Formalized
Arts. 7 and 8 (security measures and systems; value thresholds; areas), 11 (alarm devices), 22 (requirements of the
personnel and directors), 24 n.ºs 4 to 6 (fit / unfit and appeal), 27 (professional card), 31 (video surveillance),
32 (carrying of arms), 33 (dogs), 34 (other technical means), 37 (special duties and their deadlines), 38 (activity
record and contracts), 41 (company requirements, minimum share capital), 43 (application for an alvará), 47, 48, 49 and
50 (requirements for alvará, licença, consultancy and training authorisations), 51 (content and validity), 52 (renewal),
53 (suspension, cancellation and lapse).

## Modelling choices
* Money is in cents (`Cents`), thresholds with "superior a" are strict and "não inferior a" / "capital mínimo" are `≤`.
* The letters a) to f) of n.º 1 of art. 3 (the kinds of private-security service) are not in this batch; they are the
  constructors `Servico.a` ... `Servico.f`. Which of them a company provides is an input.
* Facts the statute leaves to the competent authority (risk assessment, adequacy of premises, "motivo", hearing of the CSP)
  are `Bool` inputs.
* Periods the statute writes in "dias úteis" are given as the number of working days already
  elapsed. The periods of arts. 24, 37 n.º 2 f), 43 and 47 to 50 run on `calendario`, and months use
  `Law.Prazos.addMonths`.
* Documents and acts that the statute leaves to a portaria or despacho (technical requirements, models, forms) are not
  modelled; where a ceiling is fixed ("montante não superior a") it is a predicate on the amount fixed.

## Readings
* Arts. 24 n.º 5 and 43 n.º 4: the 30 days belong to an administrative procedure and the text does
  not say «seguidos», as arts. 47 to 50 do: working days, by the Código do Procedimento
  Administrativo, art. 87 c) (`fimDiasUteis`). The other reading: consecutive days.
* Arts. 47 to 50: «dias seguidos» only takes away the suspension on Saturdays, Sundays and holidays
  of art. 87 c). An end on a day on which the service is closed still passes to the next working
  day, by art. 87 f) (`fimDiasSeguidos`). The other reading: nothing of art. 87 applies, and the
  period ends on the day itself.
* Arts. 47 n.º 5, 48 n.º 3, 49 n.º 3 and 50 n.º 3: the 90 days and their extension are read as one
  period of 180 days. The other reading: two periods of 90 days, and the end of each passes to the
  next working day. Notified on 5 January 2025, the one period ends on 4 July and the two on 7 July.
* Art. 37 n.º 2 f): the eight days are a duty to report, outside any procedure. By the Código Civil,
  art. 279 d) and e), they are one week, and an end on a Sunday or holiday passes. The other
  reading: eight working days, by the Código do Procedimento Administrativo.
* Art. 8 n.º 1 d): the proviso "desde que assegurado o contacto com as forças de segurança" is read as applying to both
  the own and the outsourced control centre.
* Art. 8 n.º 2: the exclusion of commercial surfaces with a useful sales area under 2 000 m² is read as removing them
  from the national accumulated sales area (`areaVendaAcumulada`).
* Art. 22 n.º 1 d): "pena de prisão superior a 3 anos" is read as the maximum abstract penalty; a judicial
  rehabilitation cancels the impediment. Art. 22 n.º 1 e) and f): a person who "exerce ou exerceu" within the three
  preceding years is impeded; exactly three years ago is read as no longer "nos três anos precedentes".
* Art. 22 n.º 3 against n.º 1: the director of security is also a "funcionário com funções de direção"; the narrower
  list of n.º 3 is read as the specific rule (it omits b) and e)), and `diretor_leitura_difere` shows how the two
  readings differ.
* Art. 24 n.º 6: "no prazo que lhe for fixado" replaces the six months.
* Arts. 27 and 51 n.º 7: five years run from the issue date and the document is valid through the day with the same
  date five years later (`addMonths _ 60`).
* Art. 31 n.º 2: recordings are kept for 30 days and destroyed within 48 hours after that, so destruction earlier than
  30 days is read as non-compliant too.
* Art. 32 n.º 3: "anual" is read as twelve months.
* Art. 41 n.º 2: a company providing several services needs the highest of the minimum capitals.
* Art. 52 n.º 1: the request may be made on any day from 90 days before expiry up to and including
  the day of expiry, even if that is a Sunday, because the text ties it to the «termo da sua
  validade» and not to a period. The other reading: the last day passes to the next working day.

## Findings
* `art47_n5_ref`: art. 47 n.º 5 has the wrong reference. It lets «O prazo para entrega dos elementos
  referidos no número anterior» be extended, but the number before is n.º 4 (insurance conditions
  fixed by portaria), with no elements to deliver and no deadline; the elements and the «prazo de 90
  dias seguidos» are in n.º 3. Arts. 48 n.º 3, 49 n.º 3 and 50 n.º 3 have the same clause with the
  right number. Only the reference is wrong: n.º 5 is read as n.º 3 and the deadline can be
  extended, up to 180 days. The theorem compares that with the printed reference, whose result is
  not claimed as an effect.

## Left out
Art. 7 n.ºs 2 (as a rule: only the 180-day limit is encoded), art. 8 n.ºs 7 (portaria), art. 11
n.ºs 2 and 5 (content of the communication; portaria), art. 22 n.ºs 5, 6 (idoneidade checked by
PSP, open-textured), art. 24 n.ºs 1 to 3 (portaria and despacho), art. 27 n.º 8, art. 31 n.ºs 3,
6, 8, 10, art. 32 n.ºs 1 and 5, art. 33 n.ºs 2 and 5, art. 34 n.ºs 2 and 3, art. 37 n.º 1 a) b)
c) g) j) and n.º 2 a) c) g), n.º 5, art. 43 n.ºs 2 and 3, art. 47 n.ºs 1, 4, 7, 8, the release of
the caução (arts. 47 n.º 3 b), 48 n.º 2 b), 49 n.º 2 b) and 50 n.º 2 b)), art. 51 n.ºs 4, 5, 8,
art. 53 n.º 4. The date on which the title is issued («A não emissão de alvará no prazo previsto»):
the four lapses of arts. 47 to 50 do not receive it, and are for a title not issued by `hoje`. -/

namespace Law.Acts.Lei_34_2013.P001

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-- The last of `dias` working days after `inicio`.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- The last of `dias` «dias seguidos» after `inicio`, or the next working day. `cpaEnd` has the
option `true` for the periods of more than six months of art. 87 d); here it is the statute itself
that makes the days consecutive.
Source: DL 4/2015 [anexo] art. 87 b), f) (vigor 1900-01-01). -/
def fimDiasSeguidos (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays dias)

/-- The kinds of private-security service, by the letters a) to f) of n.º 1 of art. 3 (not in this batch). -/
inductive Servico | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-! ## Art. 7 -/

/-- Source: Lei 34/2013 [decreto] art. 7 n.º 1 (vigor 2019-09-06). Transporting coins, notes, funds, securities,
precious metals or works of art worth more than 15 000 euros makes it compulsory to use the public authority or an
entity authorised to provide the valuables-transport service. -/
def transporteExigeEntidadeAutorizada (valor : Cents) : Bool := decide (eur 15000 < valor)

/-- Source: Lei 34/2013 [decreto] art. 7 n.º 1 (vigor 2019-09-06). The company complies: below the threshold nothing
is required, above it the transport is done by the authority or an authorised entity. -/
def cumpreTransporte (valor : Cents) (usouAutoridadeOuEntidadeAutorizada : Bool) : Bool :=
  !transporteExigeEntidadeAutorizada valor || usouAutoridadeOuEntidadeAutorizada

/-- Source: Lei 34/2013 [decreto] art. 7 n.ºs 2 and 3 (vigor 2019-09-06). Security measures may be imposed on an entity
by despacho of the Minister of Internal Administration only if the police threat assessment finds a risk, and only for
a limited period of at most 180 days. -/
def medidasTemporariasAdmissiveis (avaliacaoAmeacaIndicaRisco despachoMAI : Bool) (duracaoDias : Nat) : Bool :=
  avaliacaoAmeacaIndicaRisco && despachoMAI && decide (duracaoDias ≤ 180)

/-- Source: Lei 34/2013 [decreto] art. 7 n.º 4 (vigor 2019-09-06). A contract of a critical-infrastructure body, the
Banco de Portugal or the Imprensa Nacional-Casa da Moeda must carry special security measures when it involves access to
security areas, the production of banknotes and coins, or security equipment and its installation. -/
def contratoExigeMedidasEspeciais (entidadeAbrangida acessoAreasSeguranca producaoNotasMoedas materialEquipamentoSeguranca : Bool) : Bool :=
  entidadeAbrangida && (acessoAreasSeguranca || producaoNotasMoedas || materialEquipamentoSeguranca)

/-- Source: Lei 34/2013 [decreto] art. 7 n.º 5 (vigor 2019-09-06). Secrecy is due on the technical elements of such
contracts, except for what legal publicity or inspection requires. -/
def sigiloDevido (elementoTecnico exigidoPorPublicitacaoOuInspecao : Bool) : Bool :=
  elementoTecnico && !exigidoPorPublicitacaoOuInspecao

/-- Source: Lei 34/2013 [decreto] art. 7 n.º 6 (vigor 2019-09-06). Where possible the procedures for such contracts are
separated from those that need no special measures. -/
def deveAutonomizarProcedimento (contratoComMedidasEspeciais autonomizacaoPossivel : Bool) : Bool :=
  contratoComMedidasEspeciais && autonomizacaoPossivel

theorem medidas_max_180 (r d : Bool) (n : Nat) (h : medidasTemporariasAdmissiveis r d n = true) : n ≤ 180 := by
  simp [medidasTemporariasAdmissiveis] at h
  exact h.2

/-! ## Art. 8 -/

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 6 (vigor 2019-09-06). Video surveillance is compulsory
under n.ºs 1 to 4 unless the Minister dispensed it by despacho. -/
def videovigilanciaExigida (despachoDispensa : Bool) : Bool := !despachoDispensa

/-- What an institution does to meet the security duties of art. 8 n.º 1 (credit institutions and financial companies). -/
structure Sistema8_1 where
  departamentoCentral : Bool          -- a) central security department, directly under the executive body
  diretorComFormacaoEspecifica : Bool -- a) its director has the specific security-director training
  videovigilancia : Bool
  dispositivos : Bool
  centralPropria : Bool               -- d) own control centre
  centralAlvaraC : Bool               -- d) or outsourced to a company holding the alvará of the letter c) kind
  contactoForcas : Bool               -- d) contact with the security forces is assured
  recursoEntidadeAutorizada : Bool    -- e) uses the authority or an authorised entity for valuables
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 1 (vigor 2019-09-06). Credit institutions and financial companies must have
a central security department with a trained director, video surveillance, protection devices, a control centre (own or
through a licensed company, with contact to the security forces assured) and, when the value at stake exceeds 25 000
euros, use the authority or an authorised entity. -/
def cumpreInstituicaoCredito (s : Sistema8_1) (valorEmCausa : Cents) (despachoDispensa : Bool) :
    Bool :=
  s.departamentoCentral && s.diretorComFormacaoEspecifica &&
  (!videovigilanciaExigida despachoDispensa || s.videovigilancia) && s.dispositivos &&
  (s.centralPropria || s.centralAlvaraC) && s.contactoForcas &&
  (decide (valorEmCausa ≤ eur 25000) || s.recursoEntidadeAutorizada)

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 2 (vigor 2019-09-06). A commercial complex is covered when its gross
lettable area is at least 20 000 m², except specialised "retail park" formats. -/
def conjuntoComercialAbrangido (areaBrutaLocavelM2 : Nat) (retailPark : Bool) : Bool :=
  decide (20000 ≤ areaBrutaLocavelM2) && !retailPark

/-- Accumulated national sales area (m²) of an entity: surfaces with a useful sales area under 2 000 m² are excluded. -/
def areaVendaAcumulada (areasUteisDeVenda : List Nat) : Nat :=
  (areasUteisDeVenda.filter (fun a => 2000 ≤ a)).foldl (· + ·) 0

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 2 (vigor 2019-09-06). A large-surface entity is covered when its accumulated
national sales area, leaving out surfaces with less than 2 000 m² of useful sales area, is at least 30 000 m². -/
def grandeSuperficieAbrangida (areasUteisDeVenda : List Nat) : Bool :=
  decide (30000 ≤ areaVendaAcumulada areasUteisDeVenda)

/-- What a commercial entity does for art. 8 n.º 2. -/
structure Sistema8_2 where
  responsavelComFormacaoDiretor : Bool
  videovigilancia : Bool
  dispositivos : Bool
  centralPropria : Bool
  centralAlvaraC : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 2 (vigor 2019-09-06). Covered commercial entities need a trained security
manager, video surveillance, protection devices and a control centre (own or by a licensed company). -/
def cumpreEntidadeComercial (s : Sistema8_2) (despachoDispensa : Bool) : Bool :=
  s.responsavelComFormacaoDiretor &&
  (!videovigilanciaExigida despachoDispensa || s.videovigilancia) && s.dispositivos &&
  (s.centralPropria || s.centralAlvaraC)

/-- The kinds of establishment of art. 8 n.ºs 3 and 4. -/
inductive Estabelecimento | metaisPreciososOuObrasArte | farmacia | postoCombustivel
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 8 n.ºs 3 and 4 (vigor 2019-09-06). Establishments showing, buying or selling
precious metals and works of art, and pharmacies and fuel stations, must have at least video surveillance and
protection devices. -/
def cumpreMinimoEstabelecimento (_e : Estabelecimento)
    (videovigilancia dispositivos despachoDispensa : Bool) : Bool :=
  (!videovigilanciaExigida despachoDispensa || videovigilancia) && dispositivos

/-- A pharmacy without video surveillance complies only if the despacho dispensed it. -/
example : cumpreMinimoEstabelecimento .farmacia false true true = true ∧
    cumpreMinimoEstabelecimento .farmacia false true false = false := by decide

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 5 (vigor 2019-09-06). The control centre may double as the fire-safety post
if the technical requirements of the fire regime are met. -/
def centralPodeSerPostoSegurancaIncendio (cumpreRequisitosTecnicosIncendio : Bool) : Bool := cumpreRequisitosTecnicosIncendio

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 8 (vigor 2019-09-06). The owner of the premises cannot oppose adaptation works
unless they may cause structural or stability risks. -/
def proprietarioPodeOporseObras (riscoEstruturalOuEstabilidade : Bool) : Bool := riscoEstruturalOuEstabilidade

/-- Adding a small surface (under 2 000 m²) does not change the accumulated area. -/
theorem small_surface_ignored (l : List Nat) (a : Nat) (h : a < 2000) :
    areaVendaAcumulada (a :: l) = areaVendaAcumulada l := by
  simp [areaVendaAcumulada, List.filter, show ¬ (2000 ≤ a) by omega]

/-- Cliff of art. 8 n.º 2 under the reading above: 1 999 m² surfaces never count, however many there are, while one single
surface of 2 000 m² counts in full. -/
theorem many_small_surfaces_not_covered (n : Nat) :
    grandeSuperficieAbrangida (List.replicate n 1999) = false := by
  have : areaVendaAcumulada (List.replicate n 1999) = 0 := by
    induction n with
    | zero => rfl
    | succ k ih => rw [List.replicate_succ, small_surface_ignored _ _ (by omega)]; exact ih
  simp [grandeSuperficieAbrangida, this]

/-! ## Art. 11 -/

/-- Source: Lei 34/2013 [decreto] art. 11 n.º 1 (vigor 2019-09-06). An alarm installed in a building with a siren audible
from outside or with a panic button must be communicated and registered with the local police. -/
def alarmeSujeitoAComunicacao (sireneAudivelExterior botaoPanico : Bool) : Bool := sireneAudivelExterior || botaoPanico

/-- Source: Lei 34/2013 [decreto] art. 11 n.º 1 (vigor 2019-09-06). The communication is on time when made within five
working days after the assembly. -/
def comunicacaoAlarmeAtempada (diasUteisAposMontagem : Nat) : Bool := decide (diasUteisAposMontagem ≤ 5)

/-- Source: Lei 34/2013 [decreto] art. 11 n.º 3 (vigor 2019-09-06). Only an alarm with a siren audible from outside creates
the duty to be at the place and reset the alarm within two hours of the police communication. -/
def deveComparecerEmDuasHoras (sireneAudivelExterior : Bool) : Bool := sireneAudivelExterior

/-- Source: Lei 34/2013 [decreto] art. 11 n.º 3 (vigor 2019-09-06). The user (or the persons named) attended and reset the
alarm within two hours from the police communication. -/
def comparecenciaAtempada (sireneAudivelExterior : Bool) (horasDesdeComunicacaoPolicial : Nat) : Bool :=
  !deveComparecerEmDuasHoras sireneAudivelExterior || decide (horasDesdeComunicacaoPolicial ≤ 2)

/-- Source: Lei 34/2013 [decreto] art. 11 n.º 4 (vigor 2019-09-06). The alarm user is whoever has possession of the
protected space and enjoys it, whatever the title or contract. -/
def eUtilizadorAlarme (temPosse usufrui : Bool) : Bool := temPosse && usufrui

/-- A panic-button-only alarm has to be communicated but creates no two-hour duty. -/
theorem botao_sem_dever_de_comparecer :
    alarmeSujeitoAComunicacao false true = true ∧ deveComparecerEmDuasHoras false = false := by decide

/-! ## Art. 22 -/

/-- The facts about a person that the requirements of art. 22 n.º 1 look at. -/
structure Pessoa where
  cidadaoPortugues : Bool
  cidadaoUEouEEE : Bool
  lusofonoComReciprocidade : Bool
  escolaridadeObrigatoria : Bool
  plenaCapacidadeCivil : Bool
  condenadoCrimeDoPrimeiroGrupo : Bool   -- the crimes listed in d)
  condenadoCrimeDolosoPenaMaxAnos : Nat  -- longest maximum penalty (years) of a wilful crime of conviction; 0 if none
  reabilitado : Bool                      -- judicial rehabilitation
  gerenteOuAdminDeEntidadeCondenada : Bool
  contraordMuitoGravesEntidade : Nat      -- very serious contraordenações of that entity in the 3 preceding years
  contraordFiscaisGravesEntidade : Nat    -- the same, serious fiscal ones, also in those 3 years
  anosDesdeFiscalizacao : Option Nat      -- none = never; some k = ended k years ago (0 = still)
  sancionadoComSeparacaoDeServico : Bool
  concluiu12Ano : Bool
  titularCursoSuperior : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 a) (vigor 2019-09-06). Nationality: Portuguese, of an EU or EEA State, or
(with reciprocity) of a Portuguese-speaking State. -/
def reqNacionalidade (p : Pessoa) : Bool := p.cidadaoPortugues || p.cidadaoUEouEEE || p.lusofonoComReciprocidade

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 d) (vigor 2019-09-06). No final conviction for the listed crimes, or for
another wilful crime punishable with more than 3 years of prison, unless judicially rehabilitated. -/
def reqSemCondenacao (p : Pessoa) : Bool :=
  p.reabilitado || !(p.condenadoCrimeDoPrimeiroGrupo || decide (3 < p.condenadoCrimeDolosoPenaMaxAnos))

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 e) (vigor 2019-09-06). Not manager or administrator (now or before) of an
entity convicted in the three preceding years of three very serious contraordenações or three serious fiscal ones. -/
def reqSemGerenciaDeEntidadeCondenada (p : Pessoa) : Bool :=
  !(p.gerenteOuAdminDeEntidadeCondenada && (decide (3 ≤ p.contraordMuitoGravesEntidade) || decide (3 ≤ p.contraordFiscaisGravesEntidade)))

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 f) (vigor 2019-09-06). Not exercising nor having exercised, in the three
preceding years, a supervisory role over private security. -/
def reqSemFiscalizacao (p : Pessoa) : Bool :=
  match p.anosDesdeFiscalizacao with
  | none => true
  | some k => decide (3 ≤ k)

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 g) (vigor 2019-09-06). Not sanctioned with separation from service or an
expulsive penalty from the armed forces, intelligence services or security forces. -/
def reqSemSeparacao (p : Pessoa) : Bool := !p.sancionadoComSeparacaoDeServico

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 1 (vigor 2019-09-06). Directors, managers and all staff with direction,
supervision or chief functions of a security company must satisfy all of a) to g) at all times. -/
def cumpreDirigente (p : Pessoa) : Bool :=
  reqNacionalidade p && p.escolaridadeObrigatoria && p.plenaCapacidadeCivil && reqSemCondenacao p &&
  reqSemGerenciaDeEntidadeCondenada p && reqSemFiscalizacao p && reqSemSeparacao p

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 2 (vigor 2019-09-06). Surveillance staff must satisfy a) to d), f) and g)
(not e). -/
def cumpreVigilancia (p : Pessoa) : Bool :=
  reqNacionalidade p && p.escolaridadeObrigatoria && p.plenaCapacidadeCivil && reqSemCondenacao p &&
  reqSemFiscalizacao p && reqSemSeparacao p

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 3 (vigor 2019-09-06). The security director, the self-protection manager and
the security coordinator must satisfy a), c), d), f), g) and have completed the 12th year or equivalent. -/
def cumpreDiretorSeguranca (p : Pessoa) : Bool :=
  reqNacionalidade p && p.plenaCapacidadeCivil && reqSemCondenacao p && reqSemFiscalizacao p && reqSemSeparacao p &&
  p.concluiu12Ano

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 4 (vigor 2019-09-06). Security trainers must satisfy c), d), e) and have
completed the 12th year or equivalent. -/
def cumpreFormador (p : Pessoa) : Bool :=
  p.plenaCapacidadeCivil && reqSemCondenacao p && reqSemGerenciaDeEntidadeCondenada p && p.concluiu12Ano

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 4 (vigor 2019-09-06). Training managers and pedagogical coordinators of
training entities must satisfy c), d), e) and hold a higher-education degree. -/
def cumpreGestorFormacao (p : Pessoa) : Bool :=
  p.plenaCapacidadeCivil && reqSemCondenacao p && reqSemGerenciaDeEntidadeCondenada p && p.titularCursoSuperior

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 7 (vigor 2019-09-06). Specific requirements of the profession: physical,
mental and psychological aptitude (annexes I and II) and a passed training course (or an equivalent EU/EEA one). -/
def reqEspecificosProfissao (aptidaoFisicaMentalPsicologica formacaoComAproveitamento : Bool) : Bool :=
  aptidaoFisicaMentalPsicologica && formacaoComAproveitamento

/-- Source: Lei 34/2013 [decreto] art. 22 n.ºs 8 and 9 (vigor 2019-09-06). Directors of security, self-protection
managers and security coordinators must have passed the course set by portaria (or an equivalent EU course). -/
def reqCursoDiretorOuCoordenador (cursoComAproveitamentoOuEquivalente : Bool) : Bool := cursoComAproveitamentoOuEquivalente

/-- The functions an EU national may perform in Portugal under art. 22 n.º 10. -/
inductive FuncaoUE | diretorOuAutoprotecao | coordenador | vigilancia
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 10 (vigor 2019-09-06). An EU national authorised in his State may act as
security director/self-protection manager (n.ºs 3 and 8), coordinator (n.ºs 3 and 9) or surveillance (n.ºs 2 and 7) once
he proves the corresponding requirements. -/
def cumpreNacionalUE (f : FuncaoUE) (p : Pessoa) (habilitadoNoEstadoOrigem curso aptidao formacao : Bool) : Bool :=
  habilitadoNoEstadoOrigem &&
  match f with
  | .diretorOuAutoprotecao => cumpreDiretorSeguranca p && reqCursoDiretorOuCoordenador curso
  | .coordenador => cumpreDiretorSeguranca p && reqCursoDiretorOuCoordenador curso
  | .vigilancia => cumpreVigilancia p && reqEspecificosProfissao aptidao formacao

/-- Source: Lei 34/2013 [decreto] art. 22 n.º 11 (vigor 2019-09-06). EU/EEA nationals need sufficient Portuguese to act as
surveillance staff, security director, security coordinator or trainer. -/
def exigeLinguaPortuguesa (funcao : Bool) (nacionalDeOutroEstado : Bool) : Bool := funcao && nacionalDeOutroEstado

/-- Whoever satisfies the manager list also satisfies the surveillance list. -/
theorem dirigente_implica_vigilancia (p : Pessoa) : cumpreDirigente p = true → cumpreVigilancia p = true := by
  simp only [cumpreDirigente, cumpreVigilancia]
  intro h
  simp_all

/-- Two readings of n.º 3 against n.º 1 differ: there is a person who satisfies the specific list of n.º 3 but not the
list of n.º 1 (he never finished compulsory schooling and is the manager of a convicted entity, yet holds the 12th
year). Whether a security director with direction functions must also satisfy n.º 1 decides his eligibility. -/
theorem diretor_leitura_difere :
    ∃ p : Pessoa, cumpreDiretorSeguranca p = true ∧ cumpreDirigente p = false :=
  ⟨⟨true, false, false, false, true, false, 0, false, true, 3, 0, none, false, true, false⟩, by decide⟩

/-- A final conviction for a listed crime keeps a person out of every role that has d), unless rehabilitated. -/
theorem condenado_nao_cumpre (p : Pessoa) (h1 : p.condenadoCrimeDoPrimeiroGrupo = true) (h2 : p.reabilitado = false) :
    cumpreDirigente p = false ∧ cumpreVigilancia p = false ∧ cumpreDiretorSeguranca p = false ∧
    cumpreFormador p = false ∧ cumpreGestorFormacao p = false := by
  simp [cumpreDirigente, cumpreVigilancia, cumpreDiretorSeguranca, cumpreFormador, cumpreGestorFormacao,
    reqSemCondenacao, h1, h2]

/-! ## Art. 24 -/

/-- Source: Lei 34/2013 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Surveillance staff declared unfit may appeal within 30
days after the medical certificate or the psychological certificate is issued. -/
def recursoInaptidaoAtempado (emissao recurso : Date) : Bool :=
  decide (recurso ≤ fimDiasUteis emissao 30)

/-- Certificate issued on Monday, 6 January 2025: the appeal may be filed until 17 February. -/
example : recursoInaptidaoAtempado ⟨2025, 1, 6⟩ ⟨2025, 2, 17⟩ = true ∧
    recursoInaptidaoAtempado ⟨2025, 1, 6⟩ ⟨2025, 2, 18⟩ = false := by decide +kernel

/-- Source: Lei 34/2013 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Staff declared unfit by the medical board or by the
Direção Nacional da PSP may ask for a new evaluation after six months, or after the period fixed for them. -/
def podeRequererNovaAvaliacao (mesesDesdeInaptidao : Nat) (prazoFixadoMeses : Option Nat) : Bool :=
  match prazoFixadoMeses with
  | none => decide (6 ≤ mesesDesdeInaptidao)
  | some m => decide (m ≤ mesesDesdeInaptidao)

/-- Source: Lei 34/2013 [decreto] art. 24 n.º 4 (vigor 1900-01-01). The certificates state "Apto" or "Inapto"; staff is
fit for the profession only with both certificates "Apto". -/
def aptoParaVigilancia (atestadoMedicoApto certificadoPsicologicoApto : Bool) : Bool :=
  atestadoMedicoApto && certificadoPsicologicoApto

/-! ## Art. 27 -/

/-- Source: Lei 34/2013 [decreto] art. 27 n.º 1 (vigor 2019-09-06). The professional card is valid for five years from
issue; the last day of validity. -/
def fimValidadeCartao (emissao : Date) : Date := addMonths emissao 60

/-- Source: Lei 34/2013 [decreto] art. 27 n.º 1 (vigor 2019-09-06). The card is valid on `hoje` when it is not after
the end of the five years. -/
def cartaoValido (emissao hoje : Date) : Bool := decide (hoje ≤ fimValidadeCartao emissao)

/-- Source: Lei 34/2013 [decreto] art. 27 n.º 3 (vigor 2019-09-06). Renewal needs an updating course (or equivalent) and
a new check of the requirements and incompatibilities. -/
def renovacaoCartaoPossivel (cursoAtualizacao requisitosVerificados : Bool) : Bool := cursoAtualizacao && requisitosVerificados

/-- Source: Lei 34/2013 [decreto] art. 27 n.º 4 (vigor 2019-09-06). Surveillance staff not bound to an employer may not use,
show or identify themselves with the card in any circumstance. -/
def podeUsarCartao (vinculadoAEntidadePatronal : Bool) : Bool := vinculadoAEntidadePatronal

/-! ## Art. 31 -/

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 1 (vigor 2019-09-06). Holders of an alvará or licença for the services of the
kinds a), c) or d) may use video surveillance to protect people and goods, respecting constitutionally protected rights,
and must register the system with the Direção Nacional da PSP. -/
def podeUsarVideovigilancia (titularAlvaraOuLicenca : Bool) (servico : Servico) (direitosRessalvados registadoNaPSP : Bool) : Bool :=
  titularAlvaraOuLicenca && (servico == .a || servico == .c || servico == .d) && direitosRessalvados && registadoNaPSP

/-- Retention limit in hours: 30 days plus up to 48 hours to destroy. -/
def limiteConservacaoHoras : Nat := 30 * 24 + 48

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 2 (vigor 2019-09-06). Recordings are kept for 30 days from capture and then
destroyed within 48 hours: a recording is compliantly destroyed after at least 30 days and at most 30 days + 48 hours. -/
def destruicaoConforme (horasAteDestruicao : Nat) : Bool :=
  decide (30 * 24 ≤ horasAteDestruicao) && decide (horasAteDestruicao ≤ limiteConservacaoHoras)

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 2 (vigor 2019-09-06). A recording that is older than the limit and still
kept violates the rule. -/
def conservacaoExcessiva (horasDesdeCaptacao : Nat) : Bool := decide (limiteConservacaoHoras < horasDesdeCaptacao)

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 4 (vigor 2019-09-06). Handing over or copying recordings is prohibited; they
may be used only under criminal procedure law. -/
def cessaoOuCopiaPermitida (nosTermosDoProcessoPenal : Bool) : Bool := nosTermosDoProcessoPenal

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 5 (vigor 2019-09-06). The visible notice must carry the video-surveillance
sentence, the authorised security entity with name and alvará or licença, and the controller of the data. -/
def avisoVideovigilanciaCompleto (mencaoProtecao entidadeComNomeEAlvara responsavelTratamento : Bool) : Bool :=
  mencaoProtecao && entidadeComNomeEAlvara && responsavelTratamento

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 7 (vigor 2019-09-06). The system must give security forces direct real-time
access to the images, have an alarm to those forces, and register the accesses with tamper-proof date and hour. -/
def sistemaVideoConforme (acessoDiretoTempoReal alarmeForcas registoAcessosInviolavel : Bool) : Bool :=
  acessoDiretoTempoReal && alarmeForcas && registoAcessosInviolavel

/-- Source: Lei 34/2013 [decreto] art. 31 n.º 9 (vigor 2019-09-06). Recording sound is prohibited unless previously
authorised by the Comissão Nacional de Proteção de Dados. -/
def gravacaoSomPermitida (autorizadaPreviamenteCNPD : Bool) : Bool := autorizadaPreviamenteCNPD

/-- Retention window is 30 to 32 days (720 to 768 hours). -/
theorem destruicao_janela (h : Nat) : destruicaoConforme h = true ↔ 720 ≤ h ∧ h ≤ 768 := by
  simp [destruicaoConforme, limiteConservacaoHoras]

/-! ## Art. 32 -/

/-- Source: Lei 34/2013 [decreto] art. 32 n.º 2 (vigor 2019-09-06). On duty, carrying a weapon is allowed only if
authorised in writing by both the employer and the contracting entity, either being revocable at any time. -/
def portePermitidoEmServico (autEmpregadorEscrita autContratanteEscrita : Bool) : Bool :=
  autEmpregadorEscrita && autContratanteEscrita

/-- Source: Lei 34/2013 [decreto] art. 32 n.º 3 (vigor 2019-09-06). The employer's authorisation is annual, expressly
renewable, individual and states the type of weapon and its technical specifications. -/
def autorizacaoPatronalValida (emissao hoje : Date) (individual tipoEEspecificacoes : Bool) : Bool :=
  individual && tipoEEspecificacoes && decide (hoje ≤ addMonths emissao 12)

/-- Source: Lei 34/2013 [decreto] art. 32 n.º 4 (vigor 2019-09-06). The authorisation is communicated to the Direção
Nacional da PSP as soon as possible and never later than 24 hours. -/
def comunicacaoAutorizacaoArmaAtempada (horas : Nat) : Bool := decide (horas ≤ 24)

/-- With a single missing authorisation, carrying is not allowed. -/
theorem porte_cumulativo (a b : Bool) : portePermitidoEmServico a b = true → a = true ∧ b = true := by
  simp [portePermitidoEmServico]

/-! ## Art. 33 -/

/-- Source: Lei 34/2013 [decreto] art. 33 n.ºs 1 and 3 (vigor 1900-01-01). Holders may use dogs only to accompany duly
qualified surveillance staff, and on duty only if the employer authorised it in writing (revocable). -/
def utilizacaoCaninosPermitida (acompanhaVigilanteHabilitado autorizacaoEscritaEmpregador : Bool) : Bool :=
  acompanhaVigilanteHabilitado && autorizacaoEscritaEmpregador

/-- Source: Lei 34/2013 [decreto] art. 33 n.º 4 (vigor 1900-01-01). An entity using dogs needs a specific civil-liability
insurance with minimum capital of 50 000 euros. -/
def seguroCaninosSuficiente (capital : Cents) : Bool := decide (eur 50000 ≤ capital)

/-! ## Art. 34 -/

/-- Source: Lei 34/2013 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Ballistic-protection vests must be distributed and used
by surveillance staff whenever the risk of the activities justifies it. -/
def devemDistribuirColetes (riscoJustifica : Bool) : Bool := riscoJustifica

/-- Means in the prohibition of art. 34 n.º 4; the flashlight carries its length in centimetres. -/
inductive Meio | algemas | bastoes | cassetetes | lanterna (comprimentoCm : Nat) | equideos | outro
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 34 n.º 4 (vigor 1900-01-01). Handcuffs, batons, truncheons, flashlights longer than
0.30 m and equids may not be used in private-security services. -/
def meioProibido : Meio → Bool
  | .algemas | .bastoes | .cassetetes | .equideos => true
  | .lanterna c => decide (30 < c)
  | .outro => false

/-! ## Art. 37 -/

/-- Holders of the titles the statute lists. -/
inductive Titular | alvara | licenca | autorizacao
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 37 n.ºs 1 to 4 (vigor 2019-09-06). Which special duties bind which holder: n.º 1
alvará and licença; n.º 2 alvará, licença and autorização; n.º 3 alvará and autorização; n.º 4 alvará only. -/
def vinculadoAoNumero (n : Nat) (t : Titular) : Bool :=
  match n, t with
  | 1, .alvara | 1, .licenca => true
  | 2, _ => true
  | 3, .alvara | 3, .autorizacao => true
  | 4, .alvara => true
  | _, _ => false

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 1 f) (vigor 2019-09-06). Admissions of surveillance staff, coordinator and
security director are communicated to the PSP by the start of their activity; contractual terminations within five working
days after the cessation. -/
def admissaoComunicadaAtempada (comunicacao inicioAtividade : Date) : Bool := decide (comunicacao ≤ inicioAtividade)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 1 f) (vigor 2019-09-06). Termination communicated within five working days. -/
def cessacaoComunicadaAtempada (diasUteisAposCessacao : Nat) : Bool := decide (diasUteisAposCessacao ≤ 5)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 1 h) (vigor 2019-09-06). The criminal-record certificate in the individual
file must have been updated within the last year. -/
def registoCriminalAtualizado (mesesDesdeAtualizacao : Nat) : Bool := decide (mesesDesdeAtualizacao ≤ 12)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 2 b) (vigor 2019-09-06). Proof of the caução and the compulsory insurances must
be given within 15 working days after being made, changed or renewed. -/
def provaCaucaoSegurosAtempada (diasUteisAposEvento : Nat) : Bool := decide (diasUteisAposEvento ≤ 15)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 2 d) (vigor 2019-09-06). Changes to the articles of association and of
administrators, managers and others are communicated within 15 working days. -/
def alteracaoPactoComunicadaAtempada (diasUteisAposAlteracao : Nat) : Bool := decide (diasUteisAposAlteracao ≤ 15)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 2 e) (vigor 2019-09-06). Opening or closing of premises is communicated
within 15 working days. -/
def instalacoesComunicadasAtempada (diasUteisAposEvento : Nat) : Bool := decide (diasUteisAposEvento ≤ 15)

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 2 f) (vigor 2019-09-06). Cessation of activity is communicated within eight
days, which are one week (Código Civil, art. 279 d)). -/
def cessacaoAtividadeComunicadaAtempada (cessacao comunicacao : Date) : Bool :=
  decide (comunicacao ≤ Date.ofDays (ccEnd calendario cessacao.toDays 7))

/-- Cessation on Saturday, 25 October 2025: the week ends on 1 November, a holiday, before a Sunday,
and the period passes to Monday, the 3rd. -/
example : cessacaoAtividadeComunicadaAtempada ⟨2025, 10, 25⟩ ⟨2025, 11, 3⟩ = true ∧
    cessacaoAtividadeComunicadaAtempada ⟨2025, 10, 25⟩ ⟨2025, 11, 4⟩ = false := by decide +kernel

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 3 (vigor 2019-09-06). Alvará and autorização holders must show the number on
invoices, correspondence and advertising, and have the complaints book at every branch with public service. -/
def cumpreDeveresN3 (numeroNaFaturacaoCorrespondenciaPublicidade livroReclamacoesEmTodasAsInstalacoes : Bool) : Bool :=
  numeroNaFaturacaoCorrespondenciaPublicidade && livroReclamacoesEmTodasAsInstalacoes

/-- Source: Lei 34/2013 [decreto] art. 37 n.º 4 (vigor 2019-09-06). An alvará holder may not carry on any activity outside
its corporate object or that does not follow from private security. -/
def atividadeAdmissivelAlvara (dentroDoObjetoSocial decorreDaSegurancaPrivada : Bool) : Bool :=
  dentroDoObjetoSocial && decorreDaSegurancaPrivada

/-- A restaurant does not follow from private security, even if the corporate object includes it. -/
example : atividadeAdmissivelAlvara true false = false := by decide

/-- A licença holder is not bound by the n.º 3 and n.º 4 duties. -/
theorem licenca_sem_n3_n4 : vinculadoAoNumero 3 .licenca = false ∧ vinculadoAoNumero 4 .licenca = false := by decide

/-! ## Art. 38 -/

/-- The elements of the activity record (n.º 1 a) to h)). -/
inductive Elemento | cliente | numeroContrato | tipoServico | inicioETermo | locais | horario | meiosHumanos | sistemasTecnicos
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 38 n.ºs 1 and 2 (vigor 2019-09-06). The activity record must contain at least the
eight elements; holders of a self-protection licence are excused from a) to e) (client, contract number, type of service,
start and end, places). -/
def elementosObrigatorios (licencaAutoprotecao : Bool) : List Elemento :=
  if licencaAutoprotecao then [.horario, .meiosHumanos, .sistemasTecnicos]
  else [.cliente, .numeroContrato, .tipoServico, .inicioETermo, .locais, .horario, .meiosHumanos, .sistemasTecnicos]

/-- Source: Lei 34/2013 [decreto] art. 38 n.º 3 (vigor 2019-09-06). Service contracts of security companies are made directly
with the beneficiary, in writing, with the n.º 1 elements, the price and the conditions. -/
def contratoValido (diretoComBeneficiario escrito elementosN1 preco condicoes : Bool) : Bool :=
  diretoComBeneficiario && escrito && elementosN1 && preco && condicoes

/-- Source: Lei 34/2013 [decreto] art. 38 n.º 5 (vigor 2019-09-06). The activity record and the service contracts are kept
for five years after the end of their validity. -/
def deveConservarRegisto (fimVigencia hoje : Date) : Bool := decide (hoje ≤ addMonths fimVigencia 60)

theorem autoprotecao_menos_elementos :
    (elementosObrigatorios true).length = 3 ∧ (elementosObrigatorios false).length = 8 := by decide

/-! ## Art. 41 -/

/-- Source: Lei 34/2013 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Minimum share capital for one service: 50 000 euros for
kind c), 250 000 for a), b), e), f), and 500 000 for d). -/
def capitalMinimoServico : Servico → Cents
  | .c => eur 50000
  | .a | .b | .e | .f => eur 250000
  | .d => eur 500000

/-- Source: Lei 34/2013 [decreto] art. 41 n.º 2 (vigor 1900-01-01). The capital may not be below the minimum of any of the
services provided. -/
def capitalSuficiente (servicos : List Servico) (capital : Cents) : Bool :=
  servicos.all (fun s => decide (capitalMinimoServico s ≤ capital))

/-- Source: Lei 34/2013 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Companies, training and consultancy entities must be
constituted under the law of an EU or EEA State and have a seat or branch in Portugal. -/
def constituicaoESede (constituidaEmEstadoUEouEEE sedeOuDelegacaoEmPortugal : Bool) : Bool :=
  constituidaEmEstadoUEouEEE && sedeOuDelegacaoEmPortugal

/-- Source: Lei 34/2013 [decreto] art. 41 n.º 3 (vigor 1900-01-01). The requirements of n.ºs 1 and 2 do not apply to
entities established in another EU Member State and lawfully authorised there, either with a branch in Portugal
(lasting activity) or providing services temporarily. -/
def isentoN1N2 (estabelecidaOutroEstadoMembro autorizadaNoEstadoOrigem comEstabelecimentoEmPortugal prestacaoTemporaria : Bool) : Bool :=
  estabelecidaOutroEstadoMembro && autorizadaNoEstadoOrigem && (comEstabelecimentoEmPortugal || prestacaoTemporaria)

/-- Adding a service never lowers the capital required. -/
theorem capital_monotono (ss : List Servico) (s : Servico) (c : Cents) :
    capitalSuficiente (s :: ss) c = true → capitalSuficiente ss c = true := by
  simp [capitalSuficiente]

/-- A company providing valuables transport (kind d) needs 500 000 euros whatever else it does. -/
theorem capital_d (ss : List Servico) (c : Cents) (h : Servico.d ∈ ss) (hs : capitalSuficiente ss c = true) :
    eur 500000 ≤ c := by
  simp [capitalSuficiente] at hs
  have := hs _ h
  simpa [capitalMinimoServico] using this

/-! ## Art. 43 -/

/-- The documents of the application for an alvará (n.º 1 a) to f)). -/
structure Pedido43 where
  certidaoRegistoComercial : Bool
  identificacaoAdministradoresEProva : Bool
  instalacoes : Bool
  certidaoSemDividas : Bool
  modeloUniforme : Bool
  relacaoTitularesParticipacoes : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 43 n.º 1 (vigor 2019-09-06). The application is complete if it carries every
document; the uniform model is required only for the services a), c), d) and e). -/
def pedidoInstruido (p : Pedido43) (servicos : List Servico) : Bool :=
  p.certidaoRegistoComercial && p.identificacaoAdministradoresEProva && p.instalacoes && p.certidaoSemDividas &&
  p.relacaoTitularesParticipacoes &&
  (p.modeloUniforme || !(servicos.any fun s => s == .a || s == .c || s == .d || s == .e))

/-- Source: Lei 34/2013 [decreto] art. 43 n.º 4 (vigor 2019-09-06). The PSP may ask for complementary information within 30
days from the entry of the application. -/
def pedidoComplementosAtempado (entrada pedido : Date) : Bool :=
  decide (pedido ≤ fimDiasUteis entrada 30)

/-- Application entered on Monday, 6 January 2025: the PSP may ask until 17 February. -/
example : pedidoComplementosAtempado ⟨2025, 1, 6⟩ ⟨2025, 2, 17⟩ = true ∧
    pedidoComplementosAtempado ⟨2025, 1, 6⟩ ⟨2025, 2, 18⟩ = false := by decide +kernel

/-- Source: Lei 34/2013 [decreto] art. 43 n.º 5 (vigor 2019-09-06). The list of holders must follow the chain of entities to
which a holding of at least 5 % is to be imputed (percentage in milli-percent). -/
def participacaoSeguidaNaCadeia (participacao : Rate) : Bool := decide (5000 ≤ participacao)

/-! ## Arts. 47 to 50: conditions to start the activity -/

/-- Days to prove the conditions, counted from the notification of the decision (n.º 3 of art. 47). -/
def prazoComprovacaoDias : Nat := 90

/-- The proof of conditions after a decision: the deadline, doubled once if a reasoned request is made. -/
def prazoFinalComprovacao (prorrogado : Bool) : Nat := if prorrogado then 2 * prazoComprovacaoDias else prazoComprovacaoDias

/-- On `hoje`, the «dias seguidos» to prove the conditions are over. -/
def prazoComprovacaoPassou (notificacao hoje : Date) (prorrogado : Bool) : Bool :=
  decide (fimDiasSeguidos notificacao (prazoFinalComprovacao prorrogado) < hoje)

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 2 (vigor 2019-09-06). The decision on the alvará is taken within 30
consecutive days after the instruction closes. -/
def decisaoAlvaraAtempada (fimInstrucao decisao : Date) : Bool :=
  decide (decisao ≤ fimDiasSeguidos fimInstrucao 30)

/-- Conditions of art. 47 n.º 3 that the applicant proves. -/
structure Condicoes47 where
  instalacoesEMeiosAdequados : Bool
  caucaoPrestada : Bool
  diretorSegurancaComContratoETrabalhoESocial : Bool
  trabalhadoresComContratoESocial : Nat
  seguroRCCapital : Cents
  seguroRouboCapital : Cents
  taxaPaga : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 3 (vigor 2019-09-06). To start, the applicant must prove suitable premises
and means, the caução, a security director under an employment contract, ten employees under contract and in social
protection, civil-liability insurance of at least 500 000 euros, theft insurance of at least 5 000 000 euros if it provides
the valuables-transport service (kind d), and the fee. -/
def cumpreCondicoesAlvara (c : Condicoes47) (prestaTransporteValores : Bool) : Bool :=
  c.instalacoesEMeiosAdequados && c.caucaoPrestada && c.diretorSegurancaComContratoETrabalhoESocial &&
  decide (10 ≤ c.trabalhadoresComContratoESocial) && decide (eur 500000 ≤ c.seguroRCCapital) &&
  (!prestaTransporteValores || decide (eur 5000000 ≤ c.seguroRouboCapital)) && c.taxaPaga

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 3 (vigor 2019-09-06). The caução fixed by despacho for an alvará may not exceed
40 000 euros. -/
def caucaoAlvaraAdmissivel (montanteFixado : Cents) : Bool := decide (montanteFixado ≤ eur 40000)

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 5 (vigor 2019-09-06). Reading A (meaning): the 90-day deadline may be extended
once by the same period on a reasoned request, so at most 180 days. -/
def prazoMaximoAlvaraSentido : Nat := prazoFinalComprovacao true

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 5 (vigor 2019-09-06). Reading B (literal): the extension is of "os elementos
referidos no número anterior", n.º 4, which sets no deadline, so the deadline of n.º 3 stays 90 days. -/
def prazoMaximoAlvaraLiteral : Nat := prazoFinalComprovacao false

/-- Source: Lei 34/2013 [decreto] art. 47 n.º 6 (vigor 2019-09-06). If the alvará is not issued within the period for a cause
attributable to the applicant, the authorisation lapses. -/
def autorizacaoAlvaraCaduca (notificacao hoje : Date)
    (prorrogado causaImputavelRequerente : Bool) : Bool :=
  prazoComprovacaoPassou notificacao hoje prorrogado && causaImputavelRequerente

/-- Notified on Monday, 6 January 2025: the 90th day is Sunday, 6 April, and the authorisation only
lapses after Monday, the 7th. -/
example : autorizacaoAlvaraCaduca ⟨2025, 1, 6⟩ ⟨2025, 4, 7⟩ false true = false ∧
    autorizacaoAlvaraCaduca ⟨2025, 1, 6⟩ ⟨2025, 4, 8⟩ false true = true := by decide +kernel

/-- Source: Lei 34/2013 [decreto] art. 48 n.º 1 (vigor 2019-09-06). The decision on the licence is taken within 30
consecutive days after the instruction closes. -/
def decisaoLicencaAtempada (fimInstrucao decisao : Date) : Bool :=
  decide (decisao ≤ fimDiasSeguidos fimInstrucao 30)

/-- Source: Lei 34/2013 [decreto] art. 48 n.º 2 (vigor 2019-09-06). The caução fixed for a licence may not exceed 40 000
euros, or 20 000 euros for micro or small companies. -/
def caucaoLicencaAdmissivel (microOuPequena : Bool) (montanteFixado : Cents) : Bool :=
  decide (montanteFixado ≤ (if microOuPequena then eur 20000 else eur 40000))

/-- Source: Lei 34/2013 [decreto] art. 48 n.º 2 (vigor 2019-09-06). To start under a licence the applicant must prove suitable
premises and means, the caução, three employees under contract in social protection (one for micro or small companies),
civil-liability insurance of at least 150 000 euros, and the fee. -/
def cumpreCondicoesLicenca (instalacoes caucao taxa microOuPequena : Bool) (trabalhadores : Nat) (seguroRC : Cents) : Bool :=
  instalacoes && caucao && decide ((if microOuPequena then 1 else 3) ≤ trabalhadores) &&
  decide (eur 150000 ≤ seguroRC) && taxa

/-- Source: Lei 34/2013 [decreto] art. 48 n.º 3 (vigor 2019-09-06). The deadline for delivering the elements may be extended
by the same period on a reasoned request: at most 180 days. -/
def prazoMaximoLicenca : Nat := prazoFinalComprovacao true

/-- Source: Lei 34/2013 [decreto] art. 48 n.º 4 (vigor 2019-09-06). If the licence is not issued within that period for a
cause attributable to the applicant, the authorisation lapses. -/
def autorizacaoLicencaCaduca (notificacao hoje : Date)
    (prorrogado causaImputavelRequerente : Bool) : Bool :=
  prazoComprovacaoPassou notificacao hoje prorrogado && causaImputavelRequerente

/-- Source: Lei 34/2013 [decreto] art. 49 n.º 1 (vigor 2019-09-06). The decision on a consultancy authorisation is taken
within 30 consecutive days after the instruction closes. -/
def decisaoConsultoraAtempada (fimInstrucao decisao : Date) : Bool :=
  decide (decisao ≤ fimDiasSeguidos fimInstrucao 30)

/-- Source: Lei 34/2013 [decreto] art. 49 n.º 2 (vigor 2019-09-06). To start, a consultancy entity must prove suitable
premises and means, the caução (at most 20 000 euros), civil-liability insurance of at least 150 000 euros for legal
persons and 100 000 euros for natural persons, and the fee. The statute's words say "atividade de formação" here; read as
the consultancy activity of this authorisation. -/
def cumpreCondicoesConsultora (pessoaColetiva instalacoes caucao taxa : Bool) (seguroRC : Cents) : Bool :=
  instalacoes && caucao && decide ((if pessoaColetiva then eur 150000 else eur 100000) ≤ seguroRC) && taxa

/-- Source: Lei 34/2013 [decreto] art. 49 n.º 2 (vigor 2019-09-06). The caução fixed for a consultancy entity may not
exceed 20 000 euros. -/
def caucaoConsultoraAdmissivel (montanteFixado : Cents) : Bool := decide (montanteFixado ≤ eur 20000)

/-- Source: Lei 34/2013 [decreto] art. 49 n.ºs 3 and 4 (vigor 2019-09-06). The 90 days may be extended by an equal period;
the decision lapses if the authorisation is not issued within the period for a cause attributable to the applicant. -/
def decisaoConsultoraCaduca (notificacao hoje : Date)
    (prorrogado causaImputavelRequerente : Bool) : Bool :=
  prazoComprovacaoPassou notificacao hoje prorrogado && causaImputavelRequerente

/-- Source: Lei 34/2013 [decreto] art. 50 n.º 1 (vigor 2019-09-06). The decision on a training-entity authorisation is
taken within 30 consecutive days after the instruction closes. -/
def decisaoFormadoraAtempada (fimInstrucao decisao : Date) : Bool :=
  decide (decisao ≤ fimDiasSeguidos fimInstrucao 30)

/-- Source: Lei 34/2013 [decreto] art. 50 n.º 2 (vigor 2019-09-06). To start, a training entity must prove suitable premises
and means, the caução (at most 20 000 euros), civil-liability insurance of at least 150 000 euros for legal persons and
100 000 euros for natural persons, and the fee. -/
def cumpreCondicoesFormadora (pessoaColetiva instalacoes caucao taxa : Bool) (seguroRC : Cents) : Bool :=
  instalacoes && caucao && decide ((if pessoaColetiva then eur 150000 else eur 100000) ≤ seguroRC) && taxa

/-- Source: Lei 34/2013 [decreto] art. 50 n.º 2 (vigor 2019-09-06). The caução fixed for a training entity may not exceed
20 000 euros. -/
def caucaoFormadoraAdmissivel (montanteFixado : Cents) : Bool := decide (montanteFixado ≤ eur 20000)

/-- Source: Lei 34/2013 [decreto] art. 50 n.ºs 3 and 4 (vigor 2019-09-06). The 90 days may be extended by an equal period;
the decision lapses if the authorisation is not issued within the period for a cause attributable to the applicant. -/
def decisaoFormadoraCaduca (notificacao hoje : Date)
    (prorrogado causaImputavelRequerente : Bool) : Bool :=
  prazoComprovacaoPassou notificacao hoje prorrogado && causaImputavelRequerente

/-- Source: Lei 34/2013 [decreto] art. 50 n.º 7 (vigor 2019-09-06). Training actions may be held only after the
requirements of the trainers have been communicated and verified. -/
def acaoFormacaoPermitida (requisitosFormadoresComunicadosEVerificados : Bool) : Bool := requisitosFormadoresComunicadosEVerificados

/-- Finding: the reference of art. 47 n.º 5 to «número anterior» is wrong, and n.º 3 is meant. The
theorem compares the result with n.º 3 and with the printed number: with n.º 3 the deadline goes
up to 180 days, as in arts. 48 n.º 3, 49 n.º 3 and 50 n.º 3, and an applicant 100 days after
notification, who asked for the extension, keeps the authorisation; `prazoMaximoAlvaraLiteral`,
with the printed number, is 90 days. It is not claimed that the deadline cannot be extended. -/
theorem art47_n5_ref :
    prazoMaximoAlvaraSentido = 180 ∧ prazoMaximoAlvaraLiteral = 90 ∧
    autorizacaoAlvaraCaduca ⟨2025, 1, 6⟩ ⟨2025, 4, 16⟩ true true = false ∧
    autorizacaoAlvaraCaduca ⟨2025, 1, 6⟩ ⟨2025, 4, 16⟩ false true = true := by decide +kernel

/-- Caução ceilings: alvará, licença (ordinary) 40 000 euros, licença of micro or small, consultancy and training 20 000. -/
theorem tetos_caucao :
    caucaoLicencaAdmissivel true (eur 20001) = false ∧ caucaoLicencaAdmissivel false (eur 40000) = true ∧
    caucaoConsultoraAdmissivel (eur 20001) = false := by decide

/-! ## Art. 51 -/

/-- The elements that appear on an alvará or licença (n.º 1 a) to f)), a training authorisation (n.º 2 a) to e)) and a
consultancy authorisation (n.º 3 a), b), d), e); c) is repealed). -/
inductive ElementoTitulo
  | denominacao | sede | filiaisEInstalacoes | despachoUniforme | servicosAutorizados | administradoresOuResponsavel
  | salasFormacao | tipoFormacao | gestorFormacao | emissaoEValidade
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 51 n.ºs 1 to 3 (vigor 2019-09-06). The content of each title.
For an authorisation, `formadora` tells a training entity from a consultancy one, whose alínea c) is
repealed. The despacho of the uniform is there only «se aplicável». -/
def elementosTitulo (t : Titular) (formadora uniformeAplicavel : Bool) : List ElementoTitulo :=
  match t, formadora with
  | .alvara, _ | .licenca, _ =>
      [.denominacao, .sede, .filiaisEInstalacoes] ++
      (if uniformeAplicavel then [.despachoUniforme] else []) ++
      [.servicosAutorizados, .administradoresOuResponsavel, .emissaoEValidade]
  | .autorizacao, true =>
      [.denominacao, .sede, .salasFormacao, .tipoFormacao, .gestorFormacao, .emissaoEValidade]
  | .autorizacao, false => [.denominacao, .sede, .administradoresOuResponsavel, .emissaoEValidade]

/-- Source: Lei 34/2013 [decreto] art. 51 n.º 6 (vigor 2019-09-06). Transmission or assignment of the alvará, licença and
authorisation is never admitted. -/
def transmissaoAdmitida : Bool := false

/-- Source: Lei 34/2013 [decreto] art. 51 n.º 7 (vigor 2019-09-06). The alvará, licença and authorisation are valid for five
years from issue; this is the last day. -/
def fimValidadeTitulo (emissao : Date) : Date := addMonths emissao 60

/-- Source: Lei 34/2013 [decreto] art. 51 n.º 7 (vigor 2019-09-06). The title is valid on `hoje` if that is not after the end
of the five years (renewable by equal periods, subject to the requirements being maintained). -/
def tituloValido (emissao hoje : Date) : Bool := decide (hoje ≤ fimValidadeTitulo emissao)

/-! ## Art. 52 -/

/-- Source: Lei 34/2013 [decreto] art. 52 n.º 1 (vigor 2019-09-06). Renewal of alvará, licença, authorisation or card must be
requested in the 90 days before the end of validity and up to its end, and depends on the requirements for granting being
met at the date of the request. -/
def renovacaoAtempada (fimValidade pedido : Date) : Bool :=
  decide (fimValidade.toDays ≤ pedido.toDays + 90) && decide (pedido.toDays ≤ fimValidade.toDays)

/-- Source: Lei 34/2013 [decreto] art. 52 n.º 1 (vigor 2019-09-06). Renewal is granted when the request is on time and the
requirements are met at the date of the request. -/
def renovacaoConcedida (fimValidade pedido : Date) (requisitosCumpridosNaDataDoPedido : Bool) : Bool :=
  renovacaoAtempada fimValidade pedido && requisitosCumpridosNaDataDoPedido

/-- The window is the 91 days from 90 days before the end up to the last day: after expiry no renewal request is on time. -/
theorem renovacao_nao_depois_do_termo (fim pedido : Date) (h : fim.toDays < pedido.toDays) :
    renovacaoAtempada fim pedido = false := by
  simp [renovacaoAtempada]; omega

/-- The request is on time exactly when it is made in the 91-day window ending on the last day of validity. -/
theorem renovacao_janela (fim pedido : Date) :
    renovacaoAtempada fim pedido = true ↔ fim.toDays ≤ pedido.toDays + 90 ∧ pedido.toDays ≤ fim.toDays := by
  simp [renovacaoAtempada]

/-! ## Art. 53 -/

/-- Source: Lei 34/2013 [decreto] art. 53 n.º 1 (vigor 2019-09-06). The title is suspended immediately once it is known that
a requirement or condition for the activity is no longer met. -/
def suspensaoImediata (requisitoDeixouDeSeVerificar : Bool) : Bool := requisitoDeixouDeSeVerificar

/-- The listed cases of repeated breach (n.º 3). -/
structure Incumprimento53 where
  mesesSeguidosSemDeveresN2cde : Nat           -- a) months in a row without the duties of art. 37 n.º 2 c), d), e)
  inicioFaltaDeMeiosOuInstalacoes : Option Date -- b) since when means or premises are lacking or insufficient
  inicioSuspensao : Option Date                 -- c) since when the title is suspended (n.º 1)
  muitoGravesCincoAnos : Nat                    -- d) final convictions for very serious contraordenações, last five years
  deriving DecidableEq, Repr

/-- Source: Lei 34/2013 [decreto] art. 53 n.º 3 (vigor 2019-09-06). Repeated breach includes, among others: three consecutive
months without the duties of art. 37 n.º 2 c), d) and e); lack of human or material means or premises for more than six
months; suspension for more than six months; three final convictions for very serious contraordenações in five years. The
list is not exhaustive ("designadamente"), so this is a sufficient condition. -/
def incumprimentoReiteradoTipificado (hoje : Date) (i : Incumprimento53) : Bool :=
  decide (3 ≤ i.mesesSeguidosSemDeveresN2cde) ||
  (match i.inicioFaltaDeMeiosOuInstalacoes with | none => false | some s => decide (addMonths s 6 < hoje)) ||
  (match i.inicioSuspensao with | none => false | some s => decide (addMonths s 6 < hoje)) ||
  decide (3 ≤ i.muitoGravesCincoAnos)

/-- Source: Lei 34/2013 [decreto] art. 53 n.º 2 (vigor 2019-09-06). The title may be cancelled (a discretion) by despacho of
the Minister on the proposal of the national director of the PSP, in case of repeated breach. -/
def podeCancelar (incumprimentoReiterado despachoSobPropostaDoDiretorNacional : Bool) : Bool :=
  incumprimentoReiterado && despachoSobPropostaDoDiretorNacional

/-- Source: Lei 34/2013 [decreto] art. 53 n.º 5 (vigor 2019-09-06). Titles lapse automatically with the declaration of
insolvency of the private-security or self-protection entity. -/
def caducaPorInsolvencia (insolvenciaDeclarada : Bool) : Bool := insolvenciaDeclarada

/-- A suspension lasting more than six months is itself a case of repeated breach. -/
theorem suspensao_longa_e_reiterado (hoje s : Date) (i : Incumprimento53)
    (h1 : i.inicioSuspensao = some s) (h2 : addMonths s 6 < hoje) :
    incumprimentoReiteradoTipificado hoje i = true := by
  simp [incumprimentoReiteradoTipificado, h1, h2]

end Law.Acts.Lei_34_2013.P001
