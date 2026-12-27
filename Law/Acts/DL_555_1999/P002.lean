import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 555/1999 (RJUE), part 2: cedências, loteamento changes, nullity, works, urbanização, conservation, enforcement

## Articles formalized
45 (reversão das cedências), 48 and 48-A (alteração de loteamentos), 51 (informação registral), 69 (participação e
caducidade da declaração de nulidade), 73 (revogação), 80-A (início dos trabalhos), 81 (demolição, escavação e contenção
antecipadas), 84 and 85 (execução de obras pela câmara e por terceiro), 87 (recepção das obras de urbanização),
89 and 90 and 92 (dever de conservação, vistoria prévia, despejo), 99-A (contraordenações urbanísticas), 102-A
(legalização), 102-B (embargo), 104 (caducidade do embargo), 106 (demolição), 107 and 108 and 108-B (posse
administrativa, despesas, arrendamento forçado), 110 (direito à informação), 114 (impugnação administrativa).

## Modelling choices and readings
* Facts the statute leaves to judgment or to another act ("fins diversos", "necessária à execução de
  plano", "risco iminente", "causa imputável") are named `Bool` inputs. Periods in months or years
  use `Law.Prazos.addMonths` on `Law.Date`. Money is `Law.Cents`, rates milli-percent.
* Periods in days: a day (`Nat`) is the number of a counted day and the end is trigger + n. The act
  has no general rule of its own for counting days (art. 71 n.º 6 sends to CC art. 279, only for the
  periods of art. 71), and art. 122 sends to the CPA: by CPA art. 87 b) to d) the day of the event
  is not counted and a period of up to six months stops on Saturdays, Sundays and holidays. Whoever
  gives the numbers counts the days in that way; with plain calendar days the ends come out earlier
  than the legal ones. Only `autoNotificadoFim` (102-B n.º 6, «cinco dias úteis») receives the
  calendar. The periods of court proceedings (69 n.º 3, 85 n.º 3) follow procedural law, which is
  not reproduced.
* Art. 51 n.º 1, «até ao dia 15 de cada mês»: an act of the predial registry, so day 15 passes from
  a Saturday, Sunday or national holiday to the next working day (`passaFimNoRegisto`; Código do
  Registo Predial, DL 224/1984, art. 155 n.º 3). The other reading, Código Civil art. 279 e), leaves
  a Saturday. Municipal holidays are not in the calendar.
* Art. 45 n.º 6, "proprietários de, pelo menos, um terço dos lotes": read as owners holding together at least one third
  of the lots (lot count, not area).
* Art. 48-A, "maioria da área dos lotes": strictly more than half of the total area of the lots.
* Art. 69 n.º 3: the text does not say from which day the 10 days of the judge count, so that day is
  an input.
* Art. 69 n.º 4: the three years are nominal for the organ that declares the nullity. To bring the
  action is an act in court, so there the end passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296; `fimAcaoNulidade`). The other reading: the
  application may be filed during the judicial holidays, so they are not equated to Sundays.
* Art. 69 n.º 5: «é alargado para a duração do prazo de prescrição aplicável», so the prescription
  period only extends the three years; a shorter one leaves them as they are.
* Art. 73: n.º 1 opens with «Sem prejuízo do que se dispõe no número seguinte», so n.º 2 adds a case
  of revocation of the licence and does not take away those of the general law.
* Art. 102-A n.ºs 8 and 11: the only effect of the ex officio legalization is to recognise that the
  works meet the urbanistic parameters, so it is possible only if they do.
* Art. 73 n.º 2, "decorrido o prazo de seis meses": revocation is possible on days strictly after the end of the period.
* Art. 92 n.º 4: main reading is a deadline ("no prazo de 45 dias"); the reading as a waiting period is `despejoOkB`.
* Art. 107 n.º 8 with n.ºs 11-12: the posse lapses at the end of the prazo as extended/suspended (main reading,
  `posseEnd`); the literal first prazo is `posseEndLiteral`.
* Art. 108 n.º 2: payment period of 20 days from the notification, last day = notification + 20.

## Findings
* `art45_3_cites_no_right`: art. 45 n.º 3 applies the Código das Expropriações to the «direito de
  reversão previsto no número anterior», but n.º 2 creates no right, it only says when «não existe
  alteração de afetação». The evident reading is the right of n.º 1, the one n.º 10 names («O
  direito de reversão previsto no n.º 1»). The republication in DL 108/2026 keeps the same words.

## Left out
Content of other acts (Código das Expropriações, CPTA, Lei 67/2007, CCP, CC 656.º ss.), the form of the notifications,
and the procedural detail of the court actions in art. 85.
-/

namespace Law.Acts.DL_555_1999.P002

open Law

/-! ## Art. 45: reversão -/

/-- Facts about a parcel ceded under art. 44. -/
structure Cedencia where
  /-- the parcel is now put to a use different from the one it was ceded for -/
  afetaFinsDiversos : Bool
  /-- the new use is one of the purposes listed in art. 44 n.º 1 (whatever the title of transmission says) -/
  afetaFimArt44 : Bool
  /-- the purposes were changed under art. 48 n.º 1 -/
  alteradoArt48 : Bool

/-- Source: DL 555/1999 [corpo] art. 45 n.º 1 e 2 (vigor 2026-10-01). There is a change of use only if the parcel is put
to a use different from the ceded one, and n.º 2 says there is none when the use is one of art. 44 n.º 1. -/
def alteracaoAfetacao (c : Cedencia) : Bool := c.afetaFinsDiversos && !c.afetaFimArt44

/-- Source: DL 555/1999 [corpo] art. 45 n.º 1 e 10 (vigor 2026-10-01). The cedente has a right of reversion iff there is a
change of use, and it cannot be exercised when the purposes were changed under art. 48 n.º 1. -/
def temReversao (c : Cedencia) : Bool := alteracaoAfetacao c && !c.alteradoArt48

/-- Source: DL 555/1999 [corpo] art. 45 n.º 4 (vigor 2026-10-01). The alternative indemnity (in place of reversion) exists
when reversion could be exercised under n.º 1, or in the case of n.º 10. -/
def temIndemnizacao (c : Cedencia) : Bool := alteracaoAfetacao c || c.alteradoArt48

/-- Source: DL 555/1999 [corpo] art. 45 n.º 6 (vigor 2026-10-01). The rights of n.ºs 1, 3 and 4 may be exercised by the
owners of at least one third of the lots of the loteamento (`donos` of `total` lots). -/
def legitimidadeUmTerco (donos total : Nat) : Bool := decide (total ≤ 3 * donos)

/-- Purpose of a parcel. -/
inductive Fim | equipamentoColetivo | espacoVerde | infraestrutura | outro
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 45 n.º 5 (vigor 2026-10-01). A reverted parcel keeps the purpose it had when ceded,
except that equipment of collective use becomes green space. -/
def fimAposReversao : Fim → Fim
  | .equipamentoColetivo => .espacoVerde
  | f => f

/-- Source: DL 555/1999 [corpo] art. 45 n.º 7 (vigor 2026-10-01). Demolition of buildings on the reverted parcel may be
ordered by the court only at the cedente's request, when there are buildings. -/
def tribunalPodeOrdenarDemolicao (haImoveis requerimentoCedente : Bool) : Bool := haImoveis && requerimentoCedente

/-- Source: DL 555/1999 [corpo] art. 45 n.º 9 (vigor 2026-10-01). Demolition does not prejudice the occupants' right to
rehousing, so the right survives whatever the demolition outcome. -/
def mantemRealojamento (_demolicaoOrdenada : Bool) : Bool := true

/-- Exactly one of reversion and (when reversion is barred by n.º 10) indemnity is available in the n.º 10 case. -/
theorem art48_barra_reversao_mas_nao_indemnizacao (c : Cedencia) (h : c.alteradoArt48 = true) :
    temReversao c = false ∧ temIndemnizacao c = true := by
  simp [temReversao, temIndemnizacao, h]

/-- Whenever reversion is available, so is the alternative indemnity. -/
theorem reversao_implica_indemnizacao (c : Cedencia) (h : temReversao c = true) : temIndemnizacao c = true := by
  simp [temReversao, temIndemnizacao] at *
  exact Or.inl h.1

