import Law.Prazos.Counting

/-!
# DL 79/2011: batch 002 (regulations on equidae, semen, poultry and imports of live animals)

## Formalized
* [anexo10] (Anexo V, equídeos), arts. 22, 23, 24: contra-ordenações, fine frame, proceeds, accessory sanctions.
* [anexo12] (Anexo VII, sémen), arts. 6, 8, 13, 14, 15.
* [anexo13] (Anexo VIII, aves de capoeira), arts. 5, 8, 10, 11, 12, 13, 14, 17, 24, 28, 29, 30.
* [anexo14] (Anexo IX, importação de animais), arts. 3, 8, 17, 18.

## Modelling choices
* Money is `Cents` (`Law.Common`): 250 € is `25000`. Shares of the proceeds use `Law.scaled` with milli-percent
  (60 % is `60000`), so the result is in units of 10⁻⁵ cent and no rounding is invented.
* The four "Contra-ordenações" articles have the same fine frame (n.os 2 and 3), the same list shape in n.º 1 and the
  same competence clause (n.º 4, DGV: not encoded, it is a pure allocation of competence). The generic definitions
  `limitesCoima`, `distribuicao` and `sancaoPermitida` are used by one citing definition per article.
* An infraction in n.º 1 "incumprimento do artigo X" is a table from the letter of the alínea to the provisions
  (`Prov = (artigo, n.º)`, n.º 0 = the whole article) whose breach constitutes it; whether a provision was breached is an
  input (`incumpre`). The table keeps the statute's letters (there is no `k`: `j)` is followed by `l)`).
* Facts of judgment ("em função da gravidade da infracção e da culpa do agente", suspicion of disease, clinical signs)
  are `Bool` inputs. Periods are counted in whole days or hours as inputs, with the boundary stated in the definition.
* Documents the statute describes (health certificate, notification) are records of `Bool`/`Nat` fields; the
  conditions of the lettered list are all cumulative ("devem ser").

## Readings
* Fine frame, n.º 3 "a tentativa e a negligência são puníveis, sendo os limites ... reduzidos para metade": both the
  minimum and the maximum are halved (125 € to 1 870 € and 22 445 €), once even if attempt and negligence concur.
* Proceeds, n.º 2 "constitui receita própria das mesmas": when the fine was applied in an autonomous region the whole
  amount (not only the 60 % of the State) is the region's own revenue.
* Accessory sanctions, n.º 2: the two years end, at the latest, on the day corresponding to the decision (24 months,
  `Law.Prazos.addMonths`). The loss of animals or products (alínea a)) has no duration.
* [anexo12] art. 8 n.º 4: "no prazo de 30 dias" for frozen semen is read as: destruction is possible once more than 30
  days have run without the third country authorising re-dispatch. For fresh semen there is no wait.
* [anexo12] art. 8 n.º 2: the exception covers lots in customs transit to a third country. "Em caso de renúncia" the
  rule of n.º 1 applies to the transit in course; so an exempt lot is one in such transit that was not renounced.
* [anexo13] art. 5: n.os 1 and 2 are cumulative (species, captive, and one of the purposes). "Mais de seis semanas"
  ([anexo13] art. 8) is 43 days or more; "não inferior a seis semanas" (art. 10) is 42 days or more.
* [anexo13] art. 14 n.º 4: the text of alíneas a) to c) is garbled in the DB ("Aí introduzida"). It is read as three
  prohibitions on the birds: vaccination in the 21 days before dispatch, introduction in that period, vaccination at
  quarantine posts.
* [anexo13] art. 13: n.os 2 to 4 are read as applying to the small lots of n.º 1 (the title is "Lotes de pequena
  dimensão"); n.º 5 removes ratites from all of n.os 1 to 4, so for ratites the small-lot exemption does not exist.
* [anexo14] art. 3 n.º 4: the customs rule is a necessary condition ("só deve autorizar ... se"), and only for the
  territories of anexo I of DL 210/2000.

## Findings
None. (Checked: the age categories of [anexo13] art. 5 leave a fed chick under 72 hours outside every category
(`ave_alimentada_sem_categoria`), but arts. 13 and 17 speak of "aves de capoeira" in general, so this is not a gap in
the regime, only in the labels.)

## Left out
* Competence of the DGV in the n.º 4 of each "Contra-ordenações" article (organisational).
* [anexo12] art. 6 n.º 4 and [anexo13] art. 8 n.º 1 b) (conditions of "anexo C"), n.º 4 (Regulamento (CE) n.º 617/2008),
  [anexo14] art. 8 n.º 2 (Portaria n.º 575/93): the content of the other act is an input.
* The articles cited in the infraction lists are in other batches or modules; their breach is an input.
-/

namespace Law.Acts.DL_79_2011.P002

open Law.Prazos (addMonths)

/-! ## Common tools for the "Contra-ordenações", "Produto das coimas" and "Sanções acessórias" articles -/

/-- Euros as cents. -/
def euros (n : Nat) : Cents := (n : Int) * 100

/-- A provision cited by an infraction: (article, n.º); n.º `0` is the whole article. -/
abbrev Prov := Nat × Nat

/-- The lettered infractions of an n.º 1: letter and the provisions whose breach constitutes it. -/
abbrev Tabela := List (Char × List Prov)

/-- Alínea `a` is an infraction when at least one of its provisions is breached. -/
def constitui (t : Tabela) (incumpre : Prov → Bool) (a : Char) : Bool :=
  t.any fun (l, ps) => l == a && ps.any incumpre

/-- Some alínea of the table is an infraction. -/
def constituiAlguma (t : Tabela) (incumpre : Prov → Bool) : Bool :=
  t.any fun (_, ps) => ps.any incumpre

/-- The fine frame (minimum, maximum) common to the four articles: `250 € - 3 740 €` for natural persons,
`250 € - 44 890 €` for legal persons; attempt or negligence halves both limits. -/
def limitesCoima (colectiva tentativaOuNegligencia : Bool) : Cents × Cents :=
  let mn := euros 250
  let mx := if colectiva then euros 44890 else euros 3740
  if tentativaOuNegligencia then (mn / 2, mx / 2) else (mn, mx)

