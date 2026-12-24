import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 107/2001 (bases of the policy and regime of protection and valorisation of cultural heritage) — batch 002

## Formalized
Art. 106 (simple contra-ordenações and the coima frame), art. 108 (accessory sanctions), art. 110 n.º 2 (who applies the
coima and how it is shared), art. 111 (one-year deadlines), art. 113 n.ºs 3 and 5 (two-year deadline, three-yearly
report), art. 115 (entry into force).

## Modelling choices
* Amounts of art. 106 are in escudos, as written (`100000$00` = 100 000 escudos). No conversion to euro is made: the rate
  is not in the statute text.
* The caput lists two frames "conforme sejam praticadas por pessoa singular ou colectiva", in that order: the first frame
  is read as the one for the pessoa singular, the second for the pessoa colectiva.
* Art. 106: the words "quando a mesma respeite a bens classificados como de interesse municipal" at the end of alínea a)
  are applied to both provisions of a) (art. 32 and art. 36 n.ºs 1 and 2). Alínea b) has no such condition. Which norms
  are breached, and whether the object is a classified municipal asset, are inputs.
* Art. 108: "uma das" sanctions is read as at most one accessory sanction per contra-ordenação, and only together with a
  coima. The two-year limit of n.º 2 is in months (24) counted from the "decisão condenatória".
* Art. 110 n.º 2: the 60 % / 40 % split is kept exact (in hundredths of an escudo) because the text gives no rounding rule.
  "Entidade respectiva" is not identified; the share is only named. Competence for instruction and for applying the coima
  (n.º 1 and the first limb of n.º 2) is organisational and not encoded.
* Art. 111 does not say when its year starts: publication or entry into force. The start is a
  parameter. Art. 113 n.º 3 counts from the entry into force. A period in years ends on the
  corresponding day (DL 47344/1966 [anexo] art. 279 c)), and an end on a Sunday or holiday passes to
  the next working day (al. e)). With the real dates only one end passes (`prazos_nas_datas_reais`).
* Art. 115 n.º 1: "60 dias após a publicação" is the publication date plus 60 days (`Date.addDays`). Art. 115 n.º 2: the
  other provisions enter into force with the development diploma, which is an input (`none` while it does not exist).
* Art. 113 n.º 5: the report is due every three years "com início em 2001": years 2001, 2004, 2007, ...

## Findings
None.

## Other results
* `coima106_singular_max_eq_colectiva_min`: the two frames share the value 500 000 escudos, so a coima of that amount fits
  both frames; the type of person decides which one applies. Not a finding.
* `art110_soma`, `art110_estado_maior`: the shares always add up to the whole coima.

## Left out
The consequence of missing the deadlines of art. 111 (none is stated). Art. 113 n.ºs 1, 2 and 4 (remissions and
transitional regimes that apply other texts: Lei 13/85, Decreto 20985, future special legislation).
-/

namespace Law.Acts.Lei_107_2001.P002

open Law
open Law.Prazos (addMonths passaFim)

/-! ## Art. 106 -/

/-- Kind of offender. -/
inductive Pessoa where
  | singular
  | colectiva
  deriving DecidableEq, Repr

/-- Provisions of Lei 107/2001 whose breach is named in art. 106. `outra` is any other provision. -/
inductive Norma where
  | art21
  | art32
  | art36n1
  | art36n2
  | art41n1
  | art46n1
  | art60n2a
  | art60n2b
  | art60n2c
  | outra
  deriving DecidableEq, Repr

/-- A breach: the provision violated and whether it concerns assets classified as of municipal interest. -/
structure Violacao where
  norma : Norma
  bemInteresseMunicipal : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 106 alíneas a) e b) (vigor 1900-01-01). Whether a breach is a simple contra-ordenação:
