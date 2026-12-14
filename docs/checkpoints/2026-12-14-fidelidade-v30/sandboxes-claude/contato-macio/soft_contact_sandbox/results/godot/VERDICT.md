# Veredito Godot (pela letra de criteria.json, sha256 9747dc38b0ce…)

Rodada completa no Godot 4.7.2: 25 corridas de contato + 25 de silhueta, 60 s simulados cada.
**CPU não vale**: contenção severa durante toda a execução (load 10–25); step/deform/amp são teto contaminado, não custo.

| cenário | método | config | reprovações |
|---|---|---|---|
| contato | B0 | D=0.02 | 10: C1[v0.1] clearance=-0.9976; C3[v0.1] lateral=0; C4[v0.1] canal=0.1059; C1[v0.5] clearance=-0.9985; C3[v0.5] lateral=0; C4[v0.5] canal=0.1065; C1[v2.0] clearance=-0.9988; C3[v2.0] lateral=0; C4[v2.0] canal=0.1059; C9 clamp=10 |
| contato | B0 | D=0.04 | 10: C1[v0.1] clearance=-0.9988; C3[v0.1] lateral=0; C4[v0.1] canal=0.05296; C1[v0.5] clearance=-0.9992; C3[v0.5] lateral=0; C4[v0.5] canal=0.05326; C1[v2.0] clearance=-0.9994; C3[v2.0] lateral=0; C4[v2.0] canal=0.05296; C9 clamp=10 |
| contato | B0 | D=0.06 | 10: C1[v0.1] clearance=-0.9992; C3[v0.1] lateral=0; C4[v0.1] canal=0.03531; C1[v0.5] clearance=-0.9995; C3[v0.5] lateral=0; C4[v0.5] canal=0.03551; C1[v2.0] clearance=-0.9996; C3[v2.0] lateral=0; C4[v2.0] canal=0.03531; C9 clamp=10 |
| contato | B0 | D=0.09 | 10: C1[v0.1] clearance=-0.9995; C3[v0.1] lateral=0; C4[v0.1] canal=0.02354; C1[v0.5] clearance=-0.9997; C3[v0.5] lateral=0; C4[v0.5] canal=0.02367; C1[v2.0] clearance=-0.9997; C3[v2.0] lateral=0; C4[v2.0] canal=0.02354; C9 clamp=10 |
| contato | B0 | D=0.12 | 10: C1[v0.1] clearance=-0.9996; C3[v0.1] lateral=0; C4[v0.1] canal=0.01765; C1[v0.5] clearance=-0.9997; C3[v0.5] lateral=0; C4[v0.5] canal=0.01775; C1[v2.0] clearance=-0.9998; C3[v2.0] lateral=0; C4[v2.0] canal=0.01765; C9 clamp=10 |
| contato | B1 | D=0.02 | 13: C1[v0.1] clearance=-0.9976; C2[v0.1] crater=1.006; C3[v0.1] lateral=0.183; C4[v0.1] canal=0.06347; C1[v0.5] clearance=-0.9983; C2[v0.5] crater=0.9003; C3[v0.5] lateral=0.1628; C4[v0.5] canal=0.03886; C1[v2.0] clearance=-0.9983; C2[v2.0] crater=0.9003; C3[v2.0] lateral=0.1628; C4[v2.0] canal=0.03885; C9 clamp=10 |
| contato | B1 | D=0.04 | 13: C1[v0.1] clearance=-0.9995; C2[v0.1] crater=1.05; C3[v0.1] lateral=0.6415; C4[v0.1] canal=0.003075; C1[v0.5] clearance=-0.9994; C2[v0.5] crater=0.9979; C3[v0.5] lateral=0.6314; C4[v0.5] canal=0.003382; C1[v2.0] clearance=-0.9994; C2[v2.0] crater=0.9979; C3[v2.0] lateral=0.6314; C4[v2.0] canal=0.003075; C9 clamp=10 |
| contato | B1 | D=0.06 | 14: C1[v0.1] clearance=-0.9995; C2[v0.1] crater=1.064; C3[v0.1] lateral=0.7943; C4[v0.1] canal=0.003075; C8[v0.1] interpen=0.01645; C1[v0.5] clearance=-0.9994; C2[v0.5] crater=1.03; C3[v0.5] lateral=0.7876; C4[v0.5] canal=0.000998; C1[v2.0] clearance=-0.9994; C2[v2.0] crater=1.03; C3[v2.0] lateral=0.7876; C4[v2.0] canal=0.0009239; C9 clamp=10 |
| contato | B1 | D=0.09 | 18: C1[v0.1] clearance=-0.9995; C2[v0.1] crater=1.074; C3[v0.1] lateral=0.8962; C4[v0.1] canal=0.003075; C7[v0.1] volume=0.02422; C8[v0.1] interpen=0.02436; C1[v0.5] clearance=-0.9994; C2[v0.5] crater=1.052; C3[v0.5] lateral=0.8917; C4[v0.5] canal=0.0009979; C7[v0.5] volume=0.02455; C8[v0.5] interpen=0.01804; C1[v2.0] clearance=-0.9994; C2[v2.0] crater=1.052; C3[v2.0] lateral=0.8917; C4[v2.0] canal=0.000924; C7[v2.0] volume=0.0251; C9 clamp=10 |
| contato | B1 | D=0.12 | 15: C1[v0.1] clearance=-0.9995; C2[v0.1] crater=1.079; C4[v0.1] canal=0.003075; C7[v0.1] volume=0.05185; C8[v0.1] interpen=0.03198; C1[v0.5] clearance=-0.9994; C2[v0.5] crater=1.063; C4[v0.5] canal=0.0009978; C7[v0.5] volume=0.05181; C8[v0.5] interpen=0.02387; C1[v2.0] clearance=-0.9994; C2[v2.0] crater=1.063; C4[v2.0] canal=0.0009242; C7[v2.0] volume=0.05199; C9 clamp=10 |
| contato | B2 | D=0.02 | 13: C1[v0.1] clearance=-0.9969; C2[v0.1] crater=1.086; C3[v0.1] lateral=0.4803; C4[v0.1] canal=0.06037; C1[v0.5] clearance=-0.9989; C2[v0.5] crater=0.9971; C3[v0.5] lateral=0.4687; C4[v0.5] canal=0.06105; C1[v2.0] clearance=-0.9963; C2[v2.0] crater=0.9971; C3[v2.0] lateral=0.4687; C4[v2.0] canal=0.06037; C9 clamp=10 |
| contato | B2 | D=0.04 | 13: C1[v0.1] clearance=-0.9973; C2[v0.1] crater=1.124; C3[v0.1] lateral=0.7906; C4[v0.1] canal=0.01842; C1[v0.5] clearance=-0.9969; C2[v0.5] crater=1.08; C3[v0.5] lateral=0.783; C4[v0.5] canal=0.01885; C1[v2.0] clearance=-0.9969; C2[v2.0] crater=1.08; C3[v2.0] lateral=0.783; C4[v2.0] canal=0.01842; C9 clamp=10 |
| contato | B2 | D=0.06 | 10: C1[v0.1] clearance=-0.9974; C2[v0.1] crater=1.137; C4[v0.1] canal=0.01097; C1[v0.5] clearance=-0.9987; C2[v0.5] crater=1.108; C4[v0.5] canal=0.01135; C1[v2.0] clearance=-0.9984; C2[v2.0] crater=1.108; C4[v2.0] canal=0.01097; C9 clamp=10 |
| contato | B2 | D=0.09 | 14: C1[v0.1] clearance=-0.9989; C2[v0.1] crater=1.146; C4[v0.1] canal=0.007501; C7[v0.1] volume=0.04029; C1[v0.5] clearance=-0.9989; C2[v0.5] crater=1.127; C4[v0.5] canal=0.007852; C7[v0.5] volume=0.04004; C1[v2.0] clearance=-0.9989; C2[v2.0] crater=1.127; C4[v2.0] canal=0.007501; C7[v2.0] volume=0.03873; C6 recovery=0.6833; C9 clamp=10 |
| contato | B2 | D=0.12 | 15: C1[v0.1] clearance=-0.9996; C2[v0.1] crater=1.15; C4[v0.1] canal=0.006141; C7[v0.1] volume=0.07379; C8[v0.1] interpen=0.01578; C1[v0.5] clearance=-0.9998; C2[v0.5] crater=1.136; C4[v0.5] canal=0.006484; C7[v0.5] volume=0.07352; C1[v2.0] clearance=-0.9998; C2[v2.0] crater=1.136; C4[v2.0] canal=0.006141; C7[v2.0] volume=0.07119; C6 recovery=inf; C9 clamp=10 |
| contato | M | D=0.02 | 7: C2[v0.1] crater=0.3226; C3[v0.1] lateral=0.836; C2[v0.5] crater=0.3226; C3[v0.5] lateral=0.7487; C2[v2.0] crater=0.3226; C3[v2.0] lateral=0.836; C9 clamp=10 |
| contato | M | D=0.04 | 4: C2[v0.1] crater=0.3932; C2[v0.5] crater=0.3932; C2[v2.0] crater=0.3932; C9 clamp=10 |
| contato | M | D=0.06 | 4: C2[v0.1] crater=0.4827; C2[v0.5] crater=0.4827; C2[v2.0] crater=0.4827; C9 clamp=10 |
| contato | M | D=0.09 | 5: C2[v0.1] crater=0.6057; C2[v0.5] crater=0.6278; C2[v2.0] crater=0.6057; C6 recovery=0.75; C9 clamp=10 |
| contato | M | D=0.12 | 8: C2[v0.1] crater=0.702; C7[v0.1] volume=0.0356; C2[v0.5] crater=0.7399; C7[v0.5] volume=0.03793; C2[v2.0] crater=0.702; C7[v2.0] volume=0.0356; C6 recovery=inf; C9 clamp=10 |
| contato | M_nb | D=0.02 | 4: C3[v0.1] lateral=0.836; C3[v0.5] lateral=0.7487; C3[v2.0] lateral=0.836; C9 clamp=10 |
| contato | M_nb | D=0.04 | 4: C7[v0.1] volume=0.0369; C7[v0.5] volume=0.0369; C7[v2.0] volume=0.0369; C9 clamp=10 |
| contato | M_nb | D=0.06 | 4: C7[v0.1] volume=0.06794; C7[v0.5] volume=0.06794; C7[v2.0] volume=0.06794; C9 clamp=10 |
| contato | M_nb | D=0.09 | 5: C7[v0.1] volume=0.1278; C7[v0.5] volume=0.1325; C7[v2.0] volume=0.1278; C6 recovery=0.75; C9 clamp=10 |
| contato | M_nb | D=0.12 | 5: C7[v0.1] volume=0.1971; C7[v0.5] volume=0.2073; C7[v2.0] volume=0.1971; C6 recovery=inf; C9 clamp=10 |
| silhueta | DQS | T2 | 6: S1 dev=0.4513; S2 groove=0.4513; S3 kappaR=288.01>lim 6.25 @th=75; S4 vol=0.0345; S5 dihedral=172.9; S6 flipped=78 |
| silhueta | DQS | T4 | 5: S1 dev=0.4513; S2 groove=0.4513; S3 kappaR=266.62>lim 6.25 @th=75; S5 dihedral=178.9; S6 flipped=161 |
| silhueta | DQS | T4H | 5: S1 dev=0.4513; S2 groove=0.4513; S3 kappaR=344.56>lim 6.25 @th=75; S5 dihedral=177.7; S6 flipped=149 |
| silhueta | DQS | T4J | 5: S1 dev=0.4513; S2 groove=0.4513; S3 kappaR=304.85>lim 6.25 @th=75; S5 dihedral=177.2; S6 flipped=438 |
| silhueta | DQS | T8 | 5: S1 dev=0.4513; S2 groove=0.4513; S3 kappaR=294.03>lim 6.25 @th=75; S5 dihedral=177.4; S6 flipped=315 |
| silhueta | IMP | T2 | 6: S1 dev=0.3915; S2 groove=0.3915; S3 kappaR=5010.94>lim 9.81 @th=128; S4 vol=0.0838; S5 dihedral=179.9; S6 flipped=84 |
| silhueta | IMP | T4 | 6: S1 dev=0.3915; S2 groove=0.3915; S3 kappaR=146.49>lim 9.81 @th=142; S4 vol=0.2670; S5 dihedral=180.0; S6 flipped=163 |
| silhueta | IMP | T4H | 6: S1 dev=0.2902; S2 groove=0.2902; S3 kappaR=187.81>lim 5.21 @th=149; S4 vol=0.2655; S5 dihedral=180.0; S6 flipped=160 |
| silhueta | IMP | T4J | 6: S1 dev=0.1733; S2 groove=0.1733; S3 kappaR=330.68>lim 9.13 @th=136; S4 vol=0.4228; S5 dihedral=180.0; S6 flipped=431 |
| silhueta | IMP | T8 | 6: S1 dev=0.2810; S2 groove=0.2810; S3 kappaR=120.17>lim 9.81 @th=128; S4 vol=0.3854; S5 dihedral=180.0; S6 flipped=322 |
| silhueta | IMP_V | T2 | 6: S1 dev=0.4013; S2 groove=0.4013; S3 kappaR=3498.81>lim 9.81 @th=128; S4 vol=0.0957; S5 dihedral=180.0; S6 flipped=83 |
| silhueta | IMP_V | T4 | 6: S1 dev=0.3915; S2 groove=0.3915; S3 kappaR=146.49>lim 9.81 @th=142; S4 vol=0.1144; S5 dihedral=180.0; S6 flipped=164 |
| silhueta | IMP_V | T4H | 6: S1 dev=0.3569; S2 groove=0.3569; S3 kappaR=97.99>lim 9.81 @th=142; S4 vol=0.1300; S5 dihedral=180.0; S6 flipped=154 |
| silhueta | IMP_V | T4J | 6: S1 dev=0.3477; S2 groove=0.3477; S3 kappaR=408.19>lim 9.13 @th=136; S4 vol=0.2473; S5 dihedral=180.0; S6 flipped=431 |
| silhueta | IMP_V | T8 | 6: S1 dev=0.3477; S2 groove=0.3477; S3 kappaR=118.66>lim 9.81 @th=128; S4 vol=0.2232; S5 dihedral=180.0; S6 flipped=327 |
| silhueta | LBS | T2 | 6: S1 dev=0.9758; S2 groove=0.9758; S3 kappaR=180.26>lim 6.25 @th=75; S4 vol=0.0858; S5 dihedral=179.8; S6 flipped=66 |
| silhueta | LBS | T4 | 6: S1 dev=0.9472; S2 groove=0.9472; S3 kappaR=195.73>lim 6.25 @th=75; S4 vol=0.0720; S5 dihedral=174.7; S6 flipped=118 |
| silhueta | LBS | T4H | 6: S1 dev=0.9654; S2 groove=0.9654; S3 kappaR=153.42>lim 6.25 @th=75; S4 vol=0.0726; S5 dihedral=176.1; S6 flipped=115 |
| silhueta | LBS | T4J | 6: S1 dev=0.9459; S2 groove=0.9459; S3 kappaR=146.49>lim 9.81 @th=142; S4 vol=0.0677; S5 dihedral=175.7; S6 flipped=341 |
| silhueta | LBS | T8 | 6: S1 dev=0.9472; S2 groove=0.9472; S3 kappaR=148.41>lim 6.25 @th=75; S4 vol=0.0684; S5 dihedral=178.6; S6 flipped=232 |
| silhueta | PSD | T2 | 6: S1 dev=0.6567; S2 groove=0.6567; S3 kappaR=355.19>lim 9.13 @th=136; S4 vol=0.0330; S5 dihedral=179.9; S6 flipped=58 |
| silhueta | PSD | T4 | 6: S1 dev=0.4863; S2 groove=0.4863; S3 kappaR=146.18>lim 9.13 @th=136; S4 vol=0.0777; S5 dihedral=179.9; S6 flipped=119 |
| silhueta | PSD | T4H | 6: S1 dev=0.6633; S2 groove=0.3035; S3 kappaR=588.94>lim 9.81 @th=109; S4 vol=0.0573; S5 dihedral=179.9; S6 flipped=112 |
| silhueta | PSD | T4J | 6: S1 dev=0.9859; S2 groove=0.1945; S3 kappaR=65.89>lim 6.25 @th=75; S4 vol=0.2411; S5 dihedral=180.0; S6 flipped=344 |
| silhueta | PSD | T8 | 6: S1 dev=0.5507; S2 groove=0.3035; S3 kappaR=93.78>lim 9.13 @th=136; S4 vol=0.2277; S5 dihedral=179.9; S6 flipped=244 |

Paridade vs espelho Python/C: contato maxabs ≤2,9e-5 em todas as métricas; silhueta dev/groove idênticos (0,0), vol ≤1,2e-5, flipped difere no máximo 6 triângulos.
