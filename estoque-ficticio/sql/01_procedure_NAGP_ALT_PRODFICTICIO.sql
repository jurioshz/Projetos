CREATE OR REPLACE PROCEDURE NAGP_ALT_PRODFICTICIO (psSeqproduto NUMBER, psTipoIntegracao VARCHAR2, psOperacao VARCHAR2) IS

 psUsuario VARCHAR2(1000);
 vnExiste NUMBER;

BEGIN

  -- Valida se o PLU existe no cadastro (Inserir e Deletar)
  select count(1)
  into vnExiste
  from MAP_PRODUTO X
  where X.SEQPRODUTO = psSeqproduto;
  
  -- PLU nao existe: nao faz nada
  IF vnExiste = 0 THEN
  NULL;
  
  ELSE
  
  FOR i IN (SELECT * FROM NAGT_INTEGRACOES X WHERE X.INTEGRACAO = NVL(psTipoIntegracao, X.INTEGRACAO) )
    
  LOOP
  
  IF psOperacao = 'Inserir' THEN
  -- Insere na tabela depara (so se ainda nao existir)
  INSERT INTO NAGT_BASE_PRODFICTICIO (SEQPRODUTO, INTEGRACAO)
  select psSeqproduto, i.integracao
  from dual
  where not exists (select 1
  from NAGT_BASE_PRODFICTICIO X
  where X.SEQPRODUTO = psSeqproduto
  and X.INTEGRACAO = i.integracao);
  
  ELSE
    DELETE FROM NAGT_BASE_PRODFICTICIO X WHERE X.SEQPRODUTO = psSeqproduto AND X.INTEGRACAO = i.integracao;
  
  END IF;
  
  
  -- Captura o usuario
  
    SELECT SYS_CONTEXT ('USERENV','CLIENT_IDENTIFIER')
    INTO psUsuario
    FROM DUAL;

  -- Insere na tabela de log
  
  INSERT INTO NAGT_LOG_BASE_PRODFICTICIO VALUES (SYSDATE, psUsuario , i.integracao, psOperacao, psSeqProduto);
  
  END LOOP;
  
  -- Commit unico no final
  COMMIT;
  
  END IF;
  
END;
