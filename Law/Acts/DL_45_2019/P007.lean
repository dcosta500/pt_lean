import Law.Common

/-!
# DL 45/2019 (orgânica da Autoridade Nacional de Emergência e Proteção Civil, ANEPC) — batch 007

Articles formalized: 9, 12, 14, 21, 22, 23, 25, 27, 33, 36. Triaged: 31 (reference-only: the list of posts is in
anexo II).

* art. 9: who holds which inspection prerogative (n.º 1 workers: a) to e); n.º 2 credentialed entities: a) to c)),
  the conditions of alíneas c) and d), and the lapse of the preventive measure if the president does not confirm the
  auto de notícia within 15 working days (n.º 3).
* art. 12: the grounds of the president's sanctioning powers (n.º 2), the provisional character of n.º 2 b),
  the three-year commission renewable without limit (n.º 3), the 10-year degree condition (n.º 4), substitution
  (n.º 9) and the remuneration as the highest among the heads of the agentes de proteção civil (n.º 10).
* art. 14: the director-general grade (n.º 1), the prior hearing for the Direção Nacional de Bombeiros (n.º 3) and the
  magistrate alternative for the head of the Inspeção (n.º 4).
* arts. 21, 22, 23, 25: grades of the command posts, experience requirements, hierarchy, substitution, accumulation
  without cumulated pay (art. 22 n.ºs 11-12), Algarve accumulation (art. 23 n.º 10), the 80 % pay of direção
  intermédia de 3.º grau (art. 25 n.º 6).
* art. 27: the 13 % / 6 % levies on insurance premiums (n.º 2 f)), their base (n.º 6), the regional beneficiary
  (n.º 7), the collecting insurer (n.º 8), the deposit month and the "sem qualquer dedução" rule (n.º 9).
* art. 33: the cap of 10 inspectors, eligibility, the commission of 3 years with at most two renewals, level 42 of
  the TRU and no extra pay for exemption from working hours.
* art. 36: the 90-day deadline for the diploma on the Sistema Nacional de Planeamento Civil de Emergência and the
  chair of its council.

Modelling choices and readings:
* Judgment facts ("risco iminente", "ordem ... fundamentada", "em tempo útil", "competência técnica, aptidão")
  are `Bool` inputs.
* Art. 9 n.º 3: working days elapsed since the auto de notícia are an input (`Nat`); the measure lapses when
  15 working days have passed without confirmation; a later confirmation does not revive it.
* Art. 12 n.º 3 ("renováveis por iguais períodos") is read as renewable without a numerical limit, in contrast with
  art. 33 n.º 2 (at most two renewals): `presidente_sem_limite_inspetores_com_limite`.
* Art. 22 n.º 12 only denies the right to add the two remunerations; the pay of the accumulating holder is read as
  at most the larger of the two (`art22_remuneracaoAdmissivel`); the text does not say which one applies.
* Art. 27 n.º 9 "no decurso do segundo mês a seguir àquele em que se efetuar a cobrança": months are absolute
  indices; deposit in month `m` for a collection in month `c` is timely iff `m ≤ c + 2` (an earlier deposit is read
  as also timely). Levies are exact values in units of 10⁻⁵ cent (`Law.scaled`); the statute gives no rounding.
* Art. 36 n.º 1: "90 dias após a publicação" counted in calendar days from the publication date (2019-04-01, from the
  DB header), first day excluded: deadline 2019-06-30.

Notes (not findings):
* Art. 27 n.º 11 refers to "os dados das contas bancárias referidos no n.º 8", but the accounts are in n.º 9; the
  duty to publish is unaffected (drafting slip).
* Art. 23: the 2.º comandante sub-regional must have 5 years of command in fire brigades (n.º 8), while his superior,
  the comandante sub-regional, needs 6 years of "experiência profissional relevante" with no command requirement
  (n.º 7): `art23_subordinado_exige_comando`. A design choice, not an inconsistency.
* Art. 25 n.º 4 recruits the commander of the special force "de entre indivíduos" (no degree), unlike every other
  command post of arts. 21-23 (`art25_sem_licenciatura`).