a) art. 32 and art. 36 n.ºs 1 and 2 when the asset is classified as of municipal interest; b) art. 21, art. 41 n.º 1,
art. 46 n.º 1 and the duties of art. 60 n.º 2 a), b), c). -/
def contraOrdenacaoSimples (v : Violacao) : Bool :=
  match v.norma with
  | .art32 | .art36n1 | .art36n2 => v.bemInteresseMunicipal
  | .art21 | .art41n1 | .art46n1 | .art60n2a | .art60n2b | .art60n2c => true
  | .outra => false

/-- Source: Lei 107/2001 [corpo] art. 106 caput (vigor 1900-01-01). Minimum coima in escudos: 100000$00 for a pessoa
singular, 500000$00 for a pessoa colectiva. -/
def coimaMin106 : Pessoa → Nat
  | .singular => 100000
  | .colectiva => 500000

/-- Source: Lei 107/2001 [corpo] art. 106 caput (vigor 1900-01-01). Maximum coima in escudos: 500000$00 for a pessoa
singular, 5000000$00 for a pessoa colectiva. -/
def coimaMax106 : Pessoa → Nat
  | .singular => 500000
  | .colectiva => 5000000

/-- Source: Lei 107/2001 [corpo] art. 106 caput (vigor 1900-01-01). A coima of `c` escudos is within the legal frame
for a simple contra-ordenation by an offender of kind `p`. -/
def coimaDentroDoQuadro106 (p : Pessoa) (c : Nat) : Bool :=
  coimaMin106 p ≤ c && c ≤ coimaMax106 p

/-- Source: Lei 107/2001 [corpo] art. 106 (vigor 1900-01-01). A coima of `c` escudos is lawful for breach `v` by `p`:
the breach is a simple contra-ordenação and the amount is within the frame. -/
def coimaLicita106 (v : Violacao) (p : Pessoa) (c : Nat) : Bool :=
  contraOrdenacaoSimples v && coimaDentroDoQuadro106 p c

theorem coima106_frame_nao_vazio (p : Pessoa) : coimaMin106 p ≤ coimaMax106 p := by
  cases p <;> decide

/-- The singular maximum is the collective minimum: 500 000 escudos is in both frames. -/
theorem coima106_singular_max_eq_colectiva_min :
    coimaMax106 .singular = coimaMin106 .colectiva ∧
    coimaDentroDoQuadro106 .singular 500000 = true ∧ coimaDentroDoQuadro106 .colectiva 500000 = true := by
  decide

/-- Outside the 500 000 boundary the frames are disjoint. -/
theorem coima106_quadros_disjuntos (c : Nat) (h : c ≠ 500000) :
    ¬ (coimaDentroDoQuadro106 .singular c = true ∧ coimaDentroDoQuadro106 .colectiva c = true) := by
  simp only [coimaDentroDoQuadro106, coimaMin106, coimaMax106, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Without the classification as of municipal interest, a breach of art. 32 or art. 36 n.ºs 1, 2 is not a simple contra-ordenação. -/
theorem coima106_singular_municipal_so_se_classificado (t : Norma)
    (h : t = .art32 ∨ t = .art36n1 ∨ t = .art36n2) :
    contraOrdenacaoSimples ⟨t, false⟩ = false := by
  rcases h with rfl | rfl | rfl <;> rfl

/-! ## Art. 108 -/

/-- The accessory sanctions of art. 108 n.º 1. -/
inductive SancaoAcessoria where
  | apreensaoBens
  | interdicaoAntiquarioLeiloeiro
  | privacaoSubsidio
  | privacaoArrematacoes
  | encerramentoEstabelecimento
  | suspensaoAutorizacoes
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 108 n.º 2 (vigor 1900-01-01). Sanctions b) and c) (interdiction of the profession
of antiquário or leiloeiro; loss of subsidies) have a maximum duration of two years, counted from the decision. -/
def temDuracaoMaxima : SancaoAcessoria → Bool
  | .interdicaoAntiquarioLeiloeiro | .privacaoSubsidio => true
  | _ => false

