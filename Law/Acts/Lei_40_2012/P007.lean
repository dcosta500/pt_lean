import Law.Common

/-!
# Lei 40/2012 (access to and exercise of the activity of sports coach), batch 007

## Articles formalized
* art. 6: the five routes to the professional title (n.º 1), the 30-day federation opinion for routes a) and b)
  (n.os 2 and 4), who may teach route-b) courses (n.º 3).
* art. 7: application, 20-day issuing period with tacit approval, certificate + proof of payment as title (n.º 2),
  EU/EEA recognition: issue at the recognition decision (n.º 3).
* art. 9: 10-day communication of certifications (n.º 2), certification effective only after payment (n.º 3),
  completeness of the prior communication of each action (n.º 4), scope (n.os 5 and 6).
* art. 10: the four grades, a grade covers all lower ones (n.º 3), conditional titles only for grade I and for at
  most three years (n.os 4 and 5).
* art. 10-A: cumulative requirements for grades I to IV and the route exemptions of n.º 5.
* art. 10-B: high-level athletes (8-year tracks, judgment-based alíneas d) and e)), doping exclusion (n.º 4),
  direct access to grade-II training without art. 10-A n.º 2 c) (n.º 3).
* art. 15: 180-day federation proposal, 90-day adoption after validation, fallback despacho (n.os 2 to 5).
* art. 18: illegal exercise and uncertified training; interdiction of at most two years, together with a
  conviction for the contraordenação.
* art. 32: entry into force 90 days after publication (2012-08-28).

Triaged: art. 20 (`superseded`): revoked by DL 9/2021 art. 181 d) «O artigo 20.º da Lei n.º 40/2012, de 28 de agosto,
na sua redação atual» (in the DB this norma revogatória is stored inside the text of DL 9/2021 [decreto] 167). The
DB row for art. 20 still shows revoked 0; its references to alíneas d) and e) of art. 19 n.º 1 no longer exist in
the 2021 text of art. 19.

## Modelling choices and readings
* Day counts are inputs already counted under the applicable rules; the articles do not say whether days are
  working days or how the first day counts. Art. 7 n.º 2: tacit approval when more than 20 days have elapsed
  without an express decision; it requires a "regularly received" application.
* Art. 10-A experience (d)): the input is the number of qualifying years or seasons (a season counts only if it
  lasted at least six months) of effective activity at the grade immediately below. Schooling ("em função da data
  de nascimento") and modality pre-requisites are `Bool` inputs.
* Art. 10-A n.º 5 exempts only c) for grade II, but c) and d) for grades III and IV (`exempt_grauII_still_needs_d`).
* Art. 10-B n.º 1 d) and e) depend on federation proposal / IPDJ approval or criteria: `Bool` inputs.
* Art. 18 "pode ser interditado": the interdiction is optional; we decide only whether a given interdiction is
  admissible (illegal conduct, a conviction, at most 24 months).
* Art. 32: computed with `Date.addDays` from the publication date; the counting convention is not in the article.

## Notes (not findings)
* Art. 10-B n.º 3 waives only art. 10-A n.º 2 c) (holding grade I). Grade II still requires d), one year or season
  of effective grade-I activity; a high-level athlete with no such experience does not meet art. 10-A n.º 2
  (`elite_without_experience_not_grauII`). Not reported as a finding: 10-B n.º 3 speaks of access to the *training*,
  and experience might be gained abroad or in activities excluded by art. 2-A.
* Art. 6 n.os 2 and 4 are drafted identically for routes b) and a).

## Left out
Content of despachos and portarias the articles delegate to (art. 6 n.os 5, 6, 8; art. 9 n.º 1 b); art. 15 n.º 4).
-/

namespace Law.Acts.Lei_40_2012.P007

open Law