Findings: none.

Left out: the list of competences in art. 12 n.º 1 and art. 22 n.ºs 3-4 (organisational), art. 9 n.º 4 (the model
of the identity card is left to a portaria), art. 25 n.ºs 1-3 and 7, art. 27 n.ºs 1, 2 a)-e), g)-k), 3, 10, 11
(listing of revenues and procedural duties without a decidable condition), art. 36 n.º 2.
-/

namespace Law.Acts.DL_45_2019.P007
open Law

/-! ## Art. 9 — powers of authority -/

/-- The prerogatives of art. 9 n.º 1, alíneas a) to e). -/
inductive Prerrogativa
  | acederFiscalizar      -- a)
  | requisitar            -- b)
  | suspensaoPreventiva   -- c)
  | identificarPessoas    -- d)
  | solicitarColaboracao  -- e)
  deriving DecidableEq, Repr

/-- Who may claim the prerogatives. -/
inductive Titular
  | trabalhadorFiscalizacao  -- ANEPC worker performing inspection functions
  | entidadeCredenciada      -- entity credentialed by the ANEPC for inspection
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 45/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Workers hold a) to e); credentialed entities only a) to c). -/
def art9_detem : Titular → Prerrogativa → Bool
  | .trabalhadorFiscalizacao, _ => true
  | .entidadeCredenciada, .acederFiscalizar => true
  | .entidadeCredenciada, .requisitar => true
  | .entidadeCredenciada, .suspensaoPreventiva => true
  | .entidadeCredenciada, _ => false
  | .outro, _ => false

/-- Facts on which the exercise of alíneas c) and d) depends. -/
structure Facto9 where
  ordemEscrita : Bool
  ordemFundamentada : Bool
  riscoIminente : Bool         -- "da não aplicação dessas medidas possa resultar risco iminente"
  violacaoFlagrante : Bool
  policiaEmTempoUtil : Bool    -- "possível o recurso a autoridade policial em tempo útil"

/-- Source: DL 45/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). May the holder exercise the prerogative here? -/
def art9_podeExercer (t : Titular) (p : Prerrogativa) (f : Facto9) : Bool :=
  art9_detem t p &&
  match p with
  | .suspensaoPreventiva => f.ordemEscrita && f.ordemFundamentada && f.riscoIminente
  | .identificarPessoas => f.violacaoFlagrante && !f.policiaEmTempoUtil
  | _ => true

/-- Source: DL 45/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The preventive measure subsists after `decorridos`
working days iff it was confirmed by the president within 15 working days, or the 15 days have not yet run. -/
def art9_medidaSubsiste (decorridos : Nat) (confirmadaNoDia : Option Nat) : Bool :=
  match confirmadaNoDia with
  | some d => (d ≤ 15 && d ≤ decorridos) || decorridos ≤ 15
  | none => decorridos ≤ 15

/-- A confirmation after the 15th working day does not save the measure. -/
theorem art9_confirmacao_tardia (n d : Nat) (h : 15 < d) (hn : 15 < n) :
    art9_medidaSubsiste n (some d) = false := by
  simp [art9_medidaSubsiste]; omega

/-- A credentialed entity can never identify persons, whatever the facts. -/
theorem art9_entidade_nao_identifica (f : Facto9) :
    art9_podeExercer .entidadeCredenciada .identificarPessoas f = false := rfl

/-! ## Art. 12 — president -/

/-- Source: DL 45/2019 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The sanctioning powers require a breach of an ANEPC determination or of the technical norms of an activity under licensing, authorisation, certification or inspection. -/
def art12_poderesSancionatorios (incumprimentoDeterminacao infracaoNormas atividadeSujeita : Bool) : Bool :=
  incumprimentoDeterminacao || (infracaoNormas && atividadeSujeita)