/-- An art. 44 use never gives reversion, even if it differs from the title. -/
theorem fim_art44_sem_reversao (c : Cedencia) (h : c.afetaFimArt44 = true) : temReversao c = false := by
  simp [temReversao, alteracaoAfetacao, h]

/-- The two rights of the cedente that art. 45 n.º 3 could refer to. -/
inductive DireitoArt45 | reversao | indemnizacao
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 45 (vigor 2026-10-01). The number that gives the cedente the
reversion (n.º 1) and the one that gives the indemnity in its place (n.º 4). Other powers and
rights, such as those of n.ºs 7 and 8, are not listed. -/
def direitoCriadoNo (numero : Nat) : Option DireitoArt45 :=
  match numero with
  | 1 => some .reversao
  | 4 => some .indemnizacao
  | _ => none

/-- FINDING: n.º 3 speaks of the right of reversion «previsto no número anterior», and n.º 2 creates
none. The right is that of n.º 1. -/
theorem art45_3_cites_no_right :
    direitoCriadoNo (3 - 1) = none ∧ direitoCriadoNo 1 = some .reversao := by decide

/-- The one-third threshold is exact: 1 of 3 lots qualifies, 1 of 4 does not, 2 of 4 does. -/
theorem umTerco_exemplos :
    legitimidadeUmTerco 1 3 = true ∧ legitimidadeUmTerco 1 4 = false ∧ legitimidadeUmTerco 2 4 = true := by decide

/-- Reverted equipment becomes green space, and nothing reverts into equipment. -/
theorem reversao_nunca_equipamento (f : Fim) : fimAposReversao f ≠ .equipamentoColetivo := by
  cases f <;> simp [fimAposReversao]

/-! ## Art. 48 and 48-A: alteração de operações de loteamento -/

/-- Source: DL 555/1999 [corpo] art. 48 n.º 1 (vigor 1900-01-01). The câmara may change the conditions of a loteamento on
its own initiative only if the change is necessary to carry out a municipal or intermunicipal plan or an ARU. -/
def camaraPodeAlterarLoteamento (necessariaExecucaoPlano : Bool) : Bool := necessariaExecucaoPlano

/-- Source: DL 555/1999 [corpo] art. 48 n.º 2 e 3 (vigor 1900-01-01). The deliberation must be
reasoned and preceded by a hearing of the holders (30 days to comment on the draft). -/
def deliberacaoAlteracaoValida (fundamentada audienciaFeita : Bool) : Bool :=
  fundamentada && audienciaFeita

/-- Source: DL 555/1999 [corpo] art. 48 n.º 2 (vigor 1900-01-01). What the deliberation entails,
«implica o averbamento» on the title, «bem como a publicação e o registo deste, a expensas do
município»: acts that follow it, paid by the municipality, and are not conditions of its validity.
-/
def alteracaoPublicitada (averbada publicada registada : Bool) : Bool :=
  averbada && publicada && registada

/-- Source: DL 555/1999 [corpo] art. 48 n.º 3 (vigor 1900-01-01). Last day of the 30-day hearing period. -/
def audienciaFim (notif : Nat) : Nat := notif + 30

/-- Source: DL 555/1999 [corpo] art. 48 n.º 4 e 5 (vigor 1900-01-01). Compensation: sacrifice liability for damages
caused (n.º 4, `danos`), and, if the change is so grave that it eliminates or restricts the economic content of the
right, the value of the eliminated right or of the restricted part (n.º 5, `valorEliminado`, `valorRestringido`). -/
def indemnizacaoAlteracaoLoteamento (danos valorEliminado valorRestringido : Cents)
    (graveEliminaOuRestringe eliminado : Bool) : Cents :=
  danos + (if graveEliminaOuRestringe then (if eliminado then valorEliminado else valorRestringido) else 0)

/-- Source: DL 555/1999 [corpo] art. 48 n.º 6 (vigor 1900-01-01). Until the loteamento conditions are changed under n.º 1,
building works in the area need not conform to plans (or ARU) that are later than the licence, comunicação or informação. -/
def obraTemDeConformarPlanoPosterior (loteamentoJaAlterado planoPosteriorAoTitulo : Bool) : Bool :=
  planoPosteriorAoTitulo && loteamentoJaAlterado

/-- Source: DL 555/1999 [corpo] art. 48-A (vigor 2026-10-01). A change to a loteamento made by comunicação prévia may be
submitted only if holders of the majority of the lot area do not oppose it (`naoOposta` of `total`, strictly more than half). -/
def alteracaoComunicacaoPrevia (naoOposta total : Nat) : Bool := decide (total < 2 * naoOposta)

/-- Without any alteration of the loteamento, later plans do not bind building works; after it they do. -/
theorem art48_6_antes_depois (p : Bool) :
    obraTemDeConformarPlanoPosterior false p = false ∧ obraTemDeConformarPlanoPosterior true p = p := by
  cases p <;> simp [obraTemDeConformarPlanoPosterior]

/-- Two disjoint groups of lot owners cannot both hold a majority of the area, so two contradictory
"non-opposition" showings cannot both succeed. -/
theorem maioria_area_exclusiva (a b total : Nat) (h : a + b ≤ total)
    (ha : alteracaoComunicacaoPrevia a total = true) : alteracaoComunicacaoPrevia b total = false := by
  simp [alteracaoComunicacaoPrevia] at *
  omega

/-- Exactly half of the area is not a majority. -/
theorem metade_nao_basta : alteracaoComunicacaoPrevia 50 100 = false ∧ alteracaoComunicacaoPrevia 51 100 = true := by
  decide

/-- The indemnity of n.º 5 is only owed on top when the change is grave; otherwise only damages. -/
theorem indemnizacao_sem_gravidade (d e r : Cents) (b : Bool) :
    indemnizacaoAlteracaoLoteamento d e r false b = d := by
  simp [indemnizacaoAlteracaoLoteamento]

/-! ## Art. 51: informação registral -/