/-- A fine amount lies within the frame. -/
def coimaDentro (colectiva tentativaOuNegligencia : Bool) (valor : Cents) : Bool :=
  let (mn, mx) := limitesCoima colectiva tentativaOuNegligencia
  decide (mn ≤ valor ∧ valor ≤ mx)

/-- How a fine is shared, in units of 10⁻⁵ cent. `regiao` is the autonomous region's own revenue. -/
structure Partilha where
  estado : Int
  autuante : Int
  instrutora : Int
  decisora : Int
  regiao : Int
  deriving DecidableEq, Repr

/-- 60 % State, 10 % entity that drew up the auto, 10 % entity that investigated, 20 % entity that decided;
in an autonomous region the whole amount is its own revenue. -/
def distribuicao (regiaoAutonoma : Bool) (coima : Cents) : Partilha :=
  if regiaoAutonoma then ⟨0, 0, 0, 0, Law.scaled coima 100000⟩
  else ⟨Law.scaled coima 60000, Law.scaled coima 10000, Law.scaled coima 10000, Law.scaled coima 20000, 0⟩

def Partilha.total (p : Partilha) : Int := p.estado + p.autuante + p.instrutora + p.decisora + p.regiao

/-- The accessory sanctions of the three "Sanções acessórias" articles. -/
inductive Sancao
  | perda        -- a) perda de animais ou produtos
  | interdicao   -- b) interdição do exercício de profissão ou actividade dependente de título público
  | encerramento -- c) encerramento de estabelecimento sujeito a autorização ou licença
  | suspensao    -- d) suspensão de autorizações, licenças e alvarás
  deriving DecidableEq, Repr

/-- An accessory sanction may be applied together with a fine, when gravity and fault justify it; those of
alíneas b) to d) end at most two years after the final conviction decision. -/
def sancaoPermitida (s : Sancao) (comCoima justificadaPorGravidadeECulpa : Bool)
    (decisaoDefinitiva fim : Date) : Bool :=
  comCoima && justificadaPorGravidadeECulpa &&
    (match s with
     | .perda => true
     | _ => decide (fim.toDays ≤ (addMonths decisaoDefinitiva 24).toDays))

/-! ## Anexo V (equídeos), arts. 22 to 24 -/

/-- Infractions of [anexo10] art. 22 n.º 1. -/
def tabela_anexo10_22 : Tabela :=
  [('a', [(4, 0), (7, 0)]), ('b', [(5, 0)]), ('c', [(9, 0), (10, 0)]), ('d', [(11, 0)]), ('e', [(12, 0)]),
   ('f', [(14, 0)]), ('g', [(15, 0)]), ('h', [(16, 0)]), ('i', [(17, 0)]), ('j', [(18, 0)]), ('l', [(19, 0)]),
   ('m', [(6, 0), (11, 0), (13, 0), (19, 0)])]

/-- Source: DL 79/2011 [anexo10] art. 22 n.º 1 (vigor 1900-01-01). Letter `a` of the list is an infraction when a cited provision is breached. -/
def anexo10Art22Infraccao (incumpre : Prov → Bool) (a : Char) : Bool := constitui tabela_anexo10_22 incumpre a

/-- Source: DL 79/2011 [anexo10] art. 22 n.ºs 2, 3 (vigor 1900-01-01). The fine is within 250 € to 3 740 € (natural) or 44 890 € (legal), halved for attempt or negligence. -/
def anexo10Art22CoimaDentro (colectiva tentativaOuNegligencia : Bool) (valor : Cents) : Bool :=
  coimaDentro colectiva tentativaOuNegligencia valor

/-- Source: DL 79/2011 [anexo10] art. 23 n.ºs 1, 2 (vigor 1900-01-01). 60/10/10/20 split of the fines; own revenue of an autonomous region. -/
def anexo10Art23Partilha (regiaoAutonoma : Bool) (coima : Cents) : Partilha := distribuicao regiaoAutonoma coima

/-- Source: DL 79/2011 [anexo10] art. 24 n.ºs 1, 2 (vigor 1900-01-01). Accessory sanctions accompany the fine; b) to d) last at most two years from the final decision. -/
def anexo10Art24Permitida (s : Sancao) (comCoima justificada : Bool) (decisao fim : Date) : Bool :=
  sancaoPermitida s comCoima justificada decisao fim

/-! ## Anexo VII (sémen), arts. 6, 8, 13 to 15 -/

/-- Facts about a lot of semen for [anexo12] art. 6. -/
structure SemenImportado where
  paisNaLista : Bool            -- third country on the list of art. 4 n.º 1
  mesesNoPaisAntesColheita : Nat
  cumprePrescricoes : Bool      -- meets the police-sanitary prescriptions adopted by the Community procedure

/-- The elements to be taken into account in the prescriptions of art. 6 n.º 3. -/
structure ElementosPrescricoes where
  zonasContiguas : Bool
  efectivoDoCentro : Bool
  animalDador : Bool
  analisesAoSemen : Bool

/-- Source: DL 79/2011 [anexo12] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Import only from a listed country, from animals there at least three months before collection, meeting the prescriptions. -/
def anexo12Art6Importavel (s : SemenImportado) : Bool :=
  s.paisNaLista && decide (3 ≤ s.mesesNoPaisAntesColheita) && s.cumprePrescricoes

/-- Source: DL 79/2011 [anexo12] art. 6 n.º 3 (vigor 1900-01-01). The prescriptions took all four elements into account. -/
def anexo12Art6PrescricoesCompletas (e : ElementosPrescricoes) : Bool :=
  e.zonasContiguas && e.efectivoDoCentro && e.animalDador && e.analisesAoSemen

/-- Facts about a lot at the border for [anexo12] art. 8. -/
structure LoteSemen where
  paisNaLista : Bool
  deCentroDeColheita : Bool
  paisComImportacoesProibidas : Bool  -- prohibited under art. 11 n.º 2
  certificadoConforme : Bool          -- meets the conditions of art. 7
  emTransitoParaPaisTerceiro : Bool
  renunciouAoTransito : Bool

