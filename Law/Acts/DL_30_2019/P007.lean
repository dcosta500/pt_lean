import Law.Common

/-!
# DL 30/2019 (plano de intervenção para residências de estudantes), batch 007

## Articles formalized
* decreto art. 4 (consulta prévia with at least three invitees for below-threshold contracts on annex II / III
  properties, decision to contract by 2019-12-31, extended for classified goods by the licensing time),
* decreto art. 5 (financing requests by 2019-06-30: Lei 62/2007 art. 115 n.º 2 authorisation dispensed, except for a
  mortgage on property the institution does not own),
* decreto art. 8 (30-day information deadline; 120-day access window, both from entry into force),
* decreto art. 9 (60-day viability communication, extendable by up to 60 days in complex cases with notification),
* anexo art. 3 (10-year horizon, annual revision) and anexo art. 18 (revision by 31 March of each year),
* anexo art. 14 (protocol contents; IHRU collaboration only for works up to 150 000 €),
* anexo art. 16 (30-day communication to DGES; yearly survey by 31 January).

Triaged: anexo art. 7 (only points to Lei 36/2018 art. 6 n.os 3 and 4).

## Modelling choices and readings
* Entry into force: decreto art. 12, "no dia seguinte ao da sua publicação"; publication 2019-02-26 is taken from the
  DB header of the act (Diário da República n.º 40/2019, Série I de 2019-02-26), giving 2019-02-27.
* Day-counted periods ("30 dias", "60 dias", "120 dias") are counted as calendar days from the triggering event,
  excluding that day (`Date.addDays`); the text does not say working days.
* Art. 4 n.º 1: the EU threshold of Directive 2014/24/UE art. 4 and the contract value are parameters. Art. 4 n.º 2:
  "estende-se pelo período de tempo necessário para a obtenção de licença" is read as the 2019-12-31 deadline moved
  forward by the number of days the licence takes (an input).
* Art. 9 n.º 2: "prorrogar o prazo ... até 60 dias" is read as an extension of at most 60 additional days (read as a
  total of 60 days it would extend nothing, since n.º 1 already gives 60).