/-- First day of the following month. -/
def nextMonthStart (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- The day art. 51 n.º 1 names for a request made on `req`: the 15th of the following month. -/
def informacaoRegistalDia (req : Date) : Date := let n := nextMonthStart req; ⟨n.y, n.m, 15⟩

/-- Source: DL 555/1999 [corpo] art. 51 n.º 1 (vigor 2008-03-02). The registrar sends the CCDR, by
the 15th of each month, copies of the loteamento data whose registration was requested in the
previous month: this is the due date for a request made on `req`. -/
def informacaoRegistalPrazo (req : Date) : Date :=
  Law.Prazos.passaFimNoRegisto (informacaoRegistalDia req)

/-- 15 November 2026 is a Sunday and 15 May 2027 a Saturday. -/
example : informacaoRegistalPrazo ⟨2026, 10, 7⟩ = ⟨2026, 11, 16⟩ ∧
    informacaoRegistalPrazo ⟨2027, 4, 7⟩ = ⟨2027, 5, 17⟩ := by
  decide +kernel

/-- Every request in a month falls into the same monthly submission. -/
theorem informacaoRegistal_mesmo_mes (a b : Date) (hy : a.y = b.y) (hm : a.m = b.m) :
    informacaoRegistalPrazo a = informacaoRegistalPrazo b := by
  have h : informacaoRegistalDia a = informacaoRegistalDia b := by
    simp [informacaoRegistalDia, nextMonthStart, hy, hm]
  simp only [informacaoRegistalPrazo, h]

/-- The named day is always later than the request. -/
theorem informacaoRegistal_dia_depois (a : Date) (hd : a.d ≤ 31) :
    a.key < (informacaoRegistalDia a).key := by
  unfold informacaoRegistalDia nextMonthStart Date.key
  split <;> simp <;> omega

/-! ## Art. 69: nulidade -/

/-- Source: DL 555/1999 [corpo] art. 69 n.º 4 e 5 (vigor 2026-10-01). Months of the period: three
years, «alargado» to the prescription period (`prescMeses`) if the facts are a crime. -/
def prazoNulidadeMeses (crime : Bool) (prescMeses : Nat) : Nat :=
  if crime then max 36 prescMeses else 36

/-- Source: DL 555/1999 [corpo] art. 69 n.º 4 e 5 (vigor 2026-10-01). Last day for
the organ to declare the nullity, counted from the emission; it never lapses for national monuments
and their protection zone (`none`). -/
def caducidadeNullity (emissao : Date) (monumentoNacional crime : Bool) (prescMeses : Nat) :
    Option Date :=
  if monumentoNacional then none
  else some (Prazos.addMonths emissao (prazoNulidadeMeses crime prescMeses))

/-- Source: DL 555/1999 [corpo] art. 69 n.º 4 e 5 (vigor 2026-10-01). Last day to bring the action
or the popular action: the end of the same period, passed from Sundays, holidays and the judicial
holidays. -/
def fimAcaoNulidade (emissao : Date) (monumentoNacional crime : Bool) (prescMeses : Nat) :
    Option Date :=
  (caducidadeNullity emissao monumentoNacional crime prescMeses).map Prazos.passaFimEmJuizo

/-- The three years end on 20 July 2030, in the judicial holidays, and 1 September is a Sunday: the
last day to bring the action is the 2nd. -/
example : caducidadeNullity ⟨2027, 7, 20⟩ false false 0 = some ⟨2030, 7, 20⟩ ∧
    fimAcaoNulidade ⟨2027, 7, 20⟩ false false 0 = some ⟨2030, 9, 2⟩ := by decide +kernel

/-- A crime never shortens the three years. -/
theorem crime_nunca_encurta (c : Bool) (p : Nat) : 36 ≤ prazoNulidadeMeses c p := by
  unfold prazoNulidadeMeses
  split <;> omega

/-- A prescription of 24 months leaves the three years; one of 60 months extends them to five years.
-/
theorem prescricao_exemplo :
    caducidadeNullity ⟨2020, 1, 15⟩ false true 24 = some ⟨2023, 1, 15⟩ ∧
    caducidadeNullity ⟨2020, 1, 15⟩ false true 60 = some ⟨2025, 1, 15⟩ := by decide

/-- National monuments never have a caducity date, whatever else holds. -/
theorem monumento_sem_caducidade (e : Date) (c : Bool) (p : Nat) : caducidadeNullity e true c p = none := by
  simp [caducidadeNullity]

/-- Source: DL 555/1999 [corpo] art. 69 n.ºs 2 and 3 (vigor 2026-10-01). Serving the holder of the
licence or favourable informação prévia with the nullity action does not stop the works, «sem
prejuízo do disposto no número seguinte»: a precautionary measure granted in that action may
suspend them (`medidaCautelarSuspende`). -/
def trabalhosPodemContinuar (_citadoNaAcaoNulidade medidaCautelarSuspende : Bool) : Bool :=
  !medidaCautelarSuspende

/-- Source: DL 555/1999 [corpo] art. 69 n.º 3 (vigor 2026-10-01). Last day for the judge to decide
on a precautionary measure requested by the Ministério Público, «no prazo de 10 dias»; `inicio` is
the day from which they count, which the text does not say. -/
def medidaCautelarDecisaoFim (inicio : Nat) : Nat := inicio + 10

/-! ## Art. 73: revogação -/

/-- Source: DL 555/1999 [corpo] art. 73 n.º 2 (vigor 2026-10-01). In the cases of art. 105 n.º 2 the licence may be revoked by
the câmara once six months have elapsed from the end of the art. 105 n.º 1 period (`fimPrazo105`); `dia` is the day of
revocation. -/
def podeRevogarLicenca105 (fimPrazo105 dia : Date) : Bool := decide ((Prazos.addMonths fimPrazo105 6).key < dia.key)

/-- Source: DL 555/1999 [corpo] art. 73 n.º 1 e 2 (vigor 2026-10-01). A licence or a favourable
informação prévia can be revoked as the general law allows for acts that create rights
(`revogavelNaLeiGeral`); a licence (`licenca`) also in the cases of art. 105 n.º 2 (`fimPrazo105`,
the end of its period, if it is one of them). -/
def podeRevogar (licenca revogavelNaLeiGeral : Bool) (fimPrazo105 : Option Date) (dia : Date) :
    Bool :=
  revogavelNaLeiGeral ||
    (licenca && (match fimPrazo105 with
      | some fim => podeRevogarLicenca105 fim dia
      | none => false))

/-- The case of art. 105 n.º 2 does not take away the revocation the general law allows. -/
theorem caso105_nao_afasta_lei_geral (l : Bool) (fim : Option Date) (dia : Date) :
    podeRevogar l true fim dia = true := by
  simp [podeRevogar]

/-- Outside the general law, only a licence can be revoked, not a favourable informação prévia. -/
theorem informacao_previa_so_lei_geral (fim : Option Date) (dia : Date) :
    podeRevogar false false fim dia = false := by
  simp [podeRevogar]

/-- Six months after 2024-03-31 is 2024-09-30: revocation is possible from 2024-10-01 but not on 2024-09-30. -/
theorem revogacao_exemplo :
    podeRevogarLicenca105 ⟨2024, 3, 31⟩ ⟨2024, 9, 30⟩ = false ∧
    podeRevogarLicenca105 ⟨2024, 3, 31⟩ ⟨2024, 10, 1⟩ = true := by decide

/-! ## Art. 80-A: início dos trabalhos -/

/-- Source: DL 555/1999 [corpo] art. 80-A n.º 1 e 3 (vigor 2026-10-01). The promoter informs the câmara at least five days
before starting (`informa + 5 ≤ inicio`), unless the works are interior conservation works under art. 6 n.º 1 a). -/
def informacaoInicioTempestiva (informa inicio : Nat) (conservacaoInterior : Bool) : Bool :=
  conservacaoInterior || decide (informa + 5 ≤ inicio)

/-- Source: DL 555/1999 [corpo] art. 80-A n.º 5 (vigor 2026-10-01). Notice posted on site is also due five days before. -/
def avisoAfixadoTempestivo (afixado inicio : Nat) : Bool := decide (afixado + 5 ≤ inicio)

/-- Source: DL 555/1999 [corpo] art. 80-A n.º 6 (vigor 2026-10-01). The information lapses if works have not started one
year after it (`inicio = none`: not started by `hoje`). -/
def informacaoInicioCaducou (informa : Date) (inicio : Option Date) (hoje : Date) : Bool :=
  match inicio with
  | none => decide ((Prazos.addMonths informa 12).key < hoje.key)
  | some i => decide ((Prazos.addMonths informa 12).key < i.key)

/-- Source: DL 555/1999 [corpo] art. 80-A n.º 4 (vigor 2026-10-01). For works exempt after a favourable informação prévia
the information must carry the documents listed (payment, cedências, specialty projects, termos de responsabilidade). -/
def informacaoInicioInstruida (pagamento cedencias projetos termos : Bool) : Bool :=
  pagamento && cedencias && projetos && termos

/-- Interior conservation works are exempt however late the information. -/
theorem conservacao_dispensa (i j : Nat) : informacaoInicioTempestiva i j true = true := by
  simp [informacaoInicioTempestiva]

/-- A start on the day of the information is never timely (unless exempt). -/
theorem informacao_mesmo_dia (i : Nat) : informacaoInicioTempestiva i i false = false := by
  simp [informacaoInicioTempestiva]

/-! ## Art. 81: demolição, escavação e contenção periférica antecipadas -/

/-- Source: DL 555/1999 [corpo] art. 81 n.º 1 (vigor 2026-10-01). The president may allow demolition, or excavation and
peripheral containment down to the lowest floor, at the interested party's request, after approval of the architecture
project, for works subject to licence, provided a caução to restore the land is given. -/
def presidentePodePermitir (obraSujeitaLicenca pedido arquiteturaAprovada caucaoPrestada : Bool) : Bool :=
  obraSujeitaLicenca && pedido && arquiteturaAprovada && caucaoPrestada

/-- Source: DL 555/1999 [corpo] art. 81 n.º 3 (vigor 2026-10-01). With the request the applicant must present the
demolition plan, the stability project or the excavation and containment project, as applicable. -/
def pedidoInstruido (demolicao estabilidade escavacao : Bool) (trabalho : Nat) : Bool :=
  match trabalho with
  | 0 => demolicao
  | 1 => estabilidade
  | _ => escavacao

/-- Source: DL 555/1999 [corpo] art. 81 n.º 4 (vigor 2026-10-01). The president decides within 15 days of the request. -/
def decisaoFim (pedido : Nat) : Nat := pedido + 15

