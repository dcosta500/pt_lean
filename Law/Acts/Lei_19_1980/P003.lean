import Law.Common

/-!
# Lei 19/1980 (Estatuto da Carreira Docente Universitária), annex, chapter VII: transitional rules (leitores, equiparados, option, pending cases)

## Articles formalized
Annex arts. 93 (leitores), 96 (equiparados a assistentes), 97 (option between full-time and part-time), 99 (other pending
processes). None triaged.

## Modelling choices and readings
* The DB shows vigor 1900-01-01 (unknown) for all four; they are spent transitional rules and are encoded as written.
* "data da publicação deste diploma" is the date of the Diário da República n.º 162/1980, 1980-07-16 (`publicacao`).
  The entry-into-force date is not given in these articles, so art. 99 n.º 3 takes it as a parameter.
* Periods of n days: the last day is publication + n, not counting the publication day (`Date.addDays`).
* Art. 93 n.º 1: when the statute states no outcome (the leitor does not apply, or the option does not match the
  stated pair) the result is `none`: the article decides nothing.
* Art. 93 n.º 2: "licenciarem-se entretanto" is read as being licensed on or before the day considered.
* Art. 96 n.º 1: "condições necessárias para o doutoramento" is a `Bool` input (judgment); "pelo menos dois anos de serviço"
  is 24 months of service. The default outcome is assistente convidado; promotion to assistente needs all of: the
  council's deliberation, the interested party's request, the doctoral conditions, full-time option, two years.
* Art. 96 n.º 2: those contracted under DL 373/77 are assistente convidado until the end of the commission, which may be
  renewed; the commission end is a parameter and renewal replaces it.
* Art. 97: the articles covered are 88, 90 n.os 1 and 3, 91 n.º 1, 92 n.os 1 and 3, and 93 (whole). `covered` takes the
  article and the paragraph.
* Art. 99 n.º 1: "cinco anos de efectivo serviço numa Universidade" is 60 months. The person must be a docente for any
  category consequence; non-docentes get no category from this rule.

## Findings
None.

## Left out
The contents of the articles referred to (88, 89, 90, 90-A, 90-B, 91, 92) and the Decree-Laws cited (373/77, 555/77).
-/

namespace Law.Acts.Lei_19_1980.P003

open Law

/-- Publication date of Lei 19/80 in the Diário da República n.º 162/1980, Série I. -/
def publicacao : Date := ⟨1980, 7, 16⟩

/-- Academic categories involved. -/
inductive Categoria where
  | assistente
  | assistenteConvidado
  | professorAuxiliar
  deriving DecidableEq, Repr

/-- Service regime. -/
inductive Regime where
  | tempoIntegral
  | tempoParcial
  deriving DecidableEq, Repr

/-- A current leitor holding a licenciatura, of Portuguese nationality, and what they ask for. -/
structure LeitorLicenciado where
  portugues : Bool
  licenciado : Bool
  requereContratacaoAssistente : Bool
  regime : Option Regime
  desejaCessarComoLeitor : Bool

/-- Source: Lei 19/1980 [anexo] art. 93 n.º 1 (vigor 1900-01-01). Licensed Portuguese leitores who request it and opt for full time become assistentes; those wishing to cease as leitores and opting for part time become assistentes convidados. -/
def leitorCategoria (l : LeitorLicenciado) : Option Categoria :=
  if l.licenciado && l.portugues then
    if l.requereContratacaoAssistente && l.regime == some Regime.tempoIntegral then some Categoria.assistente
    else if l.desejaCessarComoLeitor && l.regime == some Regime.tempoParcial then some Categoria.assistenteConvidado
    else none
  else none

/-- Last day on which unlicensed leitores stay in office: 30 September 1981. -/
def fimLeitoresNaoLicenciados : Date := ⟨1981, 9, 30⟩

/-- Source: Lei 19/1980 [anexo] art. 93 n.º 2 (vigor 1900-01-01). An unlicensed leitor (national or foreign) stays in office until 30 September 1981 unless licensed in the meantime (`licenciadoEm`, if any). -/
def leitorNaoLicenciadoMantemFuncoes (licenciadoEm : Option Date) (hoje : Date) : Bool :=
  decide (hoje ≤ fimLeitoresNaoLicenciados) &&
    match licenciadoEm with
    | none => true
    | some d => decide (hoje < d)

/-- Source: Lei 19/1980 [anexo] art. 93 n.º 2 (vigor 1900-01-01). A Portuguese leitor who becomes licensed in the meantime falls under n.º 1. -/
def leitorNaoLicenciadoPassaAoN1 (portugues : Bool) (licenciadoEm : Option Date) (hoje : Date) : Bool :=
  portugues && decide (hoje ≤ fimLeitoresNaoLicenciados) &&
    match licenciadoEm with
    | none => false
    | some d => decide (d ≤ hoje)