* Anexo art. 3: the start of the 10-year horizon is not stated; plan years are indexed from 1.
* Judgment facts ("especial complexidade", the protocol's contents, membership of annexes II / III, classified status)
  are `Bool` inputs.

## Theorems
* `art4_extensao_so_bens_classificados`, `art4_classificado_prazo_estendido`: only classified goods get a later deadline.
* `art5_pedido_tardio_exige_autorizacao`, `art5_hipoteca_alheia_exige_autorizacao`.
* `art9_prazo_maximo_eq_fim_acesso`: the latest possible viability communication (60 + 60 days) falls on the very day
  the 120-day access window of art. 8 n.º 2 ends, so the access window always covers the whole analysis period.
* `art8_informacao_antes_fim_acesso`, `art16_inquerito_antes_revisao`.

## Findings
None.

## Notes (not findings)
* Art. 4 is in the DB in a later version (vigor 2019-07-17). Its 2019 deadlines and that of art. 5 are spent on their
  own terms unless extended elsewhere; that is not examined here.
* Art. 14 n.º 4 ("o disposto no artigo anterior") points to anexo art. 13, not read in this batch; not formalized.
-/

namespace Law.Acts.DL_30_2019.P007

open Law

/-- Source: DL 30/2019 [decreto] art. 12 (vigor 1900-01-01). Publication date (DB header) of the act. -/
def publicacao : Date := ⟨2019, 2, 26⟩

/-- Source: DL 30/2019 [decreto] art. 12 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

example : entradaEmVigor = ⟨2019, 2, 27⟩ := by decide +kernel

/-! ## Decreto art. 4 -/

/-- Source: DL 30/2019 [decreto] art. 4 n.º 1 (vigor 2019-07-17). Base deadline for the decision to contract. -/
def art4PrazoBase : Date := ⟨2019, 12, 31⟩

/-- Source: DL 30/2019 [decreto] art. 4 n.º 1 (vigor 2019-07-17). Minimum number of entities invited. -/
def art4MinConvidados : Nat := 3

/-- Source: DL 30/2019 [decreto] art. 4 n.º 2 (vigor 2019-07-17). Deadline for the decision to contract: for classified
goods it extends by the time needed to obtain the licence (Lei 107/2001, DL 555/99). -/
def art4Prazo (bemClassificado : Bool) (diasLicenca : Nat) : Date :=
  if bemClassificado then art4PrazoBase.addDays diasLicenca else art4PrazoBase

/-- Source: DL 30/2019 [decreto] art. 4 n.º 1 (vigor 2019-07-17). The special regime applies: value below the EU
threshold, property listed in annex II or III, decision to contract within the (possibly extended) deadline. -/
def art4RegimeAplicavel (valor limiarUE : Cents) (imovelAnexoIIouIII bemClassificado : Bool)
    (diasLicenca : Nat) (decisaoContratar : Date) : Bool :=
  decide (valor < limiarUE) && imovelAnexoIIouIII && decide (decisaoContratar ≤ art4Prazo bemClassificado diasLicenca)

/-- Source: DL 30/2019 [decreto] art. 4 n.º 1 (vigor 2019-07-17). When the regime applies, the procedure must be a
consulta prévia with at least three invitees. -/
def art4ProcedimentoConforme (aplicavel consultaPrevia : Bool) (convidados : Nat) : Bool :=
  !aplicavel || (consultaPrevia && decide (art4MinConvidados ≤ convidados))

theorem art4_extensao_so_bens_classificados (d : Nat) : art4Prazo false d = art4PrazoBase := rfl

/-- A decision taken on 2020-03-01 is within the regime only for a classified good whose licence took 90 days. -/
theorem art4_classificado_prazo_estendido :
    art4RegimeAplicavel 1 2 true true 90 ⟨2020, 3, 1⟩ = true ∧
    art4RegimeAplicavel 1 2 true false 90 ⟨2020, 3, 1⟩ = false := by decide +kernel

/-! ## Decreto art. 5 -/

/-- Source: DL 30/2019 [decreto] art. 5 (vigor 1900-01-01). Last day to file the financing request. -/
def art5PrazoPedido : Date := ⟨2019, 6, 30⟩

/-- Source: DL 30/2019 [decreto] art. 5 (vigor 1900-01-01). Whether the Lei 62/2007 art. 115 n.º 2 authorisation is
still required for a financing request by a higher-education institution (IFRRU or Reabilitar para Arrendar). -/
def art5AutorizacaoExigida (viaIFRRUouReabilitar : Bool) (apresentacao : Date)
    (hipotecaImovelAlheio : Bool) : Bool :=
  !(viaIFRRUouReabilitar && decide (apresentacao ≤ art5PrazoPedido) && !hipotecaImovelAlheio)

theorem art5_pedido_tardio_exige_autorizacao (v h : Bool) (d : Date) (hd : ¬ d ≤ art5PrazoPedido) :
    art5AutorizacaoExigida v d h = true := by
  simp [art5AutorizacaoExigida, hd]

theorem art5_hipoteca_alheia_exige_autorizacao (v : Bool) (d : Date) :
    art5AutorizacaoExigida v d true = true := by
  simp [art5AutorizacaoExigida]

/-! ## Decreto arts. 8 and 9 -/

/-- Source: DL 30/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Deadline for the asset manager to send the
information (DL 150/2017 art. 4 n.º 2 elements plus items a) to e), when they exist) to the FNRE manager. -/
def art8PrazoInformacao : Date := entradaEmVigor.addDays 30

/-- Source: DL 30/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The asset manager complied: sent on time, each of
items a) to e) included when it exists. -/
def art8InformacaoConforme (envio : Date) (existe enviado : Fin 5 → Bool) : Bool :=
  decide (envio ≤ art8PrazoInformacao) && (List.finRange 5).all (fun i => !existe i || enviado i)

/-- Source: DL 30/2019 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The FNRE manager may enter annex II properties for
surveys during the 120 days after entry into force. -/
def art8AcessoPermitido (imovelAnexoII : Bool) (d : Date) : Bool :=
  imovelAnexoII && decide (entradaEmVigor < d) && decide (d ≤ entradaEmVigor.addDays 120)

/-- Source: DL 30/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Base deadline for communicating the evaluation and
the conclusions on fitness for the FNRE. -/
def art9PrazoBase : Nat := 60

/-- Source: DL 30/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Maximum extension in cases of special complexity. -/
def art9ProrrogacaoMax : Nat := 60

/-- Source: DL 30/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Deadline for the viability communication: the
extension counts only in a case of special complexity notified to the asset manager and the institutions, capped at 60
days. -/
def art9Prazo (especialComplexidade notificado : Bool) (prorrogacao : Nat) : Date :=
  if especialComplexidade && notificado then
    entradaEmVigor.addDays (art9PrazoBase + min prorrogacao art9ProrrogacaoMax)
  else entradaEmVigor.addDays art9PrazoBase

