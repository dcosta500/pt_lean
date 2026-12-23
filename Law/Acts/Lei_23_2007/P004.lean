import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 23/2007 (entry, stay, exit and removal of foreigners) — batch 004

## Formalized
Arts. 196 to 202 (the coima frames of chapter X, with the conditions of each), 198-C n.º 3 (annual report), 206 (split of
the coimas), 211 (communication of changes of nationality), 212 n.º 7 (retention of data), 216 (regulation deadlines),
217 n.ºs 2, 4, 6 and 7 (transitional rules).

## Modelling choices
* Money is in cents (`Cents`). A coima frame is a pair of bounds; `admissible` says an amount lies inside it. The
  statute fixes only the frame, the amount inside it is for the deciding authority.
* Whether the facts of the offence occurred (an unauthorised activity, a late filing) are named `Bool` inputs. The
  deadlines of other articles (art. 78 n.º 1) are parameters, because they are not in this batch.
* Counting of periods. Only arts. 14 and 16 say «dias úteis», and the law has no rule of its own.
  The same rule is used in the four modules of the law:
  - Steps of a procedure (decisions, opinions, documents asked for, the appeal of art. 166): working
    days, `cpaEnd C false`. CPA (DL 4/2015) art. 2 n.º 5 («aplicam-se subsidiariamente aos
    procedimentos administrativos especiais») and art. 87 b), c) and f). Periods in months end on
    the corresponding day (CC art. 279 c)), and only that end moves: `roll C.opn`.
  - Trial for judicial expulsion (arts. 154 and 155): continuous days, also in court holidays, and
    the end moves to a day the court is open, `cpcEnd C true` (art. 156; CPP arts. 103 n.º 2 d) and
    104; CPC art. 138 n.ºs 1 and 2).
  - Duties of the person outside a procedure: continuous days, and an end on a Sunday or a holiday
    moves, `ccEnd` (CC arts. 279 b), c), e) and 296). Weak point: an end on a Saturday does not
    move, although the service is closed.
  - Durations (visas, stays, absences, reflection, entry bans) and limits on liberty: continuous
    days, and the end never moves. They are not periods for an act, and moving the end of a limit
    on liberty would lengthen the restriction.
  - Minimum notices: counted back in continuous days, and the limit does not move.
  - Periods between States or for the legislature, and fixed dates: as written.
  The other reading counts all of them in continuous days, because arts. 14 and 16 say «dias úteis»
  and the other articles do not.
  Here, the communication of art. 211 n.º 2 follows the first rule. It is between services, and not
  a step of a procedure, but CPA art. 2 n.º 1 covers any conduct «adotada no exercício de poderes
  públicos»; the text gives no consequence to a delay. The periods of art. 216 are for the
  legislature and the dates of art. 198-C n.º 3 are fixed. Arts. 212 n.º 7 and 217 n.ºs 4 and 6 are
  durations.
* Art. 206: the statute gives percentages and no rule of rounding, so shares are given in hundredths of a cent
  (`total * pct`), which is exact.
* Art. 196: "por cada viagem" is modelled as the number of voyages times the bounds.

## Readings
* Art. 201: the coima applies to any late filing; the length of the delay does not change the frame.
* Art. 198-C n.º 3: a report issued in year `Y` refers to the year `Y - 1`; the 1 July date of the communication to the
  Commission is in the same year `Y`.
* Art. 212 n.º 7: the 10 years run from the last issue of the documents; the file may be kept in the historical archive
  for 20 years "após a data daquele documento", which is read as 20 years from that same date, so the check at 10 years
  leaves at most 10 more years.
* Art. 217 n.º 4: the extension of three months is counted in calendar months (`Law.Prazos.addMonths`).
* Art. 217 n.º 6: "não preenchidas no prazo de 30 dias" is read as still unfilled after the 30 days have run.

## Findings
None.

## Left out
Art. 198 n.º 2 (accessory sanctions are those of the general regime, art. 21 and following of RGCO; no figure); n.ºs 3 to
10 are revoked. Art. 198-C n.ºs 1 and 2 (competence and risk assessment). Art. 211 n.º 3 (reporting to the issuing
State, with no deadline). Art. 212 except n.º 7 (identification, content of the systems, security measures, form of
transmission). Art. 217 n.ºs 1, 3, 5 and 8 (conversions of titles and requests; replacement of titles in a period to be
set by regulation).
-/

namespace Law.Acts.Lei_23_2007.P004

open Law Law.Date Law.Prazos

/-- Euros to cents. -/
def eur (x : Int) : Cents := 100 * x