/-! ## Art. 6 — access to the professional title -/

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 1 (vigor 2020-03-04). The five qualifying routes a) to e). -/
inductive Via where
  | cursoSuperior               -- a) CTeSP / degree in physical education or sport
  | formacaoProfissional        -- b) vocational training in sports coaching
  | rvcc                        -- c) recognition, validation and certification of competences
  | reconhecimentoCompetencias  -- d) recognition of professional and academic competences
  | lei9_2009                   -- e) qualifications recognised under Lei 9/2009
  deriving DecidableEq, Repr

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 1 (vigor 2020-03-04). Access requires holding one of the routes. -/
def acessoTitulo (vias : List Via) : Bool := !vias.isEmpty

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 2 (vigor 2020-03-04). Days for the federation's reasoned opinion. -/
def prazoParecerFederacao : Nat := 30

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 4 (vigor 2020-03-04). Routes whose recognition needs a prior federation
opinion (n.º 2 for b), n.º 4 for a)). -/
def exigeParecer : Via → Bool
  | .cursoSuperior | .formacaoProfissional => true
  | _ => false

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 2 (vigor 2020-03-04). Opinion given in time (`dias` after request). -/
def parecerTempestivo (v : Via) (dias : Nat) : Bool :=
  !exigeParecer v || dias ≤ prazoParecerFederacao

/-- Source: Lei 40/2012 [corpo] art. 6 n.º 3 (vigor 2020-03-04). Route-b) courses are taught by entities
certified under art. 9 or by federations with public sporting utility status. -/
def entidadeCursoValida (certificadaArt9 federacaoUPD : Bool) : Bool := certificadaArt9 || federacaoUPD

/-! ## Art. 7 — issue of titles -/

inductive EstadoPedido where
  | pendente | deferido | indeferido | deferidoTacito
  deriving DecidableEq, Repr

/-- Source: Lei 40/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Issue within 20 days; tacit approval of a
regularly received application when no express decision has been taken after the period. -/
def prazoEmissao : Nat := 20

/-- Source: Lei 40/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). A regular application: identification and a
qualifications certificate or diploma. -/
def candidaturaRegular (identificacao certificadoOuDiploma : Bool) : Bool := identificacao && certificadoOuDiploma

/-- Source: Lei 40/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). State of an application after `dias` days. -/
def estadoPedido (regular : Bool) (decisao : Option Bool) (dias : Nat) : EstadoPedido :=
  match decisao with
  | some true => .deferido
  | some false => .indeferido
  | none => if regular && dias > prazoEmissao then .deferidoTacito else .pendente

/-- Source: Lei 40/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). After tacit approval the certificate or diploma,
with proof of payment of the fee, is the professional title. -/
def certificadoValeComoTitulo (regular : Bool) (dias : Nat) (pagouTaxa : Bool) : Bool :=
  estadoPedido regular none dias == .deferidoTacito && pagouTaxa

/-- Source: Lei 40/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). EU/EEA recognition: the title is issued on the
date of the recognition decision. -/
def dataEmissaoReconhecimentoUE (dataDecisao : Date) : Date := dataDecisao

theorem tacit_needs_regular (decisao : Option Bool) (dias : Nat) :
    estadoPedido false decisao dias ≠ .deferidoTacito := by
  cases decisao with
  | none => simp [estadoPedido]
  | some b => cases b <;> simp [estadoPedido]

theorem tacit_after_period (dias : Nat) (h : dias > 20) :
    estadoPedido true none dias = .deferidoTacito := by
  simp [estadoPedido, prazoEmissao]; omega

/-! ## Art. 9 — training entities and actions -/

/-- Source: Lei 40/2012 [corpo] art. 9 n.º 2 (vigor 2020-03-04). Certification communicated electronically within
10 days. -/
def comunicacaoCertificacaoTempestiva (dias : Nat) : Bool := dias ≤ 10

/-- Source: Lei 40/2012 [corpo] art. 9 n.º 3 (vigor 2020-03-04). Certification produces effects only after the fees
are paid. -/
def certificacaoEficaz (certificada pagouTaxas : Bool) : Bool := certificada && pagouTaxas

/-- Source: Lei 40/2012 [corpo] art. 9 n.º 5 (vigor 2020-03-04). The article applies only to initial actions of
each grade, and (n.º 6) not to entities covered by art. 4 of Portaria 851/2010. -/
def art9Aplica (acaoInicial entidadeArt4Portaria : Bool) : Bool := acaoInicial && !entidadeArt4Portaria