/-- Source: DL 555/1999 [corpo] art. 81 n.º 5 (vigor 2026-10-01). The notice of approval is a sufficient title for the works. -/
def tituloSuficiente (notificadoDeferimento : Bool) : Bool := notificadoDeferimento

/-- Without a caução nothing is permitted. -/
theorem sem_caucao_nao_permite (a b c : Bool) : presidentePodePermitir a b c false = false := by
  simp [presidentePodePermitir]

/-! ## Art. 84: execução de obras pela câmara -/

/-- Reasons for the câmara to take over works. -/
structure Art84 where
  /-- the works have the protective aim of n.º 1 (heritage, urban quality, environment, safety; for urbanização also third-party lot buyers) -/
  finalidadeProtecao : Bool
  /-- cause attributable to the holder -/
  imputavelAoTitular : Bool
  /-- a) works not started one year after the art. 80 date: `hoje` after `addMonths d80 12` -/
  naoIniciadas : Bool
  /-- b) works interrupted for more than one year -/
  interrompidasMaisUmAno : Bool
  /-- c) works not finished within the period (or its extensions), the câmara having declared caducidade -/
  naoConcluidasComCaducidade : Bool
  /-- d) corrections ordered under art. 105 not made -/
  correcoesNaoFeitas : Bool

/-- Source: DL 555/1999 [corpo] art. 84 n.º 1 (vigor 2026-10-01). The câmara may promote the works at the holder's cost iff
there is a protective aim, the cause is attributable to the holder, and one of a) to d) holds. -/
def camaraPodeExecutar (a : Art84) : Bool :=
  a.finalidadeProtecao && a.imputavelAoTitular &&
    (a.naoIniciadas || a.interrompidasMaisUmAno || a.naoConcluidasComCaducidade || a.correcoesNaoFeitas)

/-- Source: DL 555/1999 [corpo] art. 84 n.º 1 a) (vigor 2026-10-01). Works not started within one year of the date of art. 80. -/
def naoIniciadasUmAno (d80 hoje : Date) : Bool := decide ((Prazos.addMonths d80 12).key < hoje.key)

/-- Source: DL 555/1999 [corpo] art. 84 n.º 1 b) (vigor 2026-10-01). Works interrupted for more than one year since `desde`. -/
def interrompidasMaisDeUmAno (desde hoje : Date) : Bool := decide ((Prazos.addMonths desde 12).key < hoje.key)

/-- Source: DL 555/1999 [corpo] art. 84 n.º 3 (vigor 2026-10-01). The câmara may also call the cauções of arts. 25 and 54
(there is no condition other than being entitled to the works under n.º 1; the call needs the caução to exist). -/
def camaraPodeAccionarCaucoes (podeExecutar caucaoExiste : Bool) : Bool := podeExecutar && caucaoExiste

/-- Source: DL 555/1999 [corpo] art. 84 n.º 4 (vigor 2026-10-01). Once reimbursed, the câmara lifts the embargo (works) or
issues a certificate (urbanização); only if reimbursed in full. -/
def levantaEmbargoOuCertidao (despesas reembolsado : Cents) : Bool := decide (despesas ≤ reembolsado)

/-- Without attributable cause, no takeover is possible. -/
theorem sem_imputacao_nao_executa (a : Art84) (h : a.imputavelAoTitular = false) : camaraPodeExecutar a = false := by
  simp [camaraPodeExecutar, h]

/-- Exactly one year, to the day, is not yet "mais de um ano". -/
theorem interrompidas_exato_um_ano : interrompidasMaisDeUmAno ⟨2024, 3, 10⟩ ⟨2025, 3, 10⟩ = false := by decide

/-! ## Art. 85: execução das obras de urbanização por terceiro -/

/-- Source: DL 555/1999 [corpo] art. 85 n.º 1 (vigor 2026-10-01). A buyer of a lot, of a building on a lot, or of a fraction
may ask the court for authorisation to execute the urbanização works when an art. 84 n.º 1 situation exists and the câmara
has not promoted them. -/
def terceiroTemLegitimidade (adquirente situacaoArt84 camaraNaoPromoveu : Bool) : Bool :=
  adquirente && situacaoArt84 && camaraNaoPromoveu

/-- Source: DL 555/1999 [corpo] art. 85 n.º 2 (vigor 2026-10-01). The request must include the title of art. 4-A and the
budget; other elements are optional. -/
def requerimentoInstruido (titulo orcamento : Bool) : Bool := titulo && orcamento

/-- Source: DL 555/1999 [corpo] art. 85 n.º 3 (vigor 2026-10-01). The respondents have 30 days to answer after notification. -/
def respostaFim (notif : Nat) : Nat := notif + 30

/-- Cost split under art. 85 n.º 4 e 5: the caução answers up to the budget; the shortfall (nothing if the caução covers it)
is borne by the municipality, with a right of recourse against the holder. -/
structure Custos where
  daCaucao : Int
  doMunicipio : Int

/-- Source: DL 555/1999 [corpo] art. 85 n.º 4 e 5 (vigor 2026-10-01). Split of the budgeted cost between caução and municipality. -/
def repartirCustos (orcamento caucao : Int) : Custos :=
  if caucao ≤ orcamento then ⟨caucao, orcamento - caucao⟩ else ⟨orcamento, 0⟩

/-- Source: DL 555/1999 [corpo] art. 85 n.º 9 (vigor 2026-10-01). The câmara issues ex officio the certificate for execution
by a third party when the works were provisionally received, or when it was fully reimbursed under n.º 5. -/
def emiteCertidaoTerceiro (recepcaoProvisoria reembolsadaIntegralmente : Bool) : Bool :=
  recepcaoProvisoria || reembolsadaIntegralmente

/-- Source: DL 555/1999 [corpo] art. 85 n.º 6 e 8 (vigor 2026-10-01). The proceeding is urgent and exempt from costs; the
competent court is the administrative court of the circle where the property lies. -/
def processoIsentoDeCustas : Bool := true

/-- The two parts always add up to the budget, and neither is negative when budget and caução are not. -/
theorem custos_somam (o c : Int) (ho : 0 ≤ o) (hc : 0 ≤ c) :
    (repartirCustos o c).daCaucao + (repartirCustos o c).doMunicipio = o ∧
    0 ≤ (repartirCustos o c).daCaucao ∧ 0 ≤ (repartirCustos o c).doMunicipio := by
  unfold repartirCustos
  split <;> simp <;> omega

/-- A sufficient caução leaves the municipality with nothing to pay. -/
theorem caucao_suficiente (o c : Int) (h : o ≤ c) : (repartirCustos o c).doMunicipio = 0 := by
  unfold repartirCustos
  split <;> simp <;> omega

/-! ## Art. 87: recepção das obras de urbanização -/

/-- Source: DL 555/1999 [corpo] art. 87 n.º 5 (vigor 2026-10-01). The guarantee period is five years, so the earliest day for
definitive reception is five years after the provisional one. -/
def recepcaoDefinitivaMin (provisoria : Date) : Date := Prazos.addMonths provisoria 60

/-- Source: DL 555/1999 [corpo] art. 87 n.º 1 e 2 (vigor 2026-10-01). The câmara decides on reception on the interested
party's request; it is preceded by a vistoria by a commission with the interested party (or representative) and at least two
municipal representatives. -/
def vistoriaRecepcaoValida (interessadoPresente : Bool) (representantesCamara : Nat) : Bool :=
  interessadoPresente && decide (2 ≤ representantesCamara)

/-- Source: DL 555/1999 [corpo] art. 87 n.º 3 e 4 (vigor 2026-10-01). Partial provisional receptions
are allowed even if the works were not licensed in phases, by type of work or by infrastructure
areas «que sejam funcionalmente autónomas e, como tal, possam ser afetas ao uso público»: the public
use is a condition of the areas only. -/
def recepcaoParcialAdmissivel (porTipoDeObra areaAutonoma usoPublicoPossivel : Bool) : Bool :=
  porTipoDeObra || (areaAutonoma && usoPublicoPossivel)

/-- A reception by type of work does not need the public use; one by area does. -/
theorem uso_publico_so_nas_areas (a u : Bool) :
    recepcaoParcialAdmissivel true a u = true ∧ recepcaoParcialAdmissivel false a u = (a && u) := by
  simp [recepcaoParcialAdmissivel]