/-- Source: DL 45/2019 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). The preventive suspension of a fire brigade needs a proposal of the director nacional de bombeiros or the inspector, and lasts only until the decision under DL 247/2007 art. 4. -/
def art12_suspensaoCorpoBombeiros (fundamento propostaDNB propostaInspetor decisaoProferida : Bool) : Bool :=
  fundamento && (propostaDNB || propostaInspetor) && !decisaoProferida

/-- Source: DL 45/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Total length of the president's commission after `r` renewals (three years each, no limit). -/
def art12_duracaoComissao (r : Nat) : Nat := 3 * (r + 1)

/-- Source: DL 45/2019 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Eligibility: degree completed at least 10 years ago plus the judgment requirements. -/
def art12_elegivelPresidente (anosDesdeLicenciatura : Nat) (competenciaAdequada : Bool) : Bool :=
  decide (10 ≤ anosDesdeLicenciatura) && competenciaAdequada

inductive Materia | operacional | outra deriving DecidableEq, Repr
inductive Substituto | comandanteNacional | diretorNacionalIndicado deriving DecidableEq, Repr

/-- Source: DL 45/2019 [decreto] art. 12 n.º 9 (vigor 1900-01-01). Substitute of the president in absences and impediments. -/
def art12_substituto : Materia → Substituto
  | .operacional => .comandanteNacional
  | .outra => .diretorNacionalIndicado

/-- Source: DL 45/2019 [decreto] art. 12 n.º 10 (vigor 1900-01-01). Pay equals the highest pay among the heads of the central-administration agentes de proteção civil (list given). -/
def art12_remuneracao (remuneracoesDirigentes : List Cents) : Cents :=
  remuneracoesDirigentes.foldr max 0

theorem art12_remuneracao_maior (l : List Cents) (x : Cents) (h : x ∈ l) :
    x ≤ art12_remuneracao l := by
  induction l with
  | nil => cases h
  | cons a t ih =>
    simp only [art12_remuneracao, List.foldr] at *
    cases h with
    | head => exact Int.le_max_left _ _
    | tail _ h' => exact Int.le_trans (ih h') (Int.le_max_right _ _)

/-! ## Grades of the posts (arts. 12, 14, 21, 22, 23, 25) -/

inductive Grau
  | superior1 | superior2 | intermedio1 | intermedio2 | intermedio3
  deriving DecidableEq, Repr

inductive Posto
  | presidente | diretorNacional
  | comandanteNacional | segundoComandanteNacional | adjuntoOperacoesNacional | chefeCelula
  | comandanteRegional | segundoComandanteRegional
  | comandanteSubRegional | segundoComandanteSubRegional
  | comandanteFEPC | segundoComandanteFEPC | adjuntoComandoFEPC
  deriving DecidableEq, Repr

/-- Source: DL 45/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Grade of each post (for the commanders of art. 21 n.º 6 and art. 25 n.º 4: the grade they are equated to for pay); also arts. 12 n.º 6, 21 n.º 7, 22 n.º 7, 23 n.º 6, 25 n.º 5. -/
def grau : Posto → Grau
  | .presidente => .superior1
  | .diretorNacional => .superior2
  | .comandanteNacional => .superior1
  | .segundoComandanteNacional => .superior2
  | .adjuntoOperacoesNacional => .intermedio1
  | .chefeCelula => .intermedio2
  | .comandanteRegional => .superior2
  | .segundoComandanteRegional => .intermedio1
  | .comandanteSubRegional => .intermedio1
  | .segundoComandanteSubRegional => .intermedio2
  | .comandanteFEPC => .intermedio1
  | .segundoComandanteFEPC => .intermedio2
  | .adjuntoComandoFEPC => .intermedio3

/-- Source: DL 45/2019 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Direct hierarchical superior; also art. 21 n.º 4, art. 22 n.ºs 5-6, art. 23 n.ºs 4-5. -/
def superior : Posto → Option Posto
  | .comandanteNacional => some .presidente
  | .segundoComandanteNacional => some .comandanteNacional
  | .adjuntoOperacoesNacional => some .comandanteNacional
  | .chefeCelula => some .comandanteNacional
  | .comandanteRegional => some .comandanteNacional
  | .segundoComandanteRegional => some .comandanteRegional
  | .comandanteSubRegional => some .comandanteRegional
  | .segundoComandanteSubRegional => some .comandanteSubRegional
  | _ => none

