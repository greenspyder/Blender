# Verificação da distribuição 1.3.4

ROSE_1_3_4_Modular_Model_Integration.zip e Rose_Mobile_Update.zip contêm os mesmos 35.202.354 bytes. SHA-256 de ambos:

`1825126e18e83ec2001baa6c109bf5ade7c93bf3e126419a3382aa23dcc7599c`

Foram verificados os CRCs e comparados, byte a byte, os 718 arquivos com o projeto e os documentos de origem. Após extração em uma pasta nova, o editor Godot 4.7.2 para Linux importou os recursos. O projeto abriu pela cena principal. O teste de ciclo de vida executado nessa cópia realizou dez alternâncias entre os modelos reais com zero falhas, incluindo restauração da seleção e dos figurinos. A análise dos três logs de execução encontrou zero erros do motor e de script. Evidências gráficas e a suíte da versão estão em validation_modular dentro do pacote.

[Guia de integração](game/GUIA_MODULAR_1_3_4.md) · [Relatório e limitações](game/RELATORIO_MODULAR_1_3_4.md) · [Checkpoint](CHECKPOINT_1_3_4.md)