structure ComunicacaoPrevia where
  identificacaoAcao : Bool        -- a) start date, duration, timetable, place
  conteudos : Bool                -- b) copy / electronic access / indication
  conteudosJaDisponibilizados : Bool
  formadoresComCV : Bool          -- c) trainers with CV
  formadoresJaDisponibilizados : Bool
  deriving Repr

/-- Source: Lei 40/2012 [corpo] art. 9 n.º 4 (vigor 2020-03-04). Complete prior communication of an action; b) and
c) are satisfied by earlier submission. -/
def comunicacaoCompleta (c : ComunicacaoPrevia) : Bool :=
  c.identificacaoAcao && (c.conteudos || c.conteudosJaDisponibilizados)
    && (c.formadoresComCV || c.formadoresJaDisponibilizados)

/-- Source: Lei 40/2012 [corpo] art. 9 n.º 4 (vigor 2020-03-04). The action complies when the article does not
apply or the communication is complete. -/
def acaoConforme (acaoInicial entidadeArt4Portaria : Bool) (c : ComunicacaoPrevia) : Bool :=
  !art9Aplica acaoInicial entidadeArt4Portaria || comunicacaoCompleta c

/-! ## Art. 10 — grades -/

/-- Source: Lei 40/2012 [corpo] art. 10 n.º 1 (vigor 2020-03-04). Grades I to IV. -/
inductive Grau where
  | I | II | III | IV
  deriving DecidableEq, Repr

def Grau.toNat : Grau → Nat
  | .I => 1 | .II => 2 | .III => 3 | .IV => 4

/-- Source: Lei 40/2012 [corpo] art. 10 n.º 3 (vigor 2020-03-04). A title of grade `t` confers the competences of
grade `g` iff `g` is not above `t`. -/
def confere (t g : Grau) : Bool := g.toNat ≤ t.toNat

theorem confere_trans (a b c : Grau) (h1 : confere a b) (h2 : confere b c) : confere a c := by
  cases a <;> cases b <;> cases c <;> simp_all [confere, Grau.toNat]

theorem grauIV_confere_todos (g : Grau) : confere .IV g := by cases g <;> decide

/-- Source: Lei 40/2012 [corpo] art. 10 n.º 4 (vigor 2020-03-04). Conditional title: a) new modality with
complementary training (art. 28) or b) after curricular training, before the internship, with a proven regional
shortage; by n.º 5 only grade I and for at most three years (36 months). -/
def tituloCondicionalAdmissivel (g : Grau) (novaModalidadeFormacaoComplementar faltaTreinadoresRegiao : Bool)
    (meses : Nat) : Bool :=
  g == .I && (novaModalidadeFormacaoComplementar || faltaTreinadoresRegiao) && meses ≤ 36

theorem condicional_so_grauI (g : Grau) (a b : Bool) (m : Nat)
    (h : tituloCondicionalAdmissivel g a b m = true) : g = .I ∧ m ≤ 36 := by
  cases g <;> simp_all [tituloCondicionalAdmissivel]

/-! ## Art. 10-A — requirements per grade -/

structure Candidato where
  idade : Nat
  escolaridadeMinima : Bool
  preRequisitosModalidade : Bool   -- n.º 1 c), when the federation defines them
  titulo : Option Grau
  /-- qualifying years or seasons (≥ 6 months) of effective activity at the grade immediately below -/
  experienciaGrauAnterior : Nat
  via : Via
  deriving Repr

/-- Source: Lei 40/2012 [corpo] art. 10-A n.º 1 (vigor 2020-03-04). Minimum ages 18 / 19 / 21 / 24. -/
def idadeMinima : Grau → Nat
  | .I => 18 | .II => 19 | .III => 21 | .IV => 24

/-- Source: Lei 40/2012 [corpo] art. 10-A n.º 4 (vigor 2020-03-04). Years/seasons of experience: one for II and
III, two for IV. -/
def experienciaMinima : Grau → Nat
  | .I => 0 | .II => 1 | .III => 1 | .IV => 2

