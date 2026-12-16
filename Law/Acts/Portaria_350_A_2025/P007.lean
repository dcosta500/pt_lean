import Law.Common

/-!
# Portaria 350-A/2025 (electronic processing of court cases), part 7

## Articles formalized
Corpo: 5 (forms and annexes; n.º 5 physical delivery of documents within 5 days: paper weight outside 50..127 g/m2,
formats above A4, risk of damage), 9 (filings signed by several lawyers: 2-day adhesion deadline with its two triggers,
late adhesion only by autonomous request, non-adhesion means the filing is not theirs), 10 (20 MB ceiling and the
routing of oversized filings and documents: next-day split, 5-day physical delivery, 1 GB USB rule, no duplicates),
11 (60-day download window of the delivery receipt), 14 (distribution list published after 17:00 for six months),
20 (enforcement agent: 5 days to refuse the designation, 10 days for the plaintiff to name another, else general
citation), 22 and 23 (electronic notifications available for two years; physical-only documents consulted at the
registry; n.º 3 dispensation from serving copies), 24 (consultation restrictions; 10-day window after a dispatch;
whole-element exclusion only, page-level refusal forces registry-only consultation; archived cases always need a
dispatch), 25 (lawyers' consultation channels; 10-day window for cases where they hold no mandate), 26 (others:
4-hour access code, 10-day window for "interesse atendível"), 41 (suspension of Portaria 341/2019 arts. 3 and 4,
in the stated part, until 1 July 2026).
Triaged: none.

## Modelling choices and readings
* Deadlines "no prazo de k dias após X" are counted in calendar days on `Date.toDays`: the trigger day is excluded,
  the k-th day after it is the last day. Any suspension or carry-over rule of the general procedural law is not
  modelled (the deadline end is what this Portaria fixes before such rules apply).
* "até ao final do dia seguinte" (10 n.º 3) is the day after the filing, inclusive.
* "após as 17 horas" (14 n.º 1) is read strictly: minute-of-day > 17·60. The six-month period is an input end date
  (`addMonths` is not in `Law.Common`); only the start rule is computed.
* Sizes are in MB for the 20 MB ceiling; the 1 GB threshold of 10 n.º 5 is taken as 1024 MB (the text does not
  define GB; only the comparison "excede / não excede" matters and it is a partition either way).
* The formats of art. 7 b) and d), referred to by 10 n.º 5, are a `Bool` input (art. 7 is outside this batch).
* Judgement facts (risk of damage by digitisation, legal requirement of the administrative file, legal restriction or
  dispatch admitting consultation, "interesse atendível") are `Bool` inputs.
* 41: "até ao dia 1 de julho de 2026" is modelled in both readings (inclusive / exclusive); they differ only on that
  day (`suspensao_leituras_diferem_so_em_1_julho`).

## Notes (not findings)
* 10 n.º 4 ("documentos ... que, por si só, excedam o limite" → physical means, 5 days) and 10 n.º 5 (a single document
  in an art. 7 b)/d) format that exceeds the limit → USB) both catch a single oversized document in those formats
  (`n4_n5_sobrepoem`); n.º 5 is read as the special rule (`destinoDocumentoGrande`).
* 10 n.º 5 a)/b) split on "não exceda 1 GB" / "exceda 1 GB" without gap or overlap (`usb_particao`).
* 5 n.º 5 a): 50 and 127 g/m2 are themselves acceptable for scanning (`gramagem_limites_digitais`).
* 24 n.º 5-6: a dispatch refusing only some pages makes the whole case unavailable electronically, even the parts that
  were admitted (`recusa_paginas_sem_consulta_eletronica`). This is the stated design, not a gap.
* 9 n.º 2 is revoked in the DB text; vigor of art. 9 shown by the DB is 2026-09-28.
* 41: the suspension end date (1 July 2026) lies before the DB snapshot (`suspensao_expirada_no_snapshot`).

## Findings
None.

## Left out
Technical requirements of forms, signatures and cryptographic summary (5 n.º 1-4, 11 a) and c)), the contents of the
distribution record (14 n.º 2-3), the registration of art. 4 and the platform of art. 2 (referred to only).
-/

namespace Law.Acts.Portaria_350_A_2025.P007

open Law

/-- Calendar-day deadline test: `act` is at most `k` days after `trigger` (trigger day excluded). -/
def withinDays (trigger act : Date) (k : Nat) : Bool :=
  trigger.toDays ≤ act.toDays && act.toDays ≤ trigger.toDays + k