/-- Source: DL 555/1999 [corpo] art. 87 n.º 1 (vigor 2026-10-01). Provisional reception follows completion; definitive
reception follows the end of the guarantee period. -/
def recepcaoDefinitivaPossivel (provisoria hoje : Date) : Bool :=
  decide ((recepcaoDefinitivaMin provisoria).key ≤ hoje.key)

/-- Definitive reception is exactly on or after the fifth anniversary of the provisional one. -/
theorem garantia_cinco_anos :
    recepcaoDefinitivaPossivel ⟨2020, 6, 1⟩ ⟨2025, 6, 1⟩ = true ∧
    recepcaoDefinitivaPossivel ⟨2020, 6, 1⟩ ⟨2025, 5, 31⟩ = false := by decide

/-! ## Art. 89, 90, 92: conservação, vistoria, despejo -/

/-- Source: DL 555/1999 [corpo] art. 89 n.º 1 (vigor 2026-10-01). Buildings need conservation works at least once every eight
years: overdue when more than eight years (96 months) have passed since the last works, without prejudice to the
duty to do whatever safety, health and aesthetics require at any time (`necessidadeSegurancaSalubridade`). -/
def conservacaoEmFalta (ultimas hoje : Date) (necessidadeSegurancaSalubridade : Bool) : Bool :=
  necessidadeSegurancaSalubridade || decide ((Prazos.addMonths ultimas 96).key < hoje.key)

/-- Source: DL 555/1999 [corpo] art. 89 n.º 2 e 3 (vigor 2026-10-01). The câmara may at any time, ex officio or on request,
order works (bad safety or health conditions; or conservation for aesthetics) or full or partial demolition of buildings
threatening ruin or endangering public health or safety. -/
def camaraPodeOrdenar (msgSeguranca msgEstetica ameacaRuina : Bool) : Bool :=
  msgSeguranca || msgEstetica || ameacaRuina

/-- Source: DL 555/1999 [corpo] art. 89 n.º 4 (vigor 2026-10-01). The notification must carry the documents needed, the time
to present them, urgent measures if any, and the time to execute, so that the addressee may incur non-compliance with the act
(in particular for arts. 91 and 100). -/
def notificacaoCompleta (elementos prazoElementos medidasUrgentesSeNecessarias prazoExecucao : Bool) : Bool :=
  elementos && prazoElementos && medidasUrgentesSeNecessarias && prazoExecucao

/-- Source: DL 555/1999 [corpo] art. 89 n.º 5 (vigor 2026-10-01). The acts are effective from notification to the owner; the
registration is made ex officio. -/
def atoEficazDesde (notificacao : Nat) : Nat := notificacao

/-- Source: DL 555/1999 [corpo] art. 89 n.º 6 (vigor 2026-10-01). The registration is cancelled on a municipal certificate
of completion of the works or compliance with the demolition, or a later title of use. -/
def registoCancelado (certidaoConclusao certidaoDemolicao tituloUtilizacaoPosterior : Bool) : Bool :=
  certidaoConclusao || certidaoDemolicao || tituloUtilizacaoPosterior

/-- Eight years to the day is not yet overdue (absent a safety need). -/
theorem oito_anos_exato :
    conservacaoEmFalta ⟨2010, 5, 5⟩ ⟨2018, 5, 5⟩ false = false ∧
    conservacaoEmFalta ⟨2010, 5, 5⟩ ⟨2018, 5, 6⟩ false = true := by decide

/-- Source: DL 555/1999 [corpo] art. 90 n.º 1 (vigor 2019-06-20). The vistoria is made by three technicians appointed by
the câmara, at least two with legal qualification to author the relevant project. -/
def tecnicosValidos (total habilitados : Nat) : Bool := decide (total = 3 ∧ 2 ≤ habilitados ∧ habilitados ≤ total)

/-- Source: DL 555/1999 [corpo] art. 90 n.º 2 (vigor 2019-06-20). The owner is notified by registered letter sent at least
seven days before the vistoria. -/
def notificacaoVistoriaTempestiva (expedicao vistoria : Nat) : Bool := decide (expedicao + 7 ≤ vistoria)

/-- Source: DL 555/1999 [corpo] art. 90 n.º 2 (vigor 2019-06-20). The notification of the owner: the
registered letter in time or, when it is not possible because the owner or their whereabouts are
unknown (`cartaPossivel = false`), the edital under the CPA, with one posted on the property. The
text gives the seven days only for the letter. -/
def proprietarioNotificado (cartaPossivel : Bool) (expedicao vistoria : Nat)
    (editalNosTermosDoCPA editalNoImovel : Bool) : Bool :=
  if cartaPossivel then notificacaoVistoriaTempestiva expedicao vistoria
  else editalNosTermosDoCPA && editalNoImovel

/-- Source: DL 555/1999 [corpo] art. 90 n.º 3 e 7 (vigor 2019-06-20). The owner may name an expert up to the eve of the
vistoria; otherwise it proceeds without the expert. -/
def peritoAteVespera (indicacao vistoria : Nat) : Bool := decide (indicacao + 1 ≤ vistoria)

/-- Source: DL 555/1999 [corpo] art. 90 n.º 4 a 6 (vigor 2019-06-20). The auto, drawn at once, must identify the property,
describe its state (including conservation level under DL 266-B/2012 art. 5), the works recommended, the answers to
questions, and be signed by all technicians and the expert (or record why not). -/
def autoVistoriaCompleto (imovel estado nivelConservacao obras respostas assinado : Bool) : Bool :=
  imovel && estado && nivelConservacao && obras && respostas && assinado

/-- Source: DL 555/1999 [corpo] art. 90 n.º 8 (vigor 2019-06-20). The formalities may be omitted for imminent risk of collapse
or grave danger to public health. -/
def vistoriaFormalidadesDispensadas (riscoDesmoronamento perigoSaudePublica : Bool) : Bool :=
  riscoDesmoronamento || perigoSaudePublica

/-- Source: DL 555/1999 [corpo] art. 90 n.º 1, 2, 7 e 8 (vigor 2019-06-20). The vistoria is regular
iff the formalities are dispensed, or the technicians are valid and the owner was notified
(`notificacaoOk`, see `proprietarioNotificado`). Without an expert of the owner it takes place all
the same (n.º 7). -/
def vistoriaRegular (dispensada tecnicosOk notificacaoOk : Bool) : Bool := dispensada || (tecnicosOk && notificacaoOk)

/-- A timely letter leaves the owner at least six days, from its dispatch to the eve, to name an
expert. The notice by edital has no such minimum. -/
theorem prazo_perito_minimo (e v : Nat) (h : notificacaoVistoriaTempestiva e v = true) :
    peritoAteVespera (v - 1) v = true ∧ e + 6 ≤ v - 1 := by
  simp [notificacaoVistoriaTempestiva, peritoAteVespera] at *
  omega

/-- Source: DL 555/1999 [corpo] art. 92 n.º 1 a 3 (vigor 2006-09-07). The câmara may order summary eviction of buildings
where art. 89 n.º 2 or 3 works must be done, if necessary to carry them out, ex officio or at the owner's request; effective
from notification to the occupants. -/
def podeOrdenarDespejo (obrasArt89 necessarioParaExecucao : Bool) : Bool := obrasArt89 && necessarioParaExecucao

/-- Source: DL 555/1999 [corpo] art. 92 n.º 4 (vigor 2006-09-07). Main reading: execution within 45 days of notification
(`dia` between the notification and day 45), or at once if imminent collapse or grave health danger. -/
def despejoOkA (notif dia : Nat) (risco : Bool) : Bool :=
  decide (notif ≤ dia) && (risco || decide (dia ≤ notif + 45))

/-- Alternative reading of art. 92 n.º 4: 45 days is a waiting period, shortened to nothing in the risk case. -/
def despejoOkB (notif dia : Nat) (risco : Bool) : Bool :=
  decide (notif ≤ dia) && (risco || decide (notif + 45 ≤ dia))

/-- The readings coincide only on the 45th day when there is no risk. -/
theorem despejo_leituras (notif dia : Nat) :
    (despejoOkA notif dia false = despejoOkB notif dia false) ↔ (dia < notif ∨ dia = notif + 45) := by
  rw [Bool.eq_iff_iff]
  simp [despejoOkA, despejoOkB]
  omega