/-- A coima frame: minimum and maximum, in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The amount lies within the frame. -/
def Frame.admissible (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x) && decide (x ≤ f.max)

/-! ## Art. 196 -/

/-- Source: Lei 23/2007 [corpo] art. 196 (vigor 2012-10-08). Frame of the coima per voyage for a carrier that failed to
transmit the data of arts. 42 and 43, or transmitted them incorrectly, incompletely, falsely or late: 4000 to 6000 euros
for legal persons, 3000 to 5000 for natural persons. -/
def coimaTransportadora (pessoaColetiva : Bool) : Frame :=
  if pessoaColetiva then ⟨eur 4000, eur 6000⟩ else ⟨eur 3000, eur 5000⟩

/-- Source: Lei 23/2007 [corpo] art. 196 (vigor 2012-10-08). The offence: the information was not transmitted, or was
transmitted incorrectly, incompletely, falsely or after the deadline. -/
def infracao196 (naoTransmitiu incorreta incompleta falsa foraDePrazo : Bool) : Bool :=
  naoTransmitiu || incorreta || incompleta || falsa || foraDePrazo

/-- Source: Lei 23/2007 [corpo] art. 196 (vigor 2012-10-08). Frame of the total coima for `viagens` voyages ("por cada
viagem"), when the offence occurred; no coima otherwise. -/
def coima196 (infracao pessoaColetiva : Bool) (viagens : Nat) : Option Frame :=
  if infracao then
    let f := coimaTransportadora pessoaColetiva
    some ⟨f.min * viagens, f.max * viagens⟩
  else none

/-! ## Arts. 197, 199, 200, 201 -/

/-- Source: Lei 23/2007 [corpo] art. 197 (vigor 1900-01-01). Breach of art. 14 n.º 1 (declaration of entry): coima of 60
to 160 euros. -/
def coima197 (infracaoArt14n1 : Bool) : Option Frame :=
  if infracaoArt14n1 then some ⟨eur 60, eur 160⟩ else none

/-- Source: Lei 23/2007 [corpo] art. 199 (vigor 1900-01-01). Breach of art. 28 (travel document): coima of 60 to 120
euros. -/
def coima199 (infracaoArt28 : Bool) : Option Frame :=
  if infracaoArt28 then some ⟨eur 60, eur 120⟩ else none

/-- Source: Lei 23/2007 [corpo] art. 200 (vigor 1900-01-01). Breach of art. 124 n.º 2 (request for the residence title):
coima of 60 to 120 euros. -/
def coima200 (infracaoArt124n2 : Bool) : Option Frame :=
  if infracaoArt124n2 then some ⟨eur 60, eur 120⟩ else none

/-- Source: Lei 23/2007 [corpo] art. 201 (vigor 1900-01-01). A request to renew a temporary residence authorisation filed
after the period of art. 78 n.º 1 (`prazo78`, the last day of that period) is an offence: coima of 75 to 300 euros. -/
def coima201 (temporaria : Bool) (pedido prazo78 : Date) : Option Frame :=
  if temporaria && decide (prazo78 < pedido) then some ⟨eur 75, eur 300⟩ else none

/-! ## Art. 198 -/

/-- Source: Lei 23/2007 [corpo] art. 198 n.º 1 (vigor 2012-10-08). A foreign citizen who carries out an independent
professional activity without the adequate residence authorisation, when one is required, commits an offence: coima of
300 to 1200 euros. -/
def coima198 (estrangeiro exerceIndependente autorizacaoExigivel temAutorizacao : Bool) : Option Frame :=
  if estrangeiro && exerceIndependente && autorizacaoExigivel && !temAutorizacao then
    some ⟨eur 300, eur 1200⟩
  else none

/-! ## Art. 202 -/

/-- Source: Lei 23/2007 [corpo] art. 202 n.º 1 (vigor 2012-10-08). Breach of the duties of communication of art. 86: coima
of 45 to 90 euros. -/
def coima202n1 (infracaoArt86 : Bool) : Option Frame :=
  if infracaoArt86 then some ⟨eur 45, eur 90⟩ else none

/-- Source: Lei 23/2007 [corpo] art. 202 n.º 2 (vigor 2012-10-08). Breach of the duty of art. 6 n.º 1: coima of 200 to 400
euros. -/
def coima202n2 (infracaoArt6n1 : Bool) : Option Frame :=
  if infracaoArt6n1 then some ⟨eur 200, eur 400⟩ else none

/-- Source: Lei 23/2007 [corpo] art. 202 n.º 3 (vigor 2012-10-08). Embarking or disembarking foreign citizens outside the
qualified border posts, in breach of art. 6 n.º 1: coima of 50 000 to 100 000 euros. -/
def coima202n3 (foraDePostoQualificado infracaoArt6n1 : Bool) : Option Frame :=
  if foraDePostoQualificado && infracaoArt6n1 then some ⟨eur 50000, eur 100000⟩ else none

/-- The persons who may be liable for the coima of art. 202 n.º 3. -/
inductive Responsavel | transportadora | representanteEmPortugal | outro
  deriving DecidableEq, Repr

/-- Source: Lei 23/2007 [corpo] art. 202 n.º 4 (vigor 2012-10-08). Jointly liable ("solidariamente responsáveis") for
paying the coima of n.º 3 are the carrier and its representatives in Portuguese territory. -/
def solidario202n4 : Responsavel → Bool
  | .transportadora => true
  | .representanteEmPortugal => true
  | .outro => false

/-- Source: Lei 23/2007 [corpo] art. 202 n.º 4 (vigor 2012-10-08). Any joint debtor can be required to pay the whole coima
of n.º 3 (a joint obligation; the right of recourse is not in this text). -/
def exigivelIntegralmente (r : Responsavel) (c : Option Frame) : Bool :=
  solidario202n4 r && c.isSome

/-! ## Art. 198-C -/

/-- Source: Lei 23/2007 [corpo] art. 198-C n.º 3 (vigor 2023-10-29). The security forces send the final report on the
inspections of the previous year to the member of the Government for internal administration by the end of May of the
year `ano` in which it is sent. -/
def prazoRelatorioForcas (ano : Nat) : Date := ⟨ano, 5, 31⟩

/-- Source: Lei 23/2007 [corpo] art. 198-C n.º 3 (vigor 2023-10-29). The member of the Government communicates the report
to the European Commission by 1 July of the same year. -/
def prazoComunicacaoComissao (ano : Nat) : Date := ⟨ano, 7, 1⟩

/-- Source: Lei 23/2007 [corpo] art. 198-C n.º 3 (vigor 2023-10-29). Both steps in time: the forces' report no later than
31 May, and the communication to the Commission no later than 1 July, of year `ano`. -/
def relatorioAtempado (ano : Nat) (envioForcas comunicacaoComissao : Date) : Bool :=
  decide (envioForcas ≤ prazoRelatorioForcas ano) && decide (comunicacaoComissao ≤ prazoComunicacaoComissao ano)

/-- The two deadlines of art. 198-C n.º 3 are in the right order: the forces' deadline (31 May) is before the
Commission's (1 July) in every year, so the Government has a month to pass the report on. -/
theorem prazos_198C_ordem (ano : Nat) :
    (prazoRelatorioForcas ano).key < (prazoComunicacaoComissao ano).key := by
  simp [prazoRelatorioForcas, prazoComunicacaoComissao, Date.key]

/-! ## Art. 206 -/

/-- Source: Lei 23/2007 [corpo] art. 206 (vigor 1900-01-01). Destination of the product of the coimas, in hundredths of a
cent (`total * percentage`): 30% to the State, 50% to AIMA, 20% to the authority that issued the notice. -/
def destinoCoimas (total : Cents) : Int × Int × Int := (total * 30, total * 50, total * 20)

/-- The three shares of art. 206 add up to the whole product: no gap and no overlap. -/
theorem destino206_soma (total : Cents) :
    (destinoCoimas total).1 + (destinoCoimas total).2.1 + (destinoCoimas total).2.2 = total * 100 := by
  simp [destinoCoimas]; omega

/-! ## Art. 211 -/

/-- Source: Lei 23/2007 [corpo] art. 211 n.º 2 (vigor 2023-10-29); DL 4/2015 [anexo] art. 87 b), c)
and f) (vigor 1900-01-01). The communication of a change of nationality by the Conservatória dos
Registos Centrais to AIMA must be made within 15 working days of the registration. -/
def prazo211 (C : Cal) (registo : Date) : Date := ofDays (cpaEnd C false registo.toDays 15)