/-! ## Art. 5 -/

/-- A document attached to a filing (facts relevant to art. 5 n.º 5). -/
structure Documento where
  isPaper : Bool
  /-- grammage in g/m2 (only meaningful for paper) -/
  gramagem : Nat
  largerThanA4 : Bool
  /-- "possam ser danificados pelo processo de digitalização" (judgement) -/
  damageableByScanning : Bool

/-- Source: Portaria 350-A/2025 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Documents that must be delivered on physical
support at the court registry: non-paper or paper above 127 or below 50 g/m2, above A4, or damageable by scanning. -/
def entregaFisica (d : Documento) : Bool :=
  (!d.isPaper || d.gramagem > 127 || d.gramagem < 50) || d.largerThanA4 || d.damageableByScanning

/-- Source: Portaria 350-A/2025 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Physical delivery is timely if made within
five days after the electronic submission of forms and files. -/
def entregaFisicaTempestiva (submissao entrega : Date) : Bool :=
  withinDays submissao entrega 5

/-- Source: Portaria 350-A/2025 [corpo] art. 5 n.º 2 (vigor 1900-01-01). In administrative and tax courts the
administrative file is attached when the law requires it; pages need no initials or numbering when it is dematerialised
under CPA art. 64. -/
def rubricaPaginasExigida (dematerializado : Bool) : Bool := !dematerializado

theorem gramagem_limites_digitais :
    entregaFisica ⟨true, 50, false, false⟩ = false ∧ entregaFisica ⟨true, 127, false, false⟩ = false ∧
    entregaFisica ⟨true, 49, false, false⟩ = true ∧ entregaFisica ⟨true, 128, false, false⟩ = true := by
  decide

/-! ## Art. 9 -/

/-- Kind of filing, for the trigger of art. 9 n.º 1 b). -/
inductive TipoPeca
  | requerimentoOuPeticaoInicial  -- requerimento, petição inicial or petição inicial conjunta
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 350-A/2025 [corpo] art. 9 n.º 1 b) (vigor 2026-09-28). Start of the two-day adhesion period:
distribution of the case for an initial application/petition, otherwise receipt of the filing sent. -/
def inicioAdesao (t : TipoPeca) (distribuicao rececao : Date) : Date :=
  match t with
  | .requerimentoOuPeticaoInicial => distribuicao
  | .outra => rececao

/-- How a co-signing lawyer named in the form may adhere. -/
inductive ViaAdesao
  | declaracaoEletronica     -- n.º 1 b): signed electronic declaration of adhesion
  | requerimentoAutonomo     -- n.º 1 c): autonomous request asking for adhesion
  deriving DecidableEq, Repr

/-- Source: Portaria 350-A/2025 [corpo] art. 9 n.º 1 b) c) (vigor 2026-09-28). Within two days of the trigger the
named lawyer sends a declaration of adhesion; afterwards only an autonomous request is available. -/
def viaAdesao (t : TipoPeca) (distribuicao rececao dia : Date) : ViaAdesao :=
  if dia.toDays ≤ (inicioAdesao t distribuicao rececao).toDays + 2 then .declaracaoEletronica
  else .requerimentoAutonomo

/-- Source: Portaria 350-A/2025 [corpo] art. 9 n.º 3 (vigor 2026-09-28). A filing counts as presented by a named
lawyer only if that lawyer adhered (or is the one who delivered and signed it, n.º 1 a)). -/
def apresentadaPor (entregou aderiu : Bool) : Bool := entregou || aderiu

/-- Source: Portaria 350-A/2025 [corpo] art. 9 n.º 3 (vigor 2026-09-28). Lack of adhesion may be raised ex officio by
the registry or the magistrate; the party is then notified to proceed under n.º 1 c) (autonomous request). -/
def viaAposSuscitacao : ViaAdesao := .requerimentoAutonomo

/-- After the two days, the declaration route is closed whatever the kind of filing. -/
theorem adesao_tardia_so_requerimento (t : TipoPeca) (dist rec dia : Date)
    (h : (inicioAdesao t dist rec).toDays + 2 < dia.toDays) :
    viaAdesao t dist rec dia = .requerimentoAutonomo := by
  unfold viaAdesao
  have : ¬ dia.toDays ≤ (inicioAdesao t dist rec).toDays + 2 := by omega
  simp [this]