/-- A current "equiparado a assistente". -/
structure Equiparado where
  condicoesDoutoramento : Bool
  regime : Regime
  mesesServico : Nat
  requereuPromocao : Bool
  deliberacaoConselhoCientifico : Bool

/-- Source: Lei 19/1980 [anexo] art. 96 n.º 1 (vigor 1900-01-01). Equiparados become assistentes convidados, or assistentes by council deliberation on request, with the doctoral conditions, full-time option and at least two years of service. -/
def equiparadoCategoria (e : Equiparado) : Categoria :=
  if e.requereuPromocao && e.deliberacaoConselhoCientifico && e.condicoesDoutoramento
      && e.regime == Regime.tempoIntegral && decide (24 ≤ e.mesesServico)
  then Categoria.assistente else Categoria.assistenteConvidado

/-- Source: Lei 19/1980 [anexo] art. 96 n.º 2 (vigor 1900-01-01). Equiparados contracted under DL 373/77 are assistentes convidados until the end of the (renewable) commission, unless promoted under n.º 1. -/
def equiparado373Categoria (e : Equiparado) (fimComissao : Date) (hoje : Date) : Option Categoria :=
  if equiparadoCategoria e == Categoria.assistente then some Categoria.assistente
  else if hoje ≤ fimComissao then some Categoria.assistenteConvidado
  else none

/-- Source: Lei 19/1980 [anexo] art. 97 (vigor 1900-01-01). Last day of the option period: ninety days from publication. -/
def fimPrazoOpcao : Date := publicacao.addDays 90

/-- Source: Lei 19/1980 [anexo] art. 97 (vigor 1900-01-01). Provisions whose staff may opt: 88; 90 n.os 1 and 3; 91 n.º 1; 92 n.os 1 and 3; 93. -/
def opcaoAbrangida (artigo : Nat) (numero : Option Nat) : Bool :=
  artigo == 88 || artigo == 93 ||
  ((artigo == 90 || artigo == 92) && (numero == some 1 || numero == some 3)) ||
  (artigo == 91 && numero == some 1)

/-- Source: Lei 19/1980 [anexo] art. 97 (vigor 1900-01-01). An option is timely if the staff are covered and it is made within ninety days from publication. -/
def opcaoTempestiva (artigo : Nat) (numero : Option Nat) (dataOpcao : Date) : Bool :=
  opcaoAbrangida artigo numero && decide (dataOpcao ≤ fimPrazoOpcao)

/-- Outcome of a pending doctoral (or equivalence) process under art. 99 n.os 1 and 2. -/
inductive ResultadoPendente where
  | semEfeito
  | professorAuxiliar
  | artigos88a90B (regime : Regime)
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 99 n.os 1 e 2 (vigor 1900-01-01). Approved pending doctorate (or equivalence recognised in a process begun under DL 555/77): a docente becomes professor auxiliar, unless with at least five years (60 months) of effective university service, when arts. 88 to 90-B apply according to the chosen regime. -/
def processoPendente (aprovado docente : Bool) (mesesServicoUniversitario : Nat) (regimeOpcao : Regime) : ResultadoPendente :=
  if aprovado && docente then
    if 60 ≤ mesesServicoUniversitario then ResultadoPendente.artigos88a90B regimeOpcao
    else ResultadoPendente.professorAuxiliar
  else ResultadoPendente.semEfeito

/-- Source: Lei 19/1980 [anexo] art. 99 n.º 3 (vigor 1900-01-01). Last day for the Direcção-Geral do Ensino Superior to submit pending appointment proposals to ministerial order: sixty days from publication. -/
def fimPrazoDGES : Date := publicacao.addDays 60

/-- Source: Lei 19/1980 [anexo] art. 99 n.º 3 (vigor 1900-01-01). The DGES complies if it submits on or before the deadline; whichever placement results is deemed verified at the entry into force of the diploma. -/
def dgesCumpre (dataSubmissao : Date) : Bool := decide (dataSubmissao ≤ fimPrazoDGES)

/-- Source: Lei 19/1980 [anexo] art. 99 n.º 3 (vigor 1900-01-01). Effective date of a placement of pending proposals: the entry into force. -/
def dataEfeitosColocacao (entradaEmVigor : Date) : Date := entradaEmVigor

/-! ## Theorems -/

/-- The option period ends on 14 October 1980. -/
theorem fimPrazoOpcao_eq : fimPrazoOpcao = ⟨1980, 10, 14⟩ := by decide +kernel