/-- Source: Lei 40/2012 [corpo] art. 10-A n.º 5 (vigor 2020-03-04). Routes c), d), e) of art. 6 n.º 1 are exempt. -/
def viaIsenta : Via → Bool
  | .rvcc | .reconhecimentoCompetencias | .lei9_2009 => true
  | _ => false

def grauAnterior : Grau → Option Grau
  | .I => none | .II => some .I | .III => some .II | .IV => some .III

/-- Source: Lei 40/2012 [corpo] art. 10-A n.º 2 (vigor 2020-03-04). Holding the title of the grade below (c)). -/
def temGrauAnterior (c : Candidato) (g : Grau) : Bool :=
  match grauAnterior g, c.titulo with
  | none, _ => true
  | some p, some t => confere t p
  | some _, none => false

/-- Source: Lei 40/2012 [corpo] art. 10-A n.º 3 (vigor 2020-03-04). Cumulative requirements for grade `g`, with
the n.º 5 exemptions (c) for II; c) and d) for III and IV) and the art. 10-B n.º 3 waiver of n.º 2 c)
(`waiverC_II`). -/
def requisitosGrau (c : Candidato) (g : Grau) (waiverC_II : Bool := false) : Bool :=
  let isento := viaIsenta c.via
  let base := decide (c.idade ≥ idadeMinima g) && c.escolaridadeMinima
  match g with
  | .I => base && c.preRequisitosModalidade
  | .II => base && (isento || waiverC_II || temGrauAnterior c .II)
             && decide (c.experienciaGrauAnterior ≥ experienciaMinima .II)
  | .III | .IV => base && (isento || (temGrauAnterior c g
             && decide (c.experienciaGrauAnterior ≥ experienciaMinima g)))

theorem idadeMinima_mono (a b : Grau) (h : a.toNat ≤ b.toNat) : idadeMinima a ≤ idadeMinima b := by
  cases a <;> cases b <;> simp_all [idadeMinima, Grau.toNat]

/-- Route exemption (n.º 5) does not cover d) for grade II: an exempt candidate with no grade-I experience fails. -/
theorem exempt_grauII_still_needs_d (c : Candidato) (w : Bool) (h : c.experienciaGrauAnterior = 0) :
    requisitosGrau c .II w = false := by
  simp [requisitosGrau, experienciaMinima, h]

/-- For grades III and IV an exempt-route candidate needs only age and schooling. -/
theorem exempt_grauIII_IV (c : Candidato) (g : Grau) (hg : g = .III ∨ g = .IV) (hv : viaIsenta c.via = true) :
    requisitosGrau c g = (decide (c.idade ≥ idadeMinima g) && c.escolaridadeMinima) := by
  rcases hg with rfl | rfl <;> simp [requisitosGrau, hv]

/-! ## Art. 10-B — high-level athletes -/

structure Praticante where
  anosAltoRendimentoABC : Nat     -- a)
  anosLigaProfissional : Nat      -- b), registered with the federation (n.º 2)
  anosContratoCompeticaoNacional : Nat  -- c), registered with the federation (n.º 2)
  rankingInternacionalAprovado : Bool   -- d) federation proposal approved by IPDJ
  selecaoNacionalCriteriosIPDJ : Bool   -- e)
  suspensoDoping : Bool                 -- n.º 4
  deriving Repr

/-- Source: Lei 40/2012 [corpo] art. 10-B n.º 1 (vigor 2020-03-04). High-level athlete: 8 years (consecutive or
not) in a), b) or c), or d) / e); excluded by n.º 4 when suspended for doping. -/
def elevadoNivel (p : Praticante) : Bool :=
  !p.suspensoDoping &&
    (decide (p.anosAltoRendimentoABC ≥ 8) || decide (p.anosLigaProfissional ≥ 8)
      || decide (p.anosContratoCompeticaoNacional ≥ 8)
      || p.rankingInternacionalAprovado || p.selecaoNacionalCriteriosIPDJ)