/-! ## Art. 10 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Size ceiling of a filing, or of filing plus
documents, in MB. -/
def limiteMB : Nat := 20

/-- Route of a submission under art. 10. -/
inductive Via
  | sistema                 -- n.º 1: within the ceiling, through the courts' system
  | meiosCPC144             -- n.º 2 / n.º 4: CPC art. 144 n.º 7 a) b) / CPTA art. 24 n.º 5 a) b) means
  | divisaoRequerimentos    -- n.º 3: split in the fewest requests within the ceiling, by end of next day
  | usb                     -- n.º 5 a)
  | usbDividido             -- n.º 5 b)
  deriving DecidableEq, Repr

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Route of a filing of size
`peca` MB with documents totalling `docs` MB: within 20 MB, the system; if the filing itself exceeds it, the
CPC/CPTA physical means for filing and documents; if only the documents push it over, split requests. -/
def viaPeca (peca docs : Nat) : Via :=
  if peca + docs ≤ limiteMB then .sistema
  else if peca > limiteMB then .meiosCPC144
  else .divisaoRequerimentos

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Complementary split requests are due by the
end of the day after the filing. -/
def divisaoTempestiva (entregaPeca apresentacao : Date) : Bool :=
  withinDays entregaPeca apresentacao 1

/-- 1 GB in MB (see header). -/
def umGBemMB : Nat := 1024

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 4 n.º 5 (vigor 1900-01-01). Route of a single document of `tam`
MB that by itself exceeds 20 MB: in an art. 7 b)/d) format, USB (split into ≤ 1 GB files if larger than 1 GB);
otherwise the CPC/CPTA physical means. -/
def destinoDocumentoGrande (formatoArt7bd : Bool) (tam : Nat) : Via :=
  if formatoArt7bd then (if tam ≤ umGBemMB then .usb else .usbDividido) else .meiosCPC144

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Oversized documents go by physical means
within five days after delivery of the filing, with the delivery receipt. -/
def documentoGrandeTempestivo (entregaPeca entrega : Date) (comComprovativo : Bool) : Bool :=
  withinDays entregaPeca entrega 5 && comComprovativo

/-- Source: Portaria 350-A/2025 [corpo] art. 10 n.º 6 (vigor 1900-01-01). No duplicates or copies of the filing or
documents are submitted in the cases of n.º 4 and n.º 5. -/
def duplicadosDevidos (v : Via) : Bool :=
  match v with
  | .meiosCPC144 | .usb | .usbDividido => false
  | _ => true

/-- Number of ≤ 1 GB files a document of `tam` MB is split into under n.º 5 b) (fewest possible). -/
def nFicheirosUSB (tam : Nat) : Nat := (tam + umGBemMB - 1) / umGBemMB

theorem usb_particao (tam : Nat) :
    destinoDocumentoGrande true tam = .usb ∨ destinoDocumentoGrande true tam = .usbDividido := by
  by_cases h : tam ≤ umGBemMB <;> simp [destinoDocumentoGrande, h]

/-- n.º 4 (by itself oversized → physical means) and n.º 5 (single oversized art. 7 b)/d) document → USB) both
describe the same document; read literally n.º 4 alone would send it to the CPC means. -/
theorem n4_n5_sobrepoem (tam : Nat) (_h : tam > limiteMB) :
    destinoDocumentoGrande false tam = .meiosCPC144 ∧ destinoDocumentoGrande true tam ≠ .meiosCPC144 := by
  refine ⟨rfl, ?_⟩
  by_cases h' : tam ≤ umGBemMB <;> simp [destinoDocumentoGrande, h']

/-- The fewest files under n.º 5 b) cover the document and each stays within 1 GB. -/
theorem nFicheiros_cobre (tam : Nat) : tam ≤ nFicheirosUSB tam * umGBemMB := by
  unfold nFicheirosUSB umGBemMB; omega

/-- The split route is never needed when the filing itself is within the ceiling and the total is not. -/
theorem viaPeca_divisao_iff (p d : Nat) :
    viaPeca p d = .divisaoRequerimentos ↔ (p ≤ limiteMB ∧ p + d > limiteMB) := by
  unfold viaPeca limiteMB
  by_cases h1 : p + d ≤ 20 <;> by_cases h2 : p > 20 <;> simp [h1, h2] <;> omega