/-- Source: DL 79/2011 [anexo12] art. 8 n.º 2 (vigor 1900-01-01). A lot in customs transit to a third country, not renounced, is outside the control rule of n.º 1. -/
def anexo12Art8Excepcao (l : LoteSemen) : Bool := l.emTransitoParaPaisTerceiro && !l.renunciouAoTransito

/-- Source: DL 79/2011 [anexo12] art. 8 n.ºs 1, 2 (vigor 1900-01-01). Entry is prohibited when a) to d) holds, unless the lot is in third-country transit. -/
def anexo12Art8EntradaProibida (l : LoteSemen) : Bool :=
  !anexo12Art8Excepcao l &&
    (!l.paisNaLista || !l.deCentroDeColheita || l.paisComImportacoesProibidas || !l.certificadoConforme)

/-- Source: DL 79/2011 [anexo12] art. 8 n.º 3 (vigor 1900-01-01). Quarantine on suspicion of infection or contamination, if it does not change the shelf life. -/
def anexo12Art8QuarentenaPermitida (suspeita alteraPrazoValidade : Bool) : Bool := suspeita && !alteraPrazoValidade

/-- Fresh or frozen semen. -/
inductive Estado | congelado | fresco
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo12] art. 8 n.º 4 (vigor 1900-01-01). Destruction after a prohibited entry if the country did not authorise re-dispatch: frozen, after 30 days; fresh, immediately. -/
def anexo12Art8PodeOrdenarDestruicao (entradaProibida : Bool) (e : Estado) (diasDesdeProibicao : Nat)
    (paisAutorizouReexpedicao : Bool) : Bool :=
  entradaProibida && !paisAutorizouReexpedicao &&
    (match e with
     | .congelado => decide (30 < diasDesdeProibicao)
     | .fresco => true)

/-- Infractions of [anexo12] art. 13 n.º 1. -/
def tabela_anexo12_13 : Tabela :=
  [('a', [(3, 0)]), ('b', [(5, 0)]), ('c', [(4, 1)]), ('d', [(5, 0)]), ('e', [(6, 0)]), ('f', [(7, 0)]),
   ('g', [(8, 0), (10, 0), (11, 0)])]

/-- Source: DL 79/2011 [anexo12] art. 13 n.º 1 (vigor 1900-01-01). Letter `a` of the list is an infraction when a cited provision is breached. -/
def anexo12Art13Infraccao (incumpre : Prov → Bool) (a : Char) : Bool := constitui tabela_anexo12_13 incumpre a

/-- Source: DL 79/2011 [anexo12] art. 13 n.ºs 2, 3 (vigor 1900-01-01). Fine frame as in the other regulations, halved for attempt or negligence. -/
def anexo12Art13CoimaDentro (colectiva tentativaOuNegligencia : Bool) (valor : Cents) : Bool :=
  coimaDentro colectiva tentativaOuNegligencia valor

/-- Source: DL 79/2011 [anexo12] art. 14 n.ºs 1, 2 (vigor 1900-01-01). 60/10/10/20 split of the fines; own revenue of an autonomous region. -/
def anexo12Art14Partilha (regiaoAutonoma : Bool) (coima : Cents) : Partilha := distribuicao regiaoAutonoma coima

/-- Source: DL 79/2011 [anexo12] art. 15 n.ºs 1, 2 (vigor 1900-01-01). Accessory sanctions accompany the fine; b) to d) last at most two years from the final decision. -/
def anexo12Art15Permitida (s : Sancao) (comCoima justificada : Bool) (decisao fim : Date) : Bool :=
  sancaoPermitida s comCoima justificada decisao fim

/-! ## Anexo VIII (aves de capoeira), arts. 5, 8, 10 to 14, 17, 24, 28 to 30 -/

/-- Species of art. 5 n.º 1; `corredora` are the ratites. -/
inductive Especie
  | galinha | peru | pintada | pato | ganso | codorniz | pombo | faisao | perdiz | corredora | outra
  deriving DecidableEq, Repr

/-- Purpose for which a bird is kept (art. 5 n.º 2). `reproducao` is the production of eggs for incubation. -/
inductive Fim
  | reproducao | carneOuOvosConsumo | cinegeticas | outro
  deriving DecidableEq, Repr

/-- A bird, for the definitions of art. 5. -/
structure Ave where
  especie : Especie
  emCativeiro : Bool
  fim : Fim
  horasDeVida : Nat
  alimentada : Bool
  patoDeBarbariaOuCruzamento : Bool
  directoAoMatadouro : Bool
  horasAteAbateAposChegada : Nat

/-- Source: DL 79/2011 [anexo13] art. 5 n.ºs 1, 2 (vigor 1900-01-01). Poultry: a listed species, kept in captivity for reproduction, meat or eggs for consumption, or game restocking. -/
def aveDeCapoeira (a : Ave) : Bool :=
  decide (a.especie ≠ .outra) && a.emCativeiro && decide (a.fim ≠ .outro)

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 3 (vigor 1900-01-01). Slaughter poultry: taken directly to the slaughterhouse, slaughtered at the latest 72 hours after arrival. -/
def aveDeAbate (a : Ave) : Bool :=
  aveDeCapoeira a && a.directoAoMatadouro && decide (a.horasAteAbateAposChegada ≤ 72)

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 4 (vigor 1900-01-01). "De rendimento": 72 hours or more, for meat or eggs for consumption or game restocking. -/
def aveDeRendimento (a : Ave) : Bool :=
  aveDeCapoeira a && decide (72 ≤ a.horasDeVida) && (a.fim == .carneOuOvosConsumo || a.fim == .cinegeticas)

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 5 (vigor 1900-01-01). Breeding poultry: 72 hours or more, for eggs for incubation. -/
def aveDeReproducao (a : Ave) : Bool :=
  aveDeCapoeira a && decide (72 ≤ a.horasDeVida) && a.fim == .reproducao

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 8 (vigor 1900-01-01). Day-old chick: poultry under 72 hours, not yet fed (Barbary ducks and crosses may be fed). -/
def pintoDoDia (a : Ave) : Bool :=
  aveDeCapoeira a && decide (a.horasDeVida < 72) && (!a.alimentada || a.patoDeBarbariaOuCruzamento)

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 7 (vigor 1900-01-01). Hatching eggs: laid by poultry and meant to be incubated. -/
def ovoParaIncubacao (produzidoPorAveDeCapoeira destinadoAIncubacao : Bool) : Bool :=
  produzidoPorAveDeCapoeira && destinadoAIncubacao

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 9 (vigor 1900-01-01). Outbreak: holding or place with groups of animals where one or more cases of disease are confirmed. -/
def foco (comGruposDeAnimais : Bool) (casosConfirmados : Nat) : Bool :=
  comGruposDeAnimais && decide (1 ≤ casosConfirmados)