/-! ## Recruitment requirements (arts. 21-25) -/

inductive TipoExperiencia
  | relevante           -- "experiência profissional relevante para o cargo"
  | comandoANEPCouCB    -- command functions, in the ANEPC or in a fire brigade
  | comandoCB           -- command functions in fire brigades
  deriving DecidableEq, Repr

structure Candidato where
  licenciado : Bool
  anosRelevante : Nat
  anosComandoANEPC : Nat
  anosComandoCB : Nat
  competenciaAdequada : Bool

/-- Source: DL 45/2019 [decreto] art. 21 n.º 8 (vigor 1900-01-01). Recruitment requirement of a concursal post: (degree required?, kind of experience, years); also art. 22 n.º 8, art. 23 n.ºs 7-8, art. 25 n.º 4. -/
def requisito : Posto → Option (Bool × TipoExperiencia × Nat)
  | .adjuntoOperacoesNacional => some (true, .relevante, 6)
  | .chefeCelula => some (true, .relevante, 4)
  | .segundoComandanteRegional => some (true, .comandoANEPCouCB, 8)
  | .comandanteSubRegional => some (true, .relevante, 6)
  | .segundoComandanteSubRegional => some (true, .comandoCB, 5)
  | .comandanteFEPC => some (false, .comandoANEPCouCB, 8)
  | _ => none

def anosDe (c : Candidato) : TipoExperiencia → Nat
  | .relevante => c.anosRelevante
  | .comandoANEPCouCB => c.anosComandoANEPC + c.anosComandoCB
  | .comandoCB => c.anosComandoCB

/-- Source: DL 45/2019 [decreto] art. 23 n.º 8 (vigor 1900-01-01). Eligibility of a candidate for a concursal post; also art. 21 n.º 8, art. 22 n.º 8, art. 23 n.º 7, art. 25 n.º 4. -/
def elegivel (p : Posto) (c : Candidato) : Bool :=
  match requisito p with
  | none => false
  | some (lic, t, n) => (!lic || c.licenciado) && decide (n ≤ anosDe c t) && c.competenciaAdequada

/-- The 2.º comandante sub-regional needs command experience, his superior does not. -/
theorem art23_subordinado_exige_comando :
    ∃ c : Candidato, elegivel .comandanteSubRegional c = true ∧
      elegivel .segundoComandanteSubRegional c = false :=
  ⟨⟨true, 6, 0, 0, true⟩, rfl, rfl⟩

/-- Only the commander of the special force may be recruited without a degree. -/
theorem art25_sem_licenciatura (p : Posto) (lic : Bool) (t : TipoExperiencia) (n : Nat)
    (h : requisito p = some (lic, t, n)) (hl : lic = false) : p = .comandanteFEPC := by
  cases p <;> simp [requisito] at h <;> first | rfl | (obtain ⟨h1, _⟩ := h; subst hl; cases h1)

/-! ## Art. 14 — national directors -/

/-- Source: DL 45/2019 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The recruitment of the director of the Direção Nacional de Bombeiros requires the prior hearing of the Liga dos Bombeiros Portugueses and of the ANMP. -/
def art14_recrutamentoDNBRegular (ouvidaLiga ouvidaANMP : Bool) : Bool := ouvidaLiga && ouvidaANMP

/-- Source: DL 45/2019 [decreto] art. 14 n.º 4 (vigor 1900-01-01). The head of the Inspeção may be a judge or public prosecutor, besides those eligible under the estatuto do pessoal dirigente. -/
def art14_podeProverInspecao (elegivelEstatutoDirigente magistrado : Bool) : Bool :=
  elegivelEstatutoDirigente || magistrado

/-! ## Arts. 21-23 — commissions, accumulation, Algarve -/