/-- Source: Lei 107/2001 [corpo] art. 108 n.º 2 (vigor 1900-01-01). Maximum duration in months of sanctions b) and c). -/
def duracaoMaximaMeses : Nat := 24

/-- Source: Lei 107/2001 [corpo] art. 108 n.º 1 and n.º 2 (vigor 1900-01-01). An accessory sanction is admissible: it is
applied together with a coima, at most one sanction per contra-ordenação (`s` is `none` if none is applied), and if it is
b) or c) it lasts at most 24 months from the decision (`meses`). -/
def sancaoAcessoriaAdmissivel (haCoima : Bool) (s : Option SancaoAcessoria) (meses : Nat) : Bool :=
  match s with
  | none => true
  | some x => haCoima && (!temDuracaoMaxima x || meses ≤ duracaoMaximaMeses)

/-- No accessory sanction can stand alone, without the coima. -/
theorem sancao_exige_coima (x : SancaoAcessoria) (m : Nat) :
    sancaoAcessoriaAdmissivel false (some x) m = false := by
  simp [sancaoAcessoriaAdmissivel]

/-- Sanctions a), d), e), f) have no time limit in art. 108: any duration is admissible. -/
theorem sancao_sem_limite (x : SancaoAcessoria) (h : temDuracaoMaxima x = false) (m : Nat) :
    sancaoAcessoriaAdmissivel true (some x) m = true := by
  simp [sancaoAcessoriaAdmissivel, h]

/-- Sanctions b) and c) of more than two years are not admissible. -/
theorem sancao_bc_limite (x : SancaoAcessoria) (h : temDuracaoMaxima x = true) (m : Nat) (hm : 24 < m) :
    sancaoAcessoriaAdmissivel true (some x) m = false := by
  simp [sancaoAcessoriaAdmissivel, h, duracaoMaximaMeses]
  omega

/-! ## Art. 110 n.º 2 -/

/-- Division of a coima: amounts in hundredths of an escudo, to the State, to the entity, to the Region. -/
structure Reparto where
  estado : Nat
  entidade : Nat
  regiao : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 110 n.º 2 (vigor 1900-01-01). Division of a coima of `c` escudos: 60 % to the State and
40 % to the respective entity, unless collected by the bodies of the Regional Governments, when all goes to the Region. In
hundredths of an escudo (exact). -/
def reparto110 (c : Nat) (cobradaPorRegiao : Bool) : Reparto :=
  if cobradaPorRegiao then ⟨0, 0, 100 * c⟩ else ⟨60 * c, 40 * c, 0⟩

theorem art110_soma (c : Nat) (r : Bool) :
    let x := reparto110 c r
    x.estado + x.entidade + x.regiao = 100 * c := by
  cases r <;> simp [reparto110] <;> omega

theorem art110_estado_maior (c : Nat) (r : Bool) :
    (reparto110 c r).entidade ≤ (reparto110 c r).estado ∨ (reparto110 c r).estado = 0 := by
  cases r <;> simp [reparto110] <;> omega

/-! ## Arts. 111, 113 and 115 -/

/-- Last day of a period of `k` years, or the next working day.
Source: DL 47344/1966 [anexo] art. 279 c) and e) (vigor 1900-01-01). -/
def fimAnos (inicio : Date) (k : Nat) : Date := passaFim (addMonths inicio (12 * k))

/-- Source: Lei 107/2001 [corpo] art. 111 n.º 1 (vigor 1900-01-01). Last day for the Government to approve the development
legislation: one year from `inicio` (the text does not say from when). -/
def prazoLegislacaoDesenvolvimento (inicio : Date) : Date := fimAnos inicio 1

/-- Source: Lei 107/2001 [corpo] art. 111 n.º 2 (vigor 1900-01-01). Last day for the central and Regional Governments to
approve the amendments to the organic laws: one year from `inicio`. -/
def prazoAlteracoesLeisOrganicas (inicio : Date) : Date := fimAnos inicio 1