/-- A bird's place in a candidate flock. -/
structure AveNoBando where
  estatutoSanitario : Nat
  local_ : Nat           -- the same place or enclosure
  unidadeEpidemiologica : Nat
  emBateria : Bool
  volumeDeAr : Nat       -- air volume shared in batteries

/-- Source: DL 79/2011 [anexo13] art. 5 n.º 6 (vigor 1900-01-01). The birds form one flock: same health status and epidemiological unit, and the same place (batteries: the same air volume). -/
def formamBando (l : List AveNoBando) : Bool :=
  match l with
  | [] => false
  | h :: _ =>
    l.all fun b =>
      b.estatutoSanitario == h.estatutoSanitario && b.unidadeEpidemiologica == h.unidadeEpidemiologica &&
        (if h.emBateria then b.emBateria && b.volumeDeAr == h.volumeDeAr else b.local_ == h.local_)

/-- Facts about the flock of origin of hatching eggs (art. 8). -/
structure BandoDeOvos where
  diasNoEstabelecimento : Nat           -- in the establishment of art. 6 a)
  vacinado : Bool
  vacinacaoConforme : Bool              -- conditions of anexo C
  exameOficialFeito : Bool
  horasDesdeExameOficial : Nat
  semSinaisClinicos : Bool
  inspeccoesMensaisOficiais : Bool
  diasDesdeUltimaInspeccao : Nat
  registosExaminados : Bool             -- n.º 2
  estadoActualAvaliado : Bool           -- n.º 2, with information of the person responsible in the last 72 hours

/-- Source: DL 79/2011 [anexo13] art. 8 n.ºs 1, 2 (vigor 1900-01-01). Conditions of the flock of origin of hatching eggs: more than six weeks, vaccination rules, official exam within 72 hours, monthly inspections (last within 31 days) with records and health assessment. -/
def bandoDeOvosApto (b : BandoDeOvos) : Bool :=
  decide (42 < b.diasNoEstabelecimento) &&
  (!b.vacinado || b.vacinacaoConforme) &&
  (b.exameOficialFeito && decide (b.horasDesdeExameOficial ≤ 72) && b.semSinaisClinicos) &&
  (b.inspeccoesMensaisOficiais && decide (b.diasDesdeUltimaInspeccao ≤ 31) && b.registosExaminados && b.estadoActualAvaliado)

/-- Source: DL 79/2011 [anexo13] art. 8 n.ºs 3, 4, 5 (vigor 1900-01-01). Exam on suspicion of disease; identification and disinfection at dispatch; notification if a disease transmissible through eggs appeared in the flock. -/
def ovosExpedicaoConforme (suspeitaDeDoenca exameDeSuspeitaFeito identificadosConformeRegulamento desinfectados
    doencaTransmissivelPorOvos notificouCentroEAutoridades : Bool) : Bool :=
  (!suspeitaDeDoenca || exameDeSuspeitaFeito) && identificadosConformeRegulamento && desinfectados &&
    (!doencaTransmissivelPorOvos || notificouCentroEAutoridades)

/-- Source: DL 79/2011 [anexo13] art. 8 n.º 6 (vigor 1900-01-01). Official vet: authorised by the veterinary services of a third country to inspect live animals and issue official certification. -/
def veterinarioOficialPaisTerceiro (autorizadoParaInspeccionar autorizadoParaCertificar : Bool) : Bool :=
  autorizadoParaInspeccionar && autorizadoParaCertificar

/-- Facts about breeding or rendimento birds at dispatch (art. 10). -/
structure AvesExpedicao where
  desdeNascimento : Bool                -- stayed there since birth
  diasNoEstabelecimento : Nat           -- in the establishment of art. 4 n.º 2 a)
  vacinadas : Bool
  vacinacaoConforme : Bool
  exameOficialFeito : Bool
  horasDesdeExame : Nat
  semSinaisClinicos : Bool

/-- Source: DL 79/2011 [anexo13] art. 10 (vigor 1900-01-01). Dispatch of breeding and rendimento birds: at least six weeks (or since birth) in the establishment, vaccination rules, official exam within 48 hours. -/
def expedicaoReproducaoRendimento (a : AvesExpedicao) : Bool :=
  (a.desdeNascimento || decide (42 ≤ a.diasNoEstabelecimento)) &&
  (!a.vacinadas || a.vacinacaoConforme) &&
  (a.exameOficialFeito && decide (a.horasDesdeExame ≤ 48) && a.semSinaisClinicos)

/-- Facts about the holding of origin (arts. 11, 12). -/
structure ExploracaoOrigem where
  desdeNascimento : Bool
  diasNaExploracao : Nat
  semPoliciaSanitaria : Bool            -- free of sanitary police measures
  foraDeZonaRestritiva : Bool
  exameDoBandoFeito : Bool
  diasDesdeExame : Nat
  horasDesdeExame : Nat
  semSinaisClinicos : Bool
  diasSemContactoComIntroduzidas : Nat  -- art. 12: no contact with recently introduced birds

/-- Source: DL 79/2011 [anexo13] art. 11 n.ºs 1, 2 (vigor 1900-01-01). Slaughter poultry: more than 21 days (or since birth) on a holding free of sanitary measures and outside a restricted zone, flock exam within five days with no signs. -/
def expedicaoAbate (e : ExploracaoOrigem) : Bool :=
  (e.desdeNascimento || decide (21 < e.diasNaExploracao)) && e.semPoliciaSanitaria && e.foraDeZonaRestritiva &&
  (e.exameDoBandoFeito && decide (e.diasDesdeExame ≤ 5) && e.semSinaisClinicos)