/-- Registered on Monday 2 March 2026: the period ends on 23 March. -/
example : prazo211 pt ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by decide +kernel

/-- Source: Lei 23/2007 [corpo] art. 211 n.ºs 1 and 2 (vigor 2023-10-29). The communication is due only for persons
resident in the national territory, and is on time if made on or before the 15th working day after
the registration. -/
def comunicacaoNacionalidadeAtempada (C : Cal) (residenteEmPortugal : Bool)
    (registo comunicacao : Date) : Bool :=
  !residenteEmPortugal || decide (comunicacao.toDays ≤ (prazo211 C registo).toDays)

/-- Source: Lei 23/2007 [corpo] art. 211 n.º 3 (vigor 2023-10-29). AIMA reports the acquisition of nationality to the
Member State(s) that issued an alert when the communication and the database consultation show one or more alerts for
return or for refusal of entry and stay in the SIS. -/
def reportaAquisicao (indicacaoRegresso indicacaoRecusa : Bool) : Bool := indicacaoRegresso || indicacaoRecusa

/-! ## Art. 212 n.º 7 -/

/-- Source: Lei 23/2007 [corpo] art. 212 n.º 7 (vigor 2023-10-29); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01). Personal data are checked for the need to keep them 10 years after the last
issue of the holder's documents. -/
def verificacaoNecessidade (ultimaEmissao : Date) : Date := addMonths ultimaEmissao 120