/-- Source: DL 45/2019 [decreto] art. 21 n.º 6 (vigor 1900-01-01). Length of the commission of the national commander and 2.º commander after `r` renewals (three years each). -/
def art21_duracaoComissao (r : Nat) : Nat := 3 * (r + 1)

/-- Source: DL 45/2019 [decreto] art. 22 n.º 10 (vigor 1900-01-01). The regional commander is replaced by the 2.º comandante regional. -/
def art22_substitutoRegional : Posto := .segundoComandanteRegional

/-- Source: DL 45/2019 [decreto] art. 22 n.º 12 (vigor 1900-01-01). Pay of a regional (2.º) commander accumulating the sub-regional post (n.º 11): no sum, read as at most the larger of the two. -/
def art22_remuneracaoAdmissivel (r remRegional remSubRegional : Cents) : Prop :=
  r ≤ max remRegional remSubRegional

/-- Accumulation never yields the sum when both remunerations are positive. -/
theorem art22_sem_cumulacao (a b : Cents) (ha : 0 < a) (hb : 0 < b) :
    ¬ art22_remuneracaoAdmissivel (a + b) a b := by
  unfold art22_remuneracaoAdmissivel Cents at *
  intro h
  have := Int.max_def a b
  split at this <;> omega

/-- Source: DL 45/2019 [decreto] art. 22 n.º 11 (vigor 1900-01-01). Accumulation is allowed only within the area of jurisdiction and only between corresponding ranks. -/
def art22_acumulacaoPermitida (regional subRegional : Posto) (naAreaJurisdicao : Bool) : Bool :=
  naAreaJurisdicao &&
    ((regional == .comandanteRegional && subRegional == .comandanteSubRegional) ||
     (regional == .segundoComandanteRegional && subRegional == .segundoComandanteSubRegional))

/-- Source: DL 45/2019 [decreto] art. 23 n.º 10 (vigor 1900-01-01). Who exercises the functions of 2.º comandante sub-regional: in the Algarve, the comandante sub-regional himself. -/
def art23_exerceSegundoSubRegional (algarve : Bool) : Posto :=
  if algarve then .comandanteSubRegional else .segundoComandanteSubRegional

/-! ## Art. 25 — special force -/

/-- Source: DL 45/2019 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Pay of direção intermédia de 3.º grau: 80 % of the 2.º grau pay (units of 10⁻⁵ cent). -/
def art25_remuneracaoInt3 (remInt2 : Cents) : Int := scaled remInt2 80000

/-- Source: DL 45/2019 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Length of the commission of the special-force commander after `r` renewals. -/
def art25_duracaoComissao (r : Nat) : Nat := 3 * (r + 1)

theorem art25_int3_abaixo_int2 (x : Cents) (h : 0 < x) :
    art25_remuneracaoInt3 x < x * 100000 := by
  unfold art25_remuneracaoInt3 scaled Cents at *; omega

/-! ## Art. 27 — levies on insurance premiums -/

inductive Ramo
  | incendio | transporteMercadoriasPerigosas | colheitasPecuario | outro
  deriving DecidableEq, Repr

/-- Source: DL 45/2019 [decreto] art. 27 n.º 2 f) (vigor 1900-01-01). Levy rate in milli-percent on the gross premium. -/
def art27_taxa : Ramo → Rate
  | .incendio => 13000
  | .transporteMercadoriasPerigosas => 13000
  | .colheitasPecuario => 6000
  | .outro => 0

/-- Source: DL 45/2019 [decreto] art. 27 n.º 6 (vigor 1900-01-01). Levy (10⁻⁵ cent) on the premium part attributable to the risk (whole premium, accessory risk or share of a multirisk policy); for crops and livestock the bonuses are added (n.º 2 f) ii)). -/
def art27_receita (r : Ramo) (premioParteRisco bonificacoes : Cents) : Int :=
  match r with
  | .colheitasPecuario => scaled (premioParteRisco + bonificacoes) (art27_taxa r)
  | _ => scaled premioParteRisco (art27_taxa r)