/-- Source: DL 79/2011 [anexo13] art. 12 n.ºs 1, 2 (vigor 1900-01-01). Game-restocking poultry over 72 hours: more than 21 days (or since birth), no contact with newly introduced birds in the last two weeks, free of measures, outside a restricted zone, exam within 48 hours. -/
def expedicaoCinegeticas (e : ExploracaoOrigem) : Bool :=
  ((e.desdeNascimento || decide (21 < e.diasNaExploracao)) && decide (14 ≤ e.diasSemContactoComIntroduzidas)) &&
  e.semPoliciaSanitaria && e.foraDeZonaRestritiva &&
  (e.exameDoBandoFeito && decide (e.horasDesdeExame ≤ 48) && e.semSinaisClinicos)

/-- Source: DL 79/2011 [anexo13] art. 12 n.º 3 (vigor 1900-01-01). Art. 6 does not apply to the birds of art. 12 n.os 1 and 2. -/
def artigo6AplicaseACinegeticas : Bool := false

/-- Small-lot facts (art. 13). -/
structure LotePequeno where
  unidades : Nat
  comercioIntracomunitario : Bool
  contemRatites : Bool
  desdeEclosaoNaComunidade : Bool
  mesesNaComunidade : Nat
  semSintomasClinicos : Bool
  vacinacaoConformeOuNaoVacinado : Bool
  semPoliciaSanitaria : Bool
  foraDeZonaRestritiva : Bool
  todasAvesTestadasSalmonella : Bool
  diasDesdeTesteSalmonella : Nat
  resultadoNegativo : Bool
  eOvosOuPintos : Bool
  bandoTestadoAmostraConfianca95Prevalencia5 : Bool
  mesesDesdeTesteDoBando : Nat

/-- Source: DL 79/2011 [anexo13] art. 13 n.ºs 1, 5 (vigor 1900-01-01). Arts. 6 to 8 and 15 do not apply to intra-community small lots of fewer than 20 units, except for ratites. -/
def dispensaArts6a8e15 (l : LotePequeno) : Bool :=
  decide (l.unidades < 20) && l.comercioIntracomunitario && !l.contemRatites

/-- Source: DL 79/2011 [anexo13] art. 13 n.ºs 2, 3, 4, 5 (vigor 1900-01-01). Conditions of origin of a small lot: Community for three months, no clinical signs, vaccination, no measures, outside restricted zones, negative Salmonella tests within a month, and for eggs and day-old chicks a flock test within three months. -/
def lotePequenoConforme (l : LotePequeno) : Bool :=
  l.contemRatites ||
  ((l.desdeEclosaoNaComunidade || decide (3 ≤ l.mesesNaComunidade)) && l.semSintomasClinicos &&
   l.vacinacaoConformeOuNaoVacinado && l.semPoliciaSanitaria && l.foraDeZonaRestritiva &&
   (l.todasAvesTestadasSalmonella && decide (l.diasDesdeTesteSalmonella ≤ 31) && l.resultadoNegativo) &&
   (!l.eOvosOuPintos || (l.bandoTestadoAmostraConfianca95Prevalencia5 && decide (l.mesesDesdeTesteDoBando ≤ 3))))

/-- Facts for dispatch to places where vaccination is not practised (art. 14). -/
structure DestinoSemVacinacao where
  bandoNaoVacinado : Bool
  vacinaInactiva : Bool
  vacinaViva : Bool
  diasEntreVacinaVivaERecolha : Nat

/-- Source: DL 79/2011 [anexo13] art. 14 n.º 1 (vigor 1900-01-01). Hatching eggs from flocks not vaccinated, vaccinated with inactivated vaccine, or with live vaccine at least 30 days before collection. -/
def ovosParaDestinoSemVacinacao (d : DestinoSemVacinacao) : Bool :=
  d.bandoNaoVacinado || d.vacinaInactiva || (d.vacinaViva && decide (30 ≤ d.diasEntreVacinaVivaERecolha))

/-- Source: DL 79/2011 [anexo13] art. 14 n.º 2 (vigor 1900-01-01). Day-old chicks: not vaccinated against Newcastle, from eggs of n.º 1, from a hatchery that hatches them apart in time and space. -/
def pintosParaDestinoSemVacinacao (vacinadosNewcastle ovosConformes incubacaoSeparada : Bool) : Bool :=
  !vacinadosNewcastle && ovosConformes && incubacaoSeparada

/-- Facts about breeding and rendimento birds (art. 14 n.os 3, 4). -/
structure AvesNewcastle where
  vacinadasNewcastle : Bool
  diasIsoladasSobVigilanciaOficial : Nat
  diasDesdeControloSerologico : Nat
  controloSerologicoNegativo : Bool
  vacinadasNosUltimos21Dias : Bool
  introduzidasNoPeriodo : Bool
  vacinadasNoPostoDeQuarentena : Bool

/-- Source: DL 79/2011 [anexo13] art. 14 n.ºs 3, 4 (vigor 1900-01-01). Breeding and rendimento birds: not vaccinated; isolated 14 days under official vet; negative serology within 14 days; no vaccination in the last 21 days, no introduction in the period, no vaccination at quarantine posts. -/
def reproducaoRendimentoSemVacinacao (a : AvesNewcastle) : Bool :=
  !a.vacinadasNewcastle && decide (14 ≤ a.diasIsoladasSobVigilanciaOficial) &&
  (decide (a.diasDesdeControloSerologico ≤ 14) && a.controloSerologicoNegativo) &&
  !a.vacinadasNosUltimos21Dias && !a.introduzidasNoPeriodo && !a.vacinadasNoPostoDeQuarentena

/-- Source: DL 79/2011 [anexo13] art. 14 n.ºs 5, 6 (vigor 1900-01-01). Slaughter birds from non-vaccinated flocks were not vaccinated at quarantine posts; if vaccinated, a virus isolation test on a sample within 14 days. -/
def abateSemVacinacao (bandoVacinado vacinadasNoPostoDeQuarentena : Bool)
    (testeIsolamentoFeito : Bool) (diasDesdeTeste : Nat) : Bool :=
  (bandoVacinado || !vacinadasNoPostoDeQuarentena) &&
  (!bandoVacinado || (testeIsolamentoFeito && decide (diasDesdeTeste ≤ 14)))