/-- Source: Lei 23/2007 [corpo] art. 212 n.º 7 (vigor 2023-10-29); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01). The historical file may keep the data for 20 years after the date of that
document (the last issue). -/
def fimFicheiroHistorico (ultimaEmissao : Date) : Date := addMonths ultimaEmissao 240

/-- Issued on 29 February 2024: 2034 has no such day, and 2044 has. -/
example : verificacaoNecessidade ⟨2024, 2, 29⟩ = ⟨2034, 2, 28⟩ ∧
    fimFicheiroHistorico ⟨2024, 2, 29⟩ = ⟨2044, 2, 29⟩ := by decide

/-- Source: Lei 23/2007 [corpo] art. 212 n.º 7 (vigor 2023-10-29). The data may be kept in the historical file at a given
year only if the need check (10 years) has passed and the 20 years have not; before that they stay in the register as long
as strictly necessary for the purpose. -/
def podeFicheiroHistorico (ultimaEmissao hoje : Date) : Bool :=
  decide (verificacaoNecessidade ultimaEmissao ≤ hoje) && decide (hoje ≤ fimFicheiroHistorico ultimaEmissao)

/-! ## Art. 216 -/

/-- Source: Lei 23/2007 [corpo] art. 216 n.º 1 (vigor 1900-01-01). The regulatory decree and the portarias are approved
within 90 days (of the entry into force of the law, `inicio`). -/
def prazoRegulamento (inicio : Date) : Date := inicio.addDays 90

/-- Source: Lei 23/2007 [corpo] art. 216 n.º 2 (vigor 1900-01-01). The special legislation of art. 109 is approved within
120 days. -/
def prazoLegislacaoEspecial (inicio : Date) : Date := inicio.addDays 120

/-! ## Art. 217 -/

/-- Source: Lei 23/2007 [corpo] art. 217 n.º 2 (vigor 1900-01-01). For art. 80 n.º 1 a), the period of legal stay under the
titles of n.º 1 (old visas and permits) counts: total counted time is the time under those titles plus the time under
residence authorisations. -/
def permanenciaContabilizada (diasTitulosAntigos diasAutorizacao : Nat) : Nat := diasTitulosAntigos + diasAutorizacao

/-- Source: Lei 23/2007 [corpo] art. 217 n.º 4 (vigor 1900-01-01). Foreign citizens covered by art. 71 of Decreto
Regulamentar 6/2004 have their stay extended by three months, to obtain an employment contract or proof of the labour
relationship. Last day of the extension, from the end `fim` of the stay. -/
def prorrogacao217n4 (abrangido : Bool) (fim : Date) : Date :=
  if abrangido then addMonths fim 3 else fim

/-- Source: Lei 23/2007 [corpo] art. 217 n.º 6 (vigor 1900-01-01). Until the quota of art. 59 is set, the IEFP (or the
departments of the Autonomous Regions) publicises every job offer not filled within 30 days by Portuguese citizens, EU/EEA
nationals, nationals of a State with a free movement agreement, or legally resident third-country nationals. -/
def ofertaADivulgar (diasSemPreencher : Nat) (contingenteDeterminado preenchidaPorElegivel : Bool) : Bool :=
  !contingenteDeterminado && decide (30 < diasSemPreencher) && !preenchidaPorElegivel

/-- Source: Lei 23/2007 [corpo] art. 217 n.º 7 (vigor 1900-01-01). A residence visa for
subordinate work may be granted up to the number of published offers, if the other legal conditions
are met. `concedidos` already includes the visa in question. -/
def vistoAteLimiteOfertas (concedidos ofertas : Nat) (demaisCondicoes : Bool) : Bool :=
  demaisCondicoes && decide (concedidos ≤ ofertas)

end Law.Acts.Lei_23_2007.P004