/-- With risk both readings accept any execution from notification onwards. -/
theorem despejo_risco (notif dia : Nat) : despejoOkA notif dia true = despejoOkB notif dia true := by
  simp [despejoOkA, despejoOkB]

/-! ## Art. 99-A: contraordenações urbanísticas -/

/-- Source: DL 555/1999 [corpo] art. 99-A n.º 1 (vigor 2026-10-01). An urbanistic contraordenação is any unlawful and
blameworthy fact fulfilling a legal type that breaches legal or regulatory provisions on urbanistic operations and for
which a coima is set. -/
def contraordenacaoUrbanistica (ilicito censuravel tipoLegalViolaNormasUrbanisticas coimaCominada : Bool) : Bool :=
  ilicito && censuravel && tipoLegalViolaNormasUrbanisticas && coimaCominada

/-- Source: DL 555/1999 [corpo] art. 99-A n.º 3 (vigor 2026-10-01). Responsible are persons (natural or legal, even irregularly
constituted) and equivalent entities who commit the act or, by omission, fail to take the action that would avoid it. -/
def responsavel (praticouFacto omitiuAcaoAdequada : Bool) : Bool := praticouFacto || omitiuAcaoAdequada

/-- Source: DL 555/1999 [corpo] art. 99-A n.º 4 (vigor 2026-10-01). Decisions and measures in the proceeding can be challenged
in court by the person concerned, except those merely preparing the final decision to file or fine that do not affect rights. -/
def medidaImpugnavel (soPreparaDecisaoFinal colideComDireitos : Bool) : Bool :=
  !soPreparaDecisaoFinal || colideComDireitos

/-- No coima, no urbanistic contraordenação. -/
theorem sem_coima_sem_contraordenacao (a b c : Bool) : contraordenacaoUrbanistica a b c false = false := by
  simp [contraordenacaoUrbanistica]

/-- A preparatory measure that touches rights is still challengeable. -/
theorem preparatoria_com_direitos : medidaImpugnavel true true = true := by decide

/-! ## Art. 102-A: legalização -/

/-- Documents listed in art. 102-A n.º 4. -/
inductive Doc
  | calendarizacao | estimativaCusto | caucao | seguroConstrucao | seguroAcidentes
  | titulosHabilitantes | livroObra | planoSeguranca
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 4 (vigor 2015-01-07). When no enlargement or alteration works are to be done,
the eight listed documents (calendar, cost estimate, caução, construction insurance, work-accident insurance, builder's
titles, livro de obra, health and safety plan) are not required. -/
def documentoDispensado (haObrasAmpliacaoOuAlteracao : Bool) (_d : Doc) : Bool := !haObrasAmpliacaoOuAlteracao

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 1 (vigor 2015-01-07). The câmara must notify the interested parties to legalize,
fixing a period, if the operation is illegal and can be brought into conformity. -/
def camaraNotificaLegalizacao (operacaoIlegal possivelConformidade : Bool) : Bool := operacaoIlegal && possivelConformidade

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 5 (vigor 2015-01-07). A technical rule may be waived if compliance became
impossible or unreasonable, provided the conditions in force at the date of the operation were met, which the applicant
must prove. -/
def normaTecnicaDispensavel (impossivelOuIrrazoavel cumpriuCondicoesDaData provadoPeloRequerente : Bool) : Bool :=
  impossivelOuIrrazoavel && cumpriuCondicoesDaData && provadoPeloRequerente

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 6 (vigor 2015-01-07). The câmara answers a request for information on the
legalization within 15 days at most. -/
def informacaoLegalizacaoFim (pedido : Nat) : Nat := pedido + 15

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 8, 9 e 11 (vigor 2015-01-07). If the interested
parties do not act, the câmara may legalize ex officio, charging the fees set by municipal
regulation, only if no stability calculations are needed and the works meet the urbanistic
parameters of the plans (`cumpreParametrosIGT`), the one thing the act recognises. -/
def legalizacaoOficiosaPossivel
    (interessadosNaoPromoveram exigeCalculosEstabilidade cumpreParametrosIGT : Bool) : Bool :=
  interessadosNaoPromoveram && !exigeCalculosEstabilidade && cumpreParametrosIGT

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 10 (vigor 2015-01-07). Unpaid fees after notification lead to tax enforcement
of the amount assessed. -/
def execucaoFiscalDasTaxas (notificadoPagamento pagou : Bool) : Bool := notificadoPagamento && !pagou

/-- Source: DL 555/1999 [corpo] art. 102-A n.º 11 (vigor 2015-01-07). Ex officio legalization only recognizes compliance with
the urbanistic parameters of the territorial plans, under reserve of third-party rights; it does not recognize other conformity. -/
def efeitoLegalizacaoOficiosa (cumpreParametrosIGT : Bool) : Bool := cumpreParametrosIGT

/-- If works are to be done, no document is dispensed by n.º 4; if none are, all are. -/
theorem dispensa_total_ou_nula (o : Bool) (d : Doc) : documentoDispensado o d = !o := rfl

/-- Ex officio legalization is impossible when stability calculations are needed. -/
theorem oficiosa_exclui_estabilidade (a c : Bool) :
    legalizacaoOficiosaPossivel a true c = false := by
  simp [legalizacaoOficiosaPossivel]

/-- Nor when the works do not meet the parameters. -/
theorem oficiosa_exige_parametros (a e : Bool) : legalizacaoOficiosaPossivel a e false = false := by
  simp [legalizacaoOficiosaPossivel]

/-! ## Art. 102-B and 104: embargo -/

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 1 (vigor 2026-10-01). The president may embargo urbanization, building or
demolition works or land remodelling when executed without the licence, comunicação or informação prévia with the effects of
art. 17 n.º 2 (a); not as per the project or conditions, except art. 83 (b); or in breach of legal norms (c). -/
def presidentePodeEmbargar (semTitulo desconformeProjetoOuCondicoes ressalvaArt83 violaNormas : Bool) : Bool :=
  semTitulo || (desconformeProjetoOuCondicoes && !ressalvaArt83) || violaNormas

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 2 (vigor 2026-10-01). The notification binds to suspend the works if made to
any of: the works director, the holder of the title, the owner (when possible), or whoever is executing the works on site. -/
def embargoObriga (aoDiretor aoTitular aoProprietario aQuemExecuta : Bool) : Bool :=
  aoDiretor || aoTitular || aoProprietario || aQuemExecuta

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 3 a 5 (vigor 2026-10-01). The auto of embargo, drawn at once, must contain the
mandatory elements of n.º 3; if partial, it must say so and identify the part (n.º 5); drawn in duplicate and signed (n.º 4). -/
structure AutoEmbargo where
  funcionario : Bool
  testemunhas : Bool
  notificado : Bool
  dataHoraLocal : Bool
  razoes : Bool
  estadoObra : Bool
  ordemSuspensaoEPrazo : Bool
  cominacoes : Bool
  duplicadoAssinado : Bool
  parcial : Bool
  parteIdentificada : Bool

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 3 a 5 (vigor 2026-10-01). Whether the auto has all required content. -/
def autoEmbargoCompleto (a : AutoEmbargo) : Bool :=
  a.funcionario && a.testemunhas && a.notificado && a.dataHoraLocal && a.razoes && a.estadoObra &&
    a.ordemSuspensaoEPrazo && a.cominacoes && a.duplicadoAssinado && (!a.parcial || a.parteIdentificada)

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 6 (vigor 2026-10-01). The auto is notified and put on the information system
within five working days (`c` is the working-day calendar, `dia` the day of the embargo). -/
def autoNotificadoFim (c : Nat → Bool) (dia : Nat) : Nat := Prazos.addC c dia 5

/-- Source: DL 555/1999 [corpo] art. 102-B n.º 8 (vigor 2026-10-01). The embargo, its cessation and its caducity are
registered in the land registry. -/
def embargoRegistavel (_evento : Nat) : Bool := true

/-- Source: DL 555/1999 [corpo] art. 104 n.º 2 (vigor 1900-01-01). End of the period: the fixed one, or else six months from
the embargo, extended once by an equal period. -/
def embargoFim (inicio : Date) (prazoFixado : Option Date) (prorrogado : Bool) : Date :=
  match prazoFixado with
  | some d => d
  | none => Prazos.addMonths inicio (if prorrogado then 12 else 6)