/-- Source: DL 79/2011 [anexo13] art. 14 n.º 7 (vigor 1900-01-01). Quarantine: facility with total isolation, no direct or indirect contact with other birds, for observation and tests. -/
def eQuarentena (isolamentoTotal semContactoDirecto semContactoIndirecto paraObservacaoETestes : Bool) : Bool :=
  isolamentoTotal && semContactoDirecto && semContactoIndirecto && paraObservacaoETestes

/-- Source: DL 79/2011 [anexo13] art. 14 n.º 8 (vigor 1900-01-01). Hatchery: establishment that incubates, hatches and supplies day-old chicks. -/
def eCentroDeIncubacao (incuba eclode fornecePintos : Bool) : Bool := incuba && eclode && fornecePintos

/-- Content of a health certificate (arts. 17 and 24). -/
structure Certificado where
  assinadoPorVeterinarioOficial : Bool
  emitidoNoDiaDoEmbarque : Bool
  linguaDoEstadoExpedidor : Bool
  linguaDoEstadoDeDestino : Bool
  validadeDias : Nat
  folhaUnica : Bool
  umDestinatario : Bool
  excepcaoAoDestinatarioUnico : Bool
  carimboEAssinaturaDeCorDiferente : Bool
  acompanhaOriginal : Bool
  atestaCondicoes : Bool

/-- Source: DL 79/2011 [anexo13] art. 17 (vigor 1900-01-01). Intra-community certificate: signed by an official vet, issued on the day of embarkation, in the language of the sending or destination state, valid five days, one sheet, in principle one consignee, stamp and signature of a different colour. -/
def certificadoIntracomunitarioConforme (c : Certificado) : Bool :=
  c.assinadoPorVeterinarioOficial && c.emitidoNoDiaDoEmbarque && (c.linguaDoEstadoExpedidor || c.linguaDoEstadoDeDestino) &&
  decide (c.validadeDias = 5) && c.folhaUnica && (c.umDestinatario || c.excepcaoAoDestinatarioUnico) &&
  c.carimboEAssinaturaDeCorDiferente

/-- Source: DL 79/2011 [anexo13] art. 24 (vigor 1900-01-01). Third-country certificate: official vet of the exporting country, issued on loading day, in the destination state's language, original accompanies, attests the conditions, five days, one sheet, one consignee, stamp and signature of a different colour. -/
def certificadoPaisTerceiroConforme (c : Certificado) : Bool :=
  c.assinadoPorVeterinarioOficial && c.emitidoNoDiaDoEmbarque && c.linguaDoEstadoDeDestino && c.acompanhaOriginal &&
  c.atestaCondicoes && decide (c.validadeDias = 5) && c.folhaUnica && c.umDestinatario &&
  c.carimboEAssinaturaDeCorDiferente

/-- Infractions of [anexo13] art. 28 n.º 1. -/
def tabela_anexo13_28 : Tabela :=
  [('a', [(6, 0)]), ('b', [(8, 0), (12, 0)]), ('c', [(9, 0)]), ('d', [(10, 0)]), ('e', [(11, 0)]),
   ('f', [(12, 0), (13, 0)]), ('g', [(14, 0)]), ('h', [(15, 0)]), ('i', [(16, 0)]), ('j', [(17, 0), (24, 0)]),
   ('l', [(21, 0)]), ('m', [(22, 0)]), ('n', [(23, 0)]), ('o', [(25, 0)]), ('p', [(26, 0)])]

/-- Source: DL 79/2011 [anexo13] art. 28 n.º 1 (vigor 1900-01-01). Letter `a` of the list is an infraction when a cited provision is breached. -/
def anexo13Art28Infraccao (incumpre : Prov → Bool) (a : Char) : Bool := constitui tabela_anexo13_28 incumpre a

/-- Source: DL 79/2011 [anexo13] art. 28 n.ºs 2, 3 (vigor 1900-01-01). Fine frame, halved for attempt or negligence. -/
def anexo13Art28CoimaDentro (colectiva tentativaOuNegligencia : Bool) (valor : Cents) : Bool :=
  coimaDentro colectiva tentativaOuNegligencia valor

/-- Source: DL 79/2011 [anexo13] art. 29 n.ºs 1, 2 (vigor 1900-01-01). 60/10/10/20 split of the fines; own revenue of an autonomous region. -/
def anexo13Art29Partilha (regiaoAutonoma : Bool) (coima : Cents) : Partilha := distribuicao regiaoAutonoma coima

/-- Source: DL 79/2011 [anexo13] art. 30 n.ºs 1, 2 (vigor 1900-01-01). Accessory sanctions accompany the fine; b) to d) last at most two years from the final decision. -/
def anexo13Art30Permitida (s : Sancao) (comCoima justificada : Bool) (decisao fim : Date) : Bool :=
  sancaoPermitida s comCoima justificada decisao fim

/-! ## Anexo IX (importação de animais), arts. 3, 8, 17, 18 -/

/-- Facts of an importer's notice and of the release of the animals (art. 3). -/
structure Importacao where
  diasUteisDeAntecedencia : Nat
  comunicouQuantidade : Bool
  comunicouNatureza : Bool
  comunicouDataPrevisivel : Bool
  conduzidosDirectamenteSobControlo : Bool
  controlosVeterinariosFeitos : Bool
  despesasPagas : Bool
  caucaoExigivel : Bool
  caucaoDepositada : Bool

/-- Source: DL 79/2011 [anexo14] art. 3 n.º 1 (vigor 1900-01-01). The importer tells the vet staff, one business day ahead, quantity, nature and expected date of arrival. -/
def importadorComunicou (i : Importacao) : Bool :=
  decide (1 ≤ i.diasUteisDeAntecedencia) && i.comunicouQuantidade && i.comunicouNatureza && i.comunicouDataPrevisivel

/-- Source: DL 79/2011 [anexo14] art. 3 n.º 2 (vigor 1900-01-01). The animals are taken directly, under official control, to the inspection post or quarantine station. -/
def conducaoAoPosto (i : Importacao) : Bool := i.conduzidosDirectamenteSobControlo