/-- The DGES period ends on 14 September 1980. -/
theorem fimPrazoDGES_eq : fimPrazoDGES = ⟨1980, 9, 14⟩ := by decide +kernel

/-- An unlicensed leitor never stays in office after 30 September 1981, whatever happens. -/
theorem leitor_nao_licenciado_limite (l : Option Date) (h : Date) (hh : fimLeitoresNaoLicenciados < h) :
    leitorNaoLicenciadoMantemFuncoes l h = false := by
  have : ¬ h ≤ fimLeitoresNaoLicenciados := Nat.not_le.mpr hh
  simp [leitorNaoLicenciadoMantemFuncoes, this]

/-- A leitor who passes to n.º 1 has necessarily stopped being a unlicensed leitor in office. -/
theorem passa_ao_n1_exclui_manutencao (p : Bool) (d h : Date) :
    leitorNaoLicenciadoPassaAoN1 p (some d) h = true →
    leitorNaoLicenciadoMantemFuncoes (some d) h = false := by
  intro hp
  simp only [leitorNaoLicenciadoPassaAoN1, Bool.and_eq_true, decide_eq_true_eq] at hp
  obtain ⟨⟨_, _⟩, hd⟩ := hp
  have : ¬ h < d := Nat.not_lt.mpr hd
  simp [leitorNaoLicenciadoMantemFuncoes, this]

/-- Only a Portuguese leitor can pass to n.º 1 (the foreign one just leaves). -/
theorem passa_ao_n1_so_portugues (d h : Date) :
    leitorNaoLicenciadoPassaAoN1 false d h = false := by
  simp [leitorNaoLicenciadoPassaAoN1]

/-- Promotion to assistente under art. 96 needs two years: below 24 months the equiparado is always convidado. -/
theorem equiparado_menos_de_dois_anos (e : Equiparado) (h : e.mesesServico < 24) :
    equiparadoCategoria e = Categoria.assistenteConvidado := by
  have : ¬ 24 ≤ e.mesesServico := Nat.not_le.mpr h
  simp [equiparadoCategoria, this]

/-- A part-time equiparado is never promoted. -/
theorem equiparado_tempo_parcial (e : Equiparado) (h : e.regime = Regime.tempoParcial) :
    equiparadoCategoria e = Categoria.assistenteConvidado := by
  simp [equiparadoCategoria, h]

/-- A licensed Portuguese leitor who requests and opts for full time is an assistente, whatever else holds. -/
theorem leitor_integral (l : LeitorLicenciado) (h1 : l.licenciado = true) (h2 : l.portugues = true)
    (h3 : l.requereContratacaoAssistente = true) (h4 : l.regime = some Regime.tempoIntegral) :
    leitorCategoria l = some Categoria.assistente := by
  simp [leitorCategoria, h1, h2, h3, h4]

/-- A foreign leitor is never covered by art. 93 n.º 1. -/
theorem leitor_estrangeiro (l : LeitorLicenciado) (h : l.portugues = false) : leitorCategoria l = none := by
  simp [leitorCategoria, h]

/-- Art. 97 does not cover art. 89, 90 n.º 2, 91 n.º 2 or 92 n.º 2, so an option relating to them is never timely. -/
theorem opcao_nao_abrangida (d : Date) :
    opcaoTempestiva 89 none d = false ∧ opcaoTempestiva 90 (some 2) d = false ∧
    opcaoTempestiva 91 (some 2) d = false ∧ opcaoTempestiva 92 (some 2) d = false := by
  simp [opcaoTempestiva, opcaoAbrangida]

/-- A late option is never timely, for any covered article. -/
theorem opcao_tardia (a : Nat) (n : Option Nat) (d : Date) (h : fimPrazoOpcao < d) :
    opcaoTempestiva a n d = false := by
  have : ¬ d ≤ fimPrazoOpcao := Nat.not_le.mpr h
  simp [opcaoTempestiva, this]

/-- Art. 99 n.º 1: a non-docente gets no category. -/
theorem pendente_nao_docente (a : Bool) (m : Nat) (r : Regime) :
    processoPendente a false m r = ResultadoPendente.semEfeito := by
  simp [processoPendente]

/-- Art. 99 n.º 1 cliff: 59 months give professor auxiliar, 60 months send to arts. 88 to 90-B. -/
theorem pendente_limite (r : Regime) :
    processoPendente true true 59 r = ResultadoPendente.professorAuxiliar ∧
    processoPendente true true 60 r = ResultadoPendente.artigos88a90B r := by
  simp [processoPendente]

end Law.Acts.Lei_19_1980.P003