theorem art9_prazo_maximo_eq_fim_acesso :
    art9Prazo true true art9ProrrogacaoMax = entradaEmVigor.addDays 120 := by decide +kernel

theorem art9_sem_notificacao_sem_prorrogacao (c : Bool) (p : Nat) :
    art9Prazo c false p = entradaEmVigor.addDays 60 := by
  simp [art9Prazo, art9PrazoBase]

theorem art8_informacao_antes_fim_acesso :
    art8PrazoInformacao < entradaEmVigor.addDays 120 := by decide +kernel

/-! ## Anexo arts. 3 and 18 -/

/-- Source: DL 30/2019 [anexo] art. 3 (vigor 1900-01-01). Time horizon of the plan, in years. -/
def anexo3HorizonteAnos : Nat := 10

/-- Source: DL 30/2019 [anexo] art. 3 (vigor 1900-01-01). A plan year (indexed from 1) lies within the horizon. -/
def anexo3DentroHorizonte (anoPlano : Nat) : Bool := decide (1 ≤ anoPlano ∧ anoPlano ≤ anexo3HorizonteAnos)

/-- Source: DL 30/2019 [anexo] art. 18 (vigor 1900-01-01). Deadline for the yearly revision of the plan (despacho of the
minister, after hearing CRUP, CCISP and the student associations). -/
def anexo18PrazoRevisao (ano : Nat) : Date := ⟨ano, 3, 31⟩

/-- Source: DL 30/2019 [anexo] art. 18 (vigor 1900-01-01). A yearly revision is valid: by despacho, by 31 March, with the
three consultations held. -/
def anexo18RevisaoConforme (ano : Nat) (despacho ouvidoCRUP ouvidoCCISP ouvidasAssociacoes : Bool) (d : Date) : Bool :=
  despacho && ouvidoCRUP && ouvidoCCISP && ouvidasAssociacoes && d.y == ano && decide (d ≤ anexo18PrazoRevisao ano)

/-! ## Anexo art. 14 -/

/-- Source: DL 30/2019 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Ceiling on the value of works for IHRU collaboration. -/
def anexo14TetoObras : Cents := 15000000

/-- Source: DL 30/2019 [anexo] art. 14 n.º 3 (vigor 1900-01-01). IHRU may collaborate (contract management or financing)
when the conservation or adaptation works are worth at most 150 000 €. -/
def anexo14IHRUPodeColaborar (valorObras : Cents) : Bool := decide (valorObras ≤ anexo14TetoObras)

/-- Source: DL 30/2019 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The management protocol contains items a) and b) and a
management model open to students of every public or private institution with programmes in the municipality. -/
def anexo14ProtocoloConforme (identificacao periodo abertoTodasInstituicoesConcelho : Bool) : Bool :=
  identificacao && periodo && abertoTodasInstituicoesConcelho

theorem anexo14_teto_monotono (a b : Cents) (h : a ≤ b) (hb : anexo14IHRUPodeColaborar b = true) :
    anexo14IHRUPodeColaborar a = true := by
  simp only [anexo14IHRUPodeColaborar, decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-! ## Anexo art. 16 -/

/-- Source: DL 30/2019 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Deadline for the communication to DGES, 30 days after
the procedure to create accommodation starts. -/
def anexo16PrazoComunicacao (inicioProcedimento : Date) : Date := inicioProcedimento.addDays 30

/-- Source: DL 30/2019 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The communication is complete (location, number of
students, expected opening date, and the increment when an existing residence is requalified) and on time. -/
def anexo16ComunicacaoConforme (inicio envio : Date) (localizacao numEstudantes dataPrevista : Bool)
    (requalificacao incremento : Bool) : Bool :=
  decide (envio ≤ anexo16PrazoComunicacao inicio) && localizacao && numEstudantes && dataPrevista &&
    (!requalificacao || incremento)

/-- Source: DL 30/2019 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Deadline for DGES's yearly survey of institutions. -/
def anexo16PrazoInquerito (ano : Nat) : Date := ⟨ano, 1, 31⟩

theorem art16_inquerito_antes_revisao (ano : Nat) : anexo16PrazoInquerito ano < anexo18PrazoRevisao ano := by
  show ano * 10000 + 1 * 100 + 31 < ano * 10000 + 3 * 100 + 31
  omega

end Law.Acts.DL_30_2019.P007