/-! ## Art. 11 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 11 b) (vigor 1900-01-01). The delivery receipt can be downloaded by the
user within 60 days (after dispatch, certified under a)). -/
def comprovativoDisponivel (expedicao dia : Date) : Bool := withinDays expedicao dia 60

/-! ## Art. 14 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The distribution list may be published only
after 17:00 mainland Portugal time (`minuto` = minute of the day), and stays online until the six-month end date. -/
def pautaPublicavel (minuto : Nat) : Bool := minuto > 17 * 60

/-- Source: Portaria 350-A/2025 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Visibility of a list published on `pub`:
from publication until the end of the six-month period (`fimSeisMeses`, an input). -/
def pautaVisivel (pub fimSeisMeses dia : Date) : Bool :=
  pub.toDays ≤ dia.toDays && dia.toDays ≤ fimSeisMeses.toDays

/-! ## Art. 20 -/

/-- Outcome of the plaintiff's designation of an enforcement agent for citation. -/
inductive Citacao
  | peloAgenteDesignado
  | peloNovoAgente
  | termosGerais
  deriving DecidableEq, Repr

/-- Source: Portaria 350-A/2025 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The agent may refuse the designation within
five days after notification. -/
def recusaTempestiva (notificacao recusa : Date) : Bool := withinDays notificacao recusa 5

/-- Source: Portaria 350-A/2025 [corpo] art. 20 n.º 2 n.º 3 (vigor 1900-01-01). Who cites: the designated agent unless
he refused in time; then the new agent the plaintiff names within 10 days of being notified of the refusal; failing
that, citation under the general terms. -/
def quemCita (notifAgente : Date) (recusa : Option Date) (notifAutor : Date) (novoAgente : Option Date) : Citacao :=
  match recusa with
  | none => .peloAgenteDesignado
  | some r =>
    if !recusaTempestiva notifAgente r then .peloAgenteDesignado
    else match novoAgente with
      | some n => if withinDays notifAutor n 10 then .peloNovoAgente else .termosGerais
      | none => .termosGerais

/-- A late refusal (after the five days) leaves the designation standing. -/
theorem recusa_tardia_ineficaz (na r nA : Date) (nv : Option Date) (h : na.toDays + 5 < r.toDays) :
    quemCita na (some r) nA nv = .peloAgenteDesignado := by
  have : recusaTempestiva na r = false := by
    unfold recusaTempestiva withinDays; simp; omega
  simp [quemCita, this]

/-! ## Arts. 22 and 23 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Electronic notifications to the Ministério
Público, lawyers and representatives stay available for consultation for two years (end date `fimDoisAnos`). -/
def notificacaoMPDisponivel (disp fimDoisAnos dia : Date) : Bool :=
  disp.toDays ≤ dia.toDays && dia.toDays ≤ fimDoisAnos.toDays

/-- Source: Portaria 350-A/2025 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Notifications between lawyers and
representatives stay available for two years. -/
def notificacaoEntreMandatariosDisponivel (disp fimDoisAnos dia : Date) : Bool :=
  disp.toDays ≤ dia.toDays && dia.toDays ≤ fimDoisAnos.toDays

/-- Source: Portaria 350-A/2025 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Documents existing only on paper: the notice
says they can be consulted at the registry. Same rule in art. 23 n.º 4 (next definition). -/
def indicaConsultaSecretaria (soSuporteFisico : Bool) : Bool := soSuporteFisico

/-- Source: Portaria 350-A/2025 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Same rule for notifications between lawyers. -/
def indicaConsultaSecretariaEntreMandatarios (soSuporteFisico : Bool) : Bool := soSuporteFisico