/-- Source: DL 79/2011 [anexo14] art. 3 n.º 3 (vigor 1900-01-01). The animals may leave the post only with proof of the vet controls, payment of costs and, if due, the deposit. -/
def podemSairDoPosto (i : Importacao) : Bool :=
  i.controlosVeterinariosFeitos && i.despesasPagas && (!i.caucaoExigivel || i.caucaoDepositada)

/-- Source: DL 79/2011 [anexo14] art. 3 n.º 4 (vigor 1900-01-01). Customs authorises free circulation in the territories of anexo I of DL 210/2000 only with proof of the n.º 3 requirements. -/
def aduanaPodeAutorizar (territorioAnexoI : Bool) (i : Importacao) : Bool :=
  !territorioAnexoI || podemSairDoPosto i

/-- Facts for the official vet's duties at the border post (art. 8). -/
structure ControloFronteira where
  especiesHarmonizadas : Bool
  destinadosAoMercadoDoEstadoDoControlo : Bool
  copiaFornecida : Bool
  validadeDaCopiaDias : Nat
  certificadoComprovativoEmitido : Bool
  especificaColheitasEResultados : Bool
  originaisConservados : Bool
  informouSeEstadoOuRegiaoComExigencias : Bool
  informouSeHouveColheitas : Bool

/-- Source: DL 79/2011 [anexo14] art. 8 n.º 1 (vigor 1900-01-01). For harmonised species not destined to the market of the controlling State: copies of certificates valid at most 10 days, a certificate of the controls, originals kept. -/
def veterinarioCumpriuN1 (c : ControloFronteira) : Bool :=
  !(c.especiesHarmonizadas && !c.destinadosAoMercadoDoEstadoDoControlo) ||
  (c.copiaFornecida && decide (c.validadeDaCopiaDias ≤ 10) && c.certificadoComprovativoEmitido &&
   c.especificaColheitasEResultados && c.originaisConservados)

/-- Source: DL 79/2011 [anexo14] art. 8 n.º 3 (vigor 1900-01-01). The information to the destination authority says whether the destination has specific requirements and whether samples were taken. -/
def informacaoDestinoCompleta (c : ControloFronteira) : Bool :=
  c.informouSeEstadoOuRegiaoComExigencias && c.informouSeHouveColheitas

/-- Infractions of [anexo14] art. 17 n.º 1. -/
def tabela_anexo14_17 : Tabela :=
  [('a', [(3, 0)]), ('b', [(4, 0), (5, 0), (7, 0), (8, 0), (9, 0), (10, 0)]), ('c', [(11, 0)]),
   ('d', [(12, 1), (12, 2)]), ('e', [(14, 0)]), ('f', [(11, 0), (12, 0), (14, 0), (15, 0), (16, 0)])]

/-- Source: DL 79/2011 [anexo14] art. 17 n.º 1 (vigor 1900-01-01). Letter `a` of the list is an infraction when a cited provision is breached. -/
def anexo14Art17Infraccao (incumpre : Prov → Bool) (a : Char) : Bool := constitui tabela_anexo14_17 incumpre a

/-- Source: DL 79/2011 [anexo14] art. 17 n.ºs 2, 3 (vigor 1900-01-01). Fine frame, halved for attempt or negligence. -/
def anexo14Art17CoimaDentro (colectiva tentativaOuNegligencia : Bool) (valor : Cents) : Bool :=
  coimaDentro colectiva tentativaOuNegligencia valor

/-- Source: DL 79/2011 [anexo14] art. 18 n.ºs 1, 2 (vigor 1900-01-01). 60/10/10/20 split of the fines; own revenue of an autonomous region. -/
def anexo14Art18Partilha (regiaoAutonoma : Bool) (coima : Cents) : Partilha := distribuicao regiaoAutonoma coima

/-! ## Theorems -/

/-- The frame is never empty, in any of the four cases. -/
theorem limites_minimo_le_maximo (c t : Bool) : (limitesCoima c t).1 ≤ (limitesCoima c t).2 := by
  cases c <;> cases t <;> simp [limitesCoima, euros] <;> omega

/-- Attempt or negligence lowers both limits, and legal persons have the higher ceiling. -/
theorem limites_monotonia (c : Bool) :
    (limitesCoima c true).1 ≤ (limitesCoima c false).1 ∧ (limitesCoima c true).2 ≤ (limitesCoima c false).2 ∧
    (limitesCoima false false).2 ≤ (limitesCoima true false).2 := by
  cases c <;> simp [limitesCoima, euros] <;> omega

/-- The exact limits of the four cases (250 € is halved to 125 €). -/
theorem limites_valores :
    limitesCoima false false = (25000, 374000) ∧ limitesCoima true false = (25000, 4489000) ∧
    limitesCoima false true = (12500, 187000) ∧ limitesCoima true true = (12500, 2244500) := by decide

/-- A fine of 3 740 € is lawful for a natural person acting wilfully, and not if the act was negligent. -/
theorem coima_3740_negligencia :
    coimaDentro false false 374000 = true ∧ coimaDentro false true 374000 = false := by decide

/-- The reduced frame is not contained in the normal one: a fine of 130 € is lawful for a negligent act and below
the minimum of a wilful one, while the reduced ceiling is below the normal ceiling. -/
theorem reduzida_nao_contida_na_normal :
    coimaDentro false true 13000 = true ∧ coimaDentro false false 13000 = false := by decide

/-- The shares of the proceeds always add up to the whole fine (in units of 10⁻⁵ cent), in or out of a region. -/
theorem partilha_soma (r : Bool) (v : Cents) : (distribuicao r v).total = Law.scaled v 100000 := by
  cases r <;> simp [distribuicao, Partilha.total, Law.scaled] <;> omega

/-- Out of the autonomous regions the State's 60 % is more than the three other entities together (40 %). -/
theorem estado_recebe_mais (v : Int) (h : 0 ≤ v) :
    (distribuicao false v).autuante + (distribuicao false v).instrutora + (distribuicao false v).decisora
      ≤ (distribuicao false v).estado := by
  have : (false = true) = False := by simp
  simp only [distribuicao, Law.scaled, this, if_false]
  omega