/-- Source: DL 555/1999 [corpo] art. 104 n.º 1 e 2 (vigor 1900-01-01). The embargo lapses when a final decision on the legal
situation of the works is given, or at the end of the set period; if none was set, it lapses if no final decision comes
within six months, extendable once for an equal period. `decisao` is the day of the final decision, if any. -/
def embargoCaduca (inicio : Date) (prazoFixado : Option Date) (decisao : Option Date) (prorrogado : Bool) : Date :=
  match decisao with
  | some d => if d.key < (embargoFim inicio prazoFixado prorrogado).key then d else embargoFim inicio prazoFixado prorrogado
  | none => embargoFim inicio prazoFixado prorrogado

/-- A final decision always ends the embargo no later than the deadline. -/
theorem caduca_no_maximo_no_prazo (i : Date) (p : Option Date) (d : Date) (e : Bool) :
    (embargoCaduca i p (some d) e).key ≤ (embargoCaduca i p none e).key := by
  unfold embargoCaduca
  dsimp only
  split <;> omega

/-- With no fixed period and no decision, the embargo lapses after six months, or twelve if extended once. -/
theorem embargo_sem_prazo_exemplo :
    embargoCaduca ⟨2024, 1, 31⟩ none none false = ⟨2024, 7, 31⟩ ∧
    embargoCaduca ⟨2024, 1, 31⟩ none none true = ⟨2025, 1, 31⟩ := by decide

/-- The last day for the notification is at least five calendar days after the day of the embargo.
It is the end of the period: the notification may be made before it. -/
theorem autoFim_minimo (c : Nat → Bool) (d : Nat) : d + 5 ≤ autoNotificadoFim c d := Prazos.addC_ge c d 5

/-! ## Art. 106: demolição e reposição -/

/-- Source: DL 555/1999 [corpo] art. 106 n.º 1 e 2 (vigor 2008-03-02). The president may order total
or partial demolition, setting a deadline, unless it can be avoided because the works can be
licensed or notified, or be brought into conformity by correction works. N.º 2 speaks only of the
demolition, so this exception does not cover the order to restore the land. -/
def podeOrdenarDemolicao (suscetivelLicenciamentoOuComunicacao conformavelPorCorrecoes : Bool) : Bool :=
  !(suscetivelLicenciamentoOuComunicacao || conformavelPorCorrecoes)

/-- Source: DL 555/1999 [corpo] art. 106 n.º 3 (vigor 2008-03-02). The interested party is heard first, with 15 days from
notification to comment. -/
def audicaoDemolicaoFim (notif : Nat) : Nat := notif + 15

/-- Source: DL 555/1999 [corpo] art. 106 n.º 4 (vigor 2008-03-02). After the set period, if the order is not met, the president
orders demolition or restoration at the offender's cost. -/
def camaraDemoleAExpensasDoInfrator (prazoFim hoje : Nat) (cumprida : Bool) : Bool := decide (prazoFim < hoje) && !cumprida

/-- Source: DL 555/1999 [corpo] art. 106 n.º 3 (vigor 2008-03-02). The order is valid only if preceded by the hearing. -/
def ordemDemolicaoValida (podeOrdenar audicaoFeita : Bool) : Bool := podeOrdenar && audicaoFeita

/-- A work that can be licensed cannot be demolished. -/
theorem licenciavel_nao_demole (b : Bool) : podeOrdenarDemolicao true b = false := by
  simp [podeOrdenarDemolicao]

/-! ## Art. 107 and 108: posse administrativa, despesas -/

/-- Source: DL 555/1999 [corpo] art. 107 n.º 1 (vigor 2019-06-20). On non-compliance with a legality measure the president may
take administrative possession of the property to carry it out coercively. -/
def podeTomarPosse (medidaIncumprida : Bool) : Bool := medidaIncumprida

/-- Source: DL 555/1999 [corpo] art. 107 n.º 2 e 3 (vigor 2019-06-20). The act is notified by registered letter with return
receipt to the owner and other holders of real rights; if impossible, by edital (posted on the property). -/
def notificacaoPosseValida (cartaRegistadaAR editalAfixado cartaImpossivel : Bool) : Bool :=
  (!cartaImpossivel && cartaRegistadaAR) || (cartaImpossivel && editalAfixado)

/-- Source: DL 555/1999 [corpo] art. 107 n.º 10 a 12 (vigor 2019-06-20). Coercive demolition or correction works must be
done in the prazo given to the addressee, counted from the start of the posse; it may be extended as public works
allow (`prorrogacao`) and is suspended during contracting procedures up to 150 days (`suspensao`). Result: last day. -/
def posseEnd (inicioPosse prazo prorrogacao suspensao : Nat) : Nat :=
  inicioPosse + prazo + prorrogacao + min suspensao 150

/-- Source: DL 555/1999 [corpo] art. 107 n.º 8 (vigor 2019-06-20). Literal reading: the posse lapses at the end of the prazo
fixed for it, ignoring extension and suspension. -/
def posseEndLiteral (inicioPosse prazo : Nat) : Nat := inicioPosse + prazo

/-- The suspension counts for at most 150 days. -/
theorem suspensao_limitada (i p e s : Nat) : posseEnd i p e s ≤ i + p + e + 150 := by
  unfold posseEnd; omega

/-- Extension or suspension makes the two readings differ; without them they agree. -/
theorem posse_leituras (i p : Nat) (e s : Nat) :
    posseEnd i p e s = posseEndLiteral i p ↔ (e = 0 ∧ s = 0) := by
  unfold posseEnd posseEndLiteral; omega

/-- Source: DL 555/1999 [corpo] art. 108 n.º 1 (vigor 2019-06-20). The expenses of coercive execution, including rehousing
costs, indemnities and sanctions the Administration must bear, are the offender's debt. -/
def dividaInfrator (despesas realojamento indemnizacoes sancoes : Cents) : Cents :=
  despesas + realojamento + indemnizacoes + sancoes

/-- Source: DL 555/1999 [corpo] art. 108 n.º 2 (vigor 2019-06-20). If not paid voluntarily within 20 days of notification and
the debtor proposed no alternative (dação em cumprimento, consignação de rendimentos), the debt is collected by tax
enforcement on the certificate. -/
def execucaoFiscal (notif hoje : Nat) (pago propostaAlternativa : Bool) : Bool :=
  decide (notif + 20 < hoje) && !pago && !propostaAlternativa

/-- Source: DL 555/1999 [corpo] art. 108 n.º 3 (vigor 2019-06-20). Instead of tax enforcement and by a proportionality
judgement, the câmara may choose forced letting, notifying the owner of place, day and hour of the transfer of possession. -/
def optaArrendamentoForcado (juizoProporcionalidade notificacaoComLocalDiaHora : Bool) : Bool :=
  juizoProporcionalidade && notificacaoComLocalDiaHora

/-- Source: DL 555/1999 [corpo] art. 108 n.º 4 (vigor 2019-06-20). The credit has a real-estate privilege over the lot or land,
ranking after the credits of art. 748 b) of the Civil Code. -/
def privilegioImobiliario (_credito : Cents) : Bool := true

/-- The debt is monotone in each component. -/
theorem divida_mono (d d' r i s : Int) (h : d ≤ d') : dividaInfrator d r i s ≤ dividaInfrator d' r i s := by
  unfold dividaInfrator
  have := Int.add_le_add_right (Int.add_le_add_right (Int.add_le_add_right h r) i) s
  exact this

/-- Paying on the 20th day (last day) is not yet enforceable; the 21st is. -/
theorem vinte_dias : execucaoFiscal 0 20 false false = false ∧ execucaoFiscal 0 21 false false = true := by decide