/-- Source: Portaria 350-A/2025 [corpo] art. 23 n.º 2 n.º 3 (vigor 1900-01-01). The notifying lawyer must send copies
and prove the notification date only if the filing was not delivered through the system (with indication of the
counterparty's representative); otherwise he is exempt. -/
def deveEnviarCopias (entregueNoSistema : Bool) : Bool := !entregueNoSistema

/-! ## Art. 24 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 24 n.º 3 (vigor 1900-01-01). After (partial or total) granting by
dispatch, the case is made available for 10 days. -/
def consultaDespachoDisponivel (disponibilizacao dia : Date) : Bool := withinDays disponibilizacao dia 10

/-- Scope of a magistrate's dispatch on consultation. -/
inductive Despacho
  | indeferido
  | total
  | parcialElementos     -- n.º 4: only whole individual elements admitted / excluded
  | parcialPaginas       -- n.º 6: some pages or parts of documents refused
  deriving DecidableEq, Repr

/-- Source: Portaria 350-A/2025 [corpo] art. 24 n.º 3 n.º 5 n.º 6 n.º 8 (vigor 1900-01-01). Electronic consultation is
available when the access does not depend on dispatch (and the case is not archived), or when the dispatch grants it in
full or by whole elements; a page-level refusal sends consultation to the registry only; archived cases always need a
dispatch. -/
def consultaEletronica (dependeDespacho arquivado : Bool) (d : Option Despacho) : Bool :=
  if !(dependeDespacho || arquivado) then true
  else match d with
    | some .total | some .parcialElementos => true
    | _ => false

theorem recusa_paginas_sem_consulta_eletronica (dep arq : Bool) (h : dep = true ∨ arq = true) :
    consultaEletronica dep arq (some .parcialPaginas) = false := by
  rcases h with h | h <;> simp [consultaEletronica, h]

theorem arquivado_exige_despacho (dep : Bool) : consultaEletronica dep true none = false := by
  simp [consultaEletronica]

/-! ## Art. 25 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 25 n.º 1 n.º 2 (vigor 1900-01-01). A lawyer, trainee, solicitador or
representative may consult electronically (by case number) only if consultation is admitted, the material is
electronic and he is previously registered; otherwise at the registry. -/
def consultaMandatarioEletronica (admitida suporteEletronico registado : Bool) : Bool :=
  admitida && suporteEletronico && registado

/-- Source: Portaria 350-A/2025 [corpo] art. 25 n.º 3 (vigor 1900-01-01). For cases where the lawyer holds no mandate,
the case is available in his reserved area for 10 days. -/
def consultaSemMandatoDisponivel (disponibilizacao dia : Date) : Bool := withinDays disponibilizacao dia 10

/-! ## Art. 26 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 26 n.º 2 (vigor 1900-01-01). An access code for court computers is valid
for four hours from issue (times in minutes), issued after in-person identity check (and powers, where applicable). -/
def codigoValido (identidadeConfirmada poderesConfirmados : Bool) (emissao uso : Nat) : Bool :=
  identidadeConfirmada && poderesConfirmados && emissao ≤ uso && uso ≤ emissao + 4 * 60

/-- Source: Portaria 350-A/2025 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Consultation on "interesse atendível": the
case is made available only after assessment by the court or registry, for 10 days. -/
def consultaInteresseDisponivel (apreciadoFavoravel : Bool) (disponibilizacao dia : Date) : Bool :=
  apreciadoFavoravel && withinDays disponibilizacao dia 10

/-! ## Art. 41 -/

/-- Source: Portaria 350-A/2025 [corpo] art. 41 (vigor 1900-01-01). End date of the suspension of Portaria 341/2019
arts. 3 and 4 (mass-procedure pleading models and optional forms in administrative cases, pending cases included). -/
def fimSuspensao : Date := ⟨2026, 7, 1⟩

/-- Source: Portaria 350-A/2025 [corpo] art. 41 (vigor 1900-01-01). Suspension in force on `dia`, reading
"até ao dia 1 de julho de 2026" inclusively. -/
def suspensaoInclusiva (dia : Date) : Bool := decide (dia ≤ fimSuspensao)

/-- Source: Portaria 350-A/2025 [corpo] art. 41 (vigor 1900-01-01). Same, reading the end date exclusively. -/
def suspensaoExclusiva (dia : Date) : Bool := decide (dia < fimSuspensao)

theorem suspensao_leituras_diferem_so_em_1_julho (dia : Date) :
    suspensaoInclusiva dia ≠ suspensaoExclusiva dia ↔ dia.key = fimSuspensao.key := by
  simp only [suspensaoInclusiva, suspensaoExclusiva, fimSuspensao]
  show (decide (dia.key ≤ _) ≠ decide (dia.key < _)) ↔ _
  by_cases h1 : dia.key ≤ Date.key ⟨2026, 7, 1⟩ <;> by_cases h2 : dia.key < Date.key ⟨2026, 7, 1⟩ <;>
    simp [h1, h2] <;> omega

theorem suspensao_expirada_no_snapshot :
    suspensaoInclusiva snapshot = false ∧ suspensaoExclusiva snapshot = false := by decide

end Law.Acts.Portaria_350_A_2025.P007