inductive Residencia | continente | madeira | acores | estrangeiro deriving DecidableEq, Repr
inductive Beneficiario | anepc | srpcMadeira | srpcbAcores deriving DecidableEq, Repr

/-- Source: DL 45/2019 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Beneficiary of the levy by the policyholder's residence or seat. -/
def art27_beneficiario : Residencia → Beneficiario
  | .madeira => .srpcMadeira
  | .acores => .srpcbAcores
  | _ => .anepc

/-- Source: DL 45/2019 [decreto] art. 27 n.º 8 (vigor 1900-01-01). Insurer responsible for collecting: the leader under co-insurance, else the insurer. -/
def art27_responsavel {S : Type} (seguradora : S) (lider : Option S) : S :=
  lider.getD seguradora

/-- Source: DL 45/2019 [decreto] art. 27 n.º 9 (vigor 1900-01-01). Deposit timely: by the second month after the collection month, and without any deduction. -/
def art27_depositoRegular (mesCobranca mesDeposito : Nat) (cobrado depositado : Cents) : Bool :=
  decide (mesDeposito ≤ mesCobranca + 2) && decide (depositado = cobrado)

/-- The fire levy is more than double the crops levy for the same base. -/
theorem art27_incendio_mais_do_dobro (p : Cents) (h : 0 < p) :
    2 * art27_receita .colheitasPecuario p 0 < art27_receita .incendio p 0 := by
  simp only [art27_receita, art27_taxa, scaled, Cents] at *; omega

/-! ## Art. 33 — inspectors -/

/-- Source: DL 45/2019 [decreto] art. 33 n.º 1 (vigor 1900-01-01). A further designation is allowed only below the cap of 10, for graduates with at least 5 years of relevant experience, on proposal of the president. -/
def art33_designacaoPermitida (jaDesignados : Nat) (licenciado : Bool) (anosExperiencia : Nat)
    (propostaPresidente : Bool) : Bool :=
  decide (jaDesignados < 10) && licenciado && decide (5 ≤ anosExperiencia) && propostaPresidente

/-- Source: DL 45/2019 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Renewal allowed only while fewer than two renewals have taken place; length after `r` renewals. -/
def art33_renovacaoPermitida (renovacoes : Nat) : Bool := decide (renovacoes < 2)

def art33_duracaoComissao (r : Nat) : Nat := 3 * (r + 1)

/-- Source: DL 45/2019 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Pay level of the TRU; n.º 4: no additional pay for exemption from working hours. -/
def art33_nivelTRU : Nat := 42

/-- Source: DL 45/2019 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Monthly pay: the TRU level-42 amount, whatever the hours worked. -/
def art33_remuneracao (valorNivel42 : Cents) (_horasExtra : Nat) : Cents := valorNivel42

/-- Inspectors serve at most 9 years; the president (art. 12 n.º 3) has no limit. -/
theorem presidente_sem_limite_inspetores_com_limite :
    (∀ r, art33_renovacaoPermitida r = true → art33_duracaoComissao (r + 1) ≤ 9) ∧
    (∀ n, ∃ r, n ≤ art12_duracaoComissao r) := by
  refine ⟨fun r h => ?_, fun n => ⟨n, ?_⟩⟩
  · simp [art33_renovacaoPermitida] at h; simp [art33_duracaoComissao]; omega
  · simp [art12_duracaoComissao]; omega

/-! ## Art. 36 — Sistema Nacional de Planeamento Civil de Emergência -/

/-- Source: DL 45/2019 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Deadline for the own diploma: 90 days after publication (2019-04-01). -/
def art36_prazoDiploma : Date := Date.addDays ⟨2019, 4, 1⟩ 90

theorem art36_prazo_30_junho : art36_prazoDiploma = ⟨2019, 6, 30⟩ := by decide

/-- Source: DL 45/2019 [decreto] art. 36 n.º 3 (vigor 1900-01-01). The council is chaired by the ANEPC president. -/
def art36_presidenteConselho : Posto := .presidente

end Law.Acts.DL_45_2019.P007