/-! ## Art. 108-B: arrendamento forçado -/

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 1 (vigor 1900-01-01). Forced letting may be chosen only after the 20-day period of
art. 108 n.º 2 without payment. -/
def podeArrendamentoForcado (notif hoje : Nat) (divida : Cents) : Bool := decide (notif + 20 < hoje) && decide (0 < divida)

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 6 e 7 (vigor 1900-01-01). Smallest INE statistical unit, among those given from
smallest to largest, with a published median rent per m² of new family-dwelling lets. -/
def medianaRelevante (medianas : List (Option Cents)) : Option Cents := medianas.findSome? id

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 6 (vigor 1900-01-01). The rent per m² of a new lease cannot be less than 80 % of
the median rent per m² (exact: rent × 100 000 ≥ median × 80 000 in cents × milli-percent). -/
def rendaAdmissivel (rendaPorM2 mediana : Cents) : Bool := decide (scaled mediana 80000 ≤ rendaPorM2 * 100000)

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 8 a) (vigor 1900-01-01). Except in direct
administration, the choice follows the request of three quotes (`pedidos`) on a caderno de encargos,
«se outro procedimento mais exigente não resultar da lei». If one does (`leiExigeMais`), what counts
is having followed it, not the quotes. -/
def procedimentoEscolhaRegular
    (administracaoDireta leiExigeMais seguiuMaisExigente cadernoDeEncargos : Bool)
    (pedidos : Nat) : Bool :=
  administracaoDireta ||
    (if leiExigeMais then seguiuMaisExigente else cadernoDeEncargos && decide (3 ≤ pedidos))

/-- Where the law imposes a more demanding procedure, the number of quotes does not decide. -/
theorem mais_exigente_afasta_orcamentos (s c : Bool) (p : Nat) :
    procedimentoEscolhaRegular false true s c p = s := by
  simp [procedimentoEscolhaRegular]

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 8 a) (vigor 1900-01-01). The lowest of the quotes
received, however many answered the request (`procedimentoEscolhaRegular`). -/
def escolheEmpreiteiro (orcamentos : List Cents) : Option Cents :=
  orcamentos.foldl (fun acc o => match acc with | none => some o | some m => some (min m o)) none

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 8 b) e 9 (vigor 1900-01-01). New debt after works. -/
def dividaAposObras (divida custoFinal : Cents) : Cents := divida + custoFinal

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 11 (vigor 1900-01-01). The owner wishing to retake possession gives written
notice 120 days ahead, with proof of full payment if anything is outstanding: earliest retake day, or none. -/
def retomaPosseDia (aviso : Nat) (divida : Cents) (comprovativoPagamentoIntegral : Bool) : Option Nat :=
  if decide (0 < divida) && !comprovativoPagamentoIntegral then none else some (aviso + 120)

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 12 (vigor 1900-01-01). With the debt fully paid and the owner not retaking
possession within 20 days (or owner unknown), the câmara may let the property again. -/
def podeVoltarArrendar (divida : Cents) (diasSemRetomar : Nat) (proprietarioDesconhecido : Bool) : Bool :=
  decide (divida ≤ 0) && (proprietarioDesconhecido || decide (20 < diasSemRetomar))

/-- Source: DL 555/1999 [corpo] art. 108-B n.º 4 e 10 (vigor 1900-01-01). The registration is cancelled only on a municipal
certificate that no debt exists. -/
def registoArrendamentoCancelavel (divida : Cents) : Bool := decide (divida = 0)

/-- The floor is below the median (for a positive median) and monotone. -/
theorem renda_piso (m : Int) (h : 0 < m) : rendaAdmissivel m m = true := by
  simp [rendaAdmissivel, scaled]; omega

/-- A rent admissible against a median is admissible against any smaller median. -/
theorem renda_mono (r m m' : Int) (h : m' ≤ m) (ha : rendaAdmissivel r m = true) : rendaAdmissivel r m' = true := by
  simp [rendaAdmissivel, scaled] at *
  have := Int.mul_le_mul_of_nonneg_right h (by omega : (0:Int) ≤ 80000)
  omega

/-- 79 % of the median is not enough; 80 % is. -/
theorem renda_80_exemplo :
    rendaAdmissivel 79 100 = false ∧ rendaAdmissivel 80 100 = true := by decide

/-- Retaking possession cannot be earlier than 120 days after the notice. -/
theorem retoma_minimo (a : Nat) (d : Cents) (b : Bool) (x : Nat) (h : retomaPosseDia a d b = some x) : a + 120 = x := by
  unfold retomaPosseDia at h
  split at h <;> simp_all

/-! ## Art. 110: direito à informação -/

/-- Source: DL 555/1999 [corpo] art. 110 n.º 1 e 2 (vigor 2015-01-07). Information on plans in force and on the state of own
files must be given ex officio (no order needed) within 15 days of the request. -/
def informacaoFim (pedido : Nat) : Nat := pedido + 15

/-- Source: DL 555/1999 [corpo] art. 110 n.º 3 e 4 (vigor 2015-01-07). Access to files and certificates must be requested in
writing (unless electronic consultation) and is given without any order within 10 days of the request. -/
def acessoProcessoFim (pedido : Nat) : Nat := pedido + 10

/-- Source: DL 555/1999 [corpo] art. 110 n.º 4 (vigor 2015-01-07). The request must be in writing, except for electronic
consultation. -/
def pedidoAcessoRegular (porEscrito consultaEletronica : Bool) : Bool := porEscrito || consultaEletronica

/-- Source: DL 555/1999 [corpo] art. 110 n.º 5 (vigor 2015-01-07). The câmara sets aside at least one day a week for citizens. -/
def diasAtendimentoSuficientes (porSemana : Nat) : Bool := decide (1 ≤ porSemana)

/-- Source: DL 555/1999 [corpo] art. 110 n.º 6 (vigor 2015-01-07). The rights of n.ºs 1 and 3 extend to those who prove a
legitimate interest and, for diffuse interests defined by law, to any citizen with civil and political rights and to
associations and foundations defending them. -/
def temDireitoInformacao (interessadoDirecto interesseLegitimoProvado cidadaoInteresseDifuso associacaoOuFundacaoDifusos : Bool) : Bool :=
  interessadoDirecto || interesseLegitimoProvado || cidadaoInteresseDifuso || associacaoOuFundacaoDifusos

/-- Access to files is always due earlier than general information. -/
theorem acesso_antes_informacao (p : Nat) : acessoProcessoFim p < informacaoFim p := by
  unfold acessoProcessoFim informacaoFim; omega

/-! ## Art. 114: impugnação administrativa -/

/-- Outcome of an administrative challenge. -/
inductive Impugnacao | pendente | decidida | deferidaTacitamente
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 114 n.º 3 (vigor 2026-10-01). The challenge must be decided
within «30 dias contados da respetiva apresentação»; at the end of that period without a decision it
is deemed granted. `decisao` is the day of the decision, if any; one dated before the filing does
not decide it. -/
def estadoImpugnacao (apresentada hoje : Nat) (decisao : Option Nat) : Impugnacao :=
  match decisao with
  | some d =>
      if apresentada ≤ d ∧ d ≤ apresentada + 30 ∧ d ≤ hoje then .decidida
      else if apresentada + 30 < hoje then .deferidaTacitamente else .pendente
  | none => if apresentada + 30 < hoje then .deferidaTacitamente else .pendente

/-- A decision dated before the filing does not decide the challenge. -/
theorem decisao_anterior_nao_decide (a h d : Nat) (hd : d < a) :
    estadoImpugnacao a h (some d) = estadoImpugnacao a h none := by
  have h1 : ¬ a ≤ d := by omega
  simp [estadoImpugnacao, h1]

/-- Source: DL 555/1999 [corpo] art. 114 n.º 1 e 2 (vigor 2026-10-01). Express opinions may be challenged administratively on
their own; opinions given in a procedural conference are challenged before the coordinating entity. -/
def impugnarPerante (emConferenciaProcedimental : Bool) : Bool := emConferenciaProcedimental

/-- Deemed grant happens only after the thirtieth day has passed, never earlier. -/
theorem deferimento_so_depois (a h : Nat) (d : Option Nat) (e : estadoImpugnacao a h d = .deferidaTacitamente) :
    a + 30 < h := by
  unfold estadoImpugnacao at e
  split at e <;> (try split at e) <;> simp_all <;> (try split at e) <;> simp_all

/-- A decision on the thirtieth day prevents the deemed grant. -/
theorem decisao_no_dia_30 (a : Nat) : estadoImpugnacao a (a + 31) (some (a + 30)) = .decidida := by
  simp [estadoImpugnacao]

end Law.Acts.DL_555_1999.P002