/-- A suspension ends on time exactly two years after the decision, and not one day later. -/
theorem suspensao_dois_anos :
    sancaoPermitida .suspensao true true ⟨2024, 3, 10⟩ ⟨2026, 3, 10⟩ = true ∧
    sancaoPermitida .suspensao true true ⟨2024, 3, 10⟩ ⟨2026, 3, 11⟩ = false := by decide

/-- Loss of animals has no term, and no sanction exists without a fine. -/
theorem perda_sem_prazo_e_sem_coima :
    sancaoPermitida .perda true true ⟨2024, 3, 10⟩ ⟨2040, 1, 1⟩ = true ∧
    sancaoPermitida .perda false true ⟨2024, 3, 10⟩ ⟨2024, 3, 10⟩ = false := by decide

/-- A chick under 72 hours that was fed (other than a Barbary duck) is in none of the age categories of art. 5. -/
theorem ave_alimentada_sem_categoria (a : Ave) (h1 : a.horasDeVida < 72) (h2 : a.alimentada = true)
    (h3 : a.patoDeBarbariaOuCruzamento = false) :
    pintoDoDia a = false ∧ aveDeRendimento a = false ∧ aveDeReproducao a = false := by
  simp [pintoDoDia, aveDeRendimento, aveDeReproducao, h1, h2, h3]
  omega

/-- A day-old chick is never a rendimento or breeding bird: the 72-hour boundary separates them. -/
theorem pinto_nao_e_rendimento_nem_reproducao (a : Ave) (h : pintoDoDia a = true) :
    aveDeRendimento a = false ∧ aveDeReproducao a = false := by
  simp [pintoDoDia] at h
  have h2 := h.1.2
  simp [aveDeRendimento, aveDeReproducao]
  omega

/-- A rendimento bird is never a breeding bird (distinct purposes). -/
theorem rendimento_nao_e_reproducao (a : Ave) (h : aveDeRendimento a = true) : aveDeReproducao a = false := by
  simp [aveDeRendimento] at h
  have h3 := h.2
  simp [aveDeReproducao]
  intro _ _ hh
  rcases h3 with h3 | h3 <;> simp [h3] at hh

/-- A bird going directly to slaughter can also be a rendimento bird: the categories of n.os 3 and 4 overlap. -/
theorem abate_e_rendimento_sobrepoem :
    ∃ a : Ave, aveDeAbate a = true ∧ aveDeRendimento a = true :=
  ⟨⟨.galinha, true, .carneOuOvosConsumo, 1000, true, false, true, 10⟩, by decide, by decide⟩

/-- At exactly six weeks (42 days) a flock is too young for hatching eggs (art. 8, "mais de seis semanas") but
breeding birds may be dispatched (art. 10, "não inferior a seis semanas"). -/
theorem seis_semanas_fronteira :
    (bandoDeOvosApto ⟨42, false, false, true, 10, true, true, 10, true, true⟩ = false) ∧
    (bandoDeOvosApto ⟨43, false, false, true, 10, true, true, 10, true, true⟩ = true) ∧
    (expedicaoReproducaoRendimento ⟨false, 42, false, false, true, 10, true⟩ = true) := by decide

/-- The 21-day rules of arts. 11 and 12 differ from "since birth": 21 days exactly is not enough. -/
theorem vinte_e_um_dias :
    expedicaoAbate ⟨false, 21, true, true, true, 1, 24, true, 14⟩ = false ∧
    expedicaoAbate ⟨false, 22, true, true, true, 1, 24, true, 14⟩ = true := by decide

/-- Art. 12 asks for an exam within 48 hours; art. 11 for five days. -/
theorem exame_cinegeticas_mais_curto :
    expedicaoAbate ⟨true, 0, true, true, true, 3, 72, true, 14⟩ = true ∧
    expedicaoCinegeticas ⟨true, 0, true, true, true, 3, 72, true, 14⟩ = false := by decide

/-- A small lot of ratites never has the exemption of n.º 1. -/
theorem ratites_sem_dispensa (l : LotePequeno) (h : l.contemRatites = true) : dispensaArts6a8e15 l = false := by
  simp [dispensaArts6a8e15, h]

/-- A lot of exactly 20 units is not a small lot. -/
theorem vinte_unidades_nao_e_pequeno (l : LotePequeno) (h : l.unidades = 20) : dispensaArts6a8e15 l = false := by
  simp [dispensaArts6a8e15, h]

/-- A lot in customs transit is exempt, but not once the transit is renounced. -/
theorem renuncia_retira_excepcao (l : LoteSemen) (h : l.renunciouAoTransito = true) :
    anexo12Art8Excepcao l = false := by
  simp [anexo12Art8Excepcao, h]

/-- Frozen semen: destruction only after 30 days, fresh semen at once. -/
theorem destruicao_congelado_vs_fresco :
    anexo12Art8PodeOrdenarDestruicao true .congelado 30 false = false ∧
    anexo12Art8PodeOrdenarDestruicao true .congelado 31 false = true ∧
    anexo12Art8PodeOrdenarDestruicao true .fresco 0 false = true ∧
    anexo12Art8PodeOrdenarDestruicao true .fresco 100 true = false := by decide

/-- Destruction requires a prohibited entry. -/
theorem destruicao_exige_proibicao (e : Estado) (d : Nat) (a : Bool) :
    anexo12Art8PodeOrdenarDestruicao false e d a = false := by
  simp [anexo12Art8PodeOrdenarDestruicao]

/-- A breach of art. 12 as a whole (as opposed to n.os 1 and 2) is not an infraction of alínea d) of [anexo14]
art. 17, but is one of alínea f). -/
theorem anexo14_17_d_so_n1_n2 :
    anexo14Art17Infraccao (fun p => p == (12, 3)) 'd' = false ∧
    anexo14Art17Infraccao (fun p => p == (12, 1)) 'd' = true := by decide

/-- A third-country certificate in the language of the sending state only is not valid under art. 24, but is under art. 17. -/
theorem lingua_certificado_difere :
    let c : Certificado := ⟨true, true, true, false, 5, true, true, false, true, true, true⟩
    certificadoIntracomunitarioConforme c = true ∧ certificadoPaisTerceiroConforme c = false := by decide

end Law.Acts.DL_79_2011.P002