/-- Source: Lei 40/2012 [corpo] art. 10-B n.º 3 (vigor 2020-03-04). Grade II requirements for a candidate who may
be a high-level athlete: n.º 2 c) is waived for high-level athletes. -/
def requisitosGrauIIPraticante (c : Candidato) (p : Praticante) : Bool :=
  requisitosGrau c .II (elevadoNivel p)

theorem doping_excludes (p : Praticante) (h : p.suspensoDoping = true) : elevadoNivel p = false := by
  simp [elevadoNivel, h]

/-- Note: the 10-B waiver lifts only c); without a grade-I title and without grade-I experience a high-level
athlete still does not meet art. 10-A n.º 2. -/
theorem elite_without_experience_not_grauII (c : Candidato) (p : Praticante)
    (h : c.experienciaGrauAnterior = 0) : requisitosGrauIIPraticante c p = false :=
  exempt_grauII_still_needs_d c _ h

/-- With one year/season of experience the waiver does replace the grade-I title. -/
theorem elite_waiver_replaces_title (c : Candidato) (p : Praticante) (he : elevadoNivel p = true)
    (ha : c.idade ≥ 19) (hs : c.escolaridadeMinima = true) (hx : c.experienciaGrauAnterior ≥ 1) :
    requisitosGrauIIPraticante c p = true := by
  simp [requisitosGrauIIPraticante, requisitosGrau, he, hs, idadeMinima, experienciaMinima]
  exact ⟨ha, hx⟩

/-! ## Art. 15 — correspondence between grades and development stages -/

/-- Source: Lei 40/2012 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Federations propose within at most 180 days. -/
def propostaTempestiva (dias : Nat) : Bool := dias ≤ 180

/-- Source: Lei 40/2012 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Adoption in federation regulations within 90
days of validation. -/
def prazoAdocao (validacao : Date) : Date := validacao.addDays 90

inductive FonteCorrespondencia where
  | propostaFederacaoValidada | despachoIPDJ
  deriving DecidableEq, Repr

/-- Source: Lei 40/2012 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Who sets the correspondence: the validated
federation proposal; otherwise (no proposal, n.º 4, or activity outside UPD federations, n.º 5) a despacho of the
IPDJ president. -/
def fonteCorrespondencia (federacaoUPD propostaApresentada : Bool) : FonteCorrespondencia :=
  if federacaoUPD && propostaApresentada then .propostaFederacaoValidada else .despachoIPDJ

/-! ## Art. 18 — illegal exercise -/

/-- Source: Lei 40/2012 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Coaching (arts. 11 to 14) is illegal without a
valid title, unless exercised under art. 5 n.os 3 and 4 (EU free provision with prior declaration). -/
def exercicioIlegal (tituloValido livrePrestacaoArt5 : Bool) : Bool := !tituloValido && !livrePrestacaoArt5

/-- Source: Lei 40/2012 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Training activity without art. 9 certification
is illegal. -/
def formacaoIlegal (certificadaArt9 : Bool) : Bool := !certificadaArt9

/-- Source: Lei 40/2012 [corpo] art. 18 n.º 1 (vigor 1900-01-01). An interdiction of `meses` months is admissible
only for illegal conduct, together with a contraordenação conviction, and for at most two years. -/
def interdicaoAdmissivel (ilegal condenacao : Bool) (meses : Nat) : Bool :=
  ilegal && condenacao && meses ≤ 24

theorem interdicao_max_dois_anos (i c : Bool) (m : Nat) (h : interdicaoAdmissivel i c m = true) : m ≤ 24 := by
  simp [interdicaoAdmissivel] at h; exact h.2

/-! ## Art. 32 — entry into force -/

/-- Source: Lei 40/2012 [corpo] art. 32 (vigor 1900-01-01). In force 90 days after publication (DR 2012-08-28). -/
def entradaEmVigor : Date := Date.addDays ⟨2012, 8, 28⟩ 90

example : entradaEmVigor = ⟨2012, 11, 26⟩ := by decide

end Law.Acts.Lei_40_2012.P007