/-- Source: Lei 107/2001 [corpo] art. 111 n.º 1 (vigor 1900-01-01). On day `hoje` the Government is
within time if the deadline has not passed, or if it approved the legislation by the deadline. -/
def dentroPrazo111 (inicio hoje : Date) (aprovacao : Option Date) : Bool :=
  decide (hoje ≤ prazoLegislacaoDesenvolvimento inicio) ||
    aprovacao.any fun a => decide (a ≤ prazoLegislacaoDesenvolvimento inicio)

/-- Until the last day the Government is within time, even if it approves the legislation later. -/
theorem dentro_do_prazo_ate_ao_fim (inicio hoje : Date) (a : Option Date)
    (h : hoje ≤ prazoLegislacaoDesenvolvimento inicio) : dentroPrazo111 inicio hoje a = true := by
  simp [dentroPrazo111, h]

/-- Source: Lei 107/2001 [corpo] art. 113 n.º 3 (vigor 1900-01-01). Last day for local authorities and other non-territorial
public bodies to send the description instruments of art. 63 to the Government: two years from the entry into force
of the law (`entradaEmVigor`). -/
def prazoInstrumentosDescricao113 (entradaEmVigor : Date) : Date := fimAnos entradaEmVigor 2

/-- Source: Lei 107/2001 [corpo] art. 113 n.º 5 (vigor 1900-01-01). The Government's report on the state of cultural
heritage is due in year `ano` iff `ano` is 2001 or a later year at a multiple of three years from it. -/
def relatorioDevidoNoAno (ano : Nat) : Bool := decide (2001 ≤ ano ∧ (ano - 2001) % 3 = 0)

/-- Source: Lei 107/2001 [corpo] art. 115 n.º 1 and n.º 2 (vigor 1900-01-01). Date of entry into force of a provision: if
it needs no development (`precisaDesenvolvimento = false`), 60 days after publication; otherwise on the date of the
development diploma (`none` while that diploma does not exist, so the provision is not yet in force). -/
def entradaEmVigor115 (publicacao : Date) (precisaDesenvolvimento : Bool) (diplomaDesenvolvimento : Option Date) :
    Option Date :=
  if precisaDesenvolvimento then diplomaDesenvolvimento else some (publicacao.addDays 60)

/-- Published in DR on 2001-09-08: the provisions that need no development enter into force on 2001-11-07. -/
theorem entrada_vigor_exemplo :
    entradaEmVigor115 ⟨2001, 9, 8⟩ false none = some ⟨2001, 11, 7⟩ := by
  decide

/-- Before any development diploma exists, those provisions are not in force. -/
theorem desenvolvimento_pendente (p : Date) : entradaEmVigor115 p true none = none := rfl

/-- Published on 8 September 2001 and in force on 7 November. The year of art. 111 counted from the
publication ends on Sunday, 8 September 2002, and passes to Monday. The year from the entry into
force and the two years of art. 113 n.º 3 end on working days. -/
theorem prazos_nas_datas_reais :
    prazoLegislacaoDesenvolvimento ⟨2001, 9, 8⟩ = ⟨2002, 9, 9⟩ ∧
      prazoLegislacaoDesenvolvimento ⟨2001, 11, 7⟩ = ⟨2002, 11, 7⟩ ∧
      prazoInstrumentosDescricao113 ⟨2001, 11, 7⟩ = ⟨2003, 11, 7⟩ := by decide +kernel

theorem relatorio_2001 : relatorioDevidoNoAno 2001 = true ∧ relatorioDevidoNoAno 2004 = true ∧
    relatorioDevidoNoAno 2002 = false ∧ relatorioDevidoNoAno 2000 = false := by
  decide

end Law.Acts.Lei_107_2001.P002
