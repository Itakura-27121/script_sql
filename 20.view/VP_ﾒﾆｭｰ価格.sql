--*************************************************************
--****** オブジェクト : View [VP_ﾒﾆｭｰ価格]
--****** 更新履歴 　　: 2007/10/01 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VP_ﾒﾆｭｰ価格') and sysstat & 0xf = 2)
	drop view VP_ﾒﾆｭｰ価格
GO

CREATE VIEW VP_ﾒﾆｭｰ価格

AS
SELECT
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	M_ﾒﾆｭｰ価格.ﾒﾆｭｰCD,
	isnull(M_ﾒﾆｭｰ価格.設定CD1,0) 設定CD1,
	isnull(M_ﾒﾆｭｰ価格.設定CD2,0) 設定CD2,
	isnull(M_ﾒﾆｭｰ価格.売価,0) 売価,
	isnull(M_ﾒﾆｭｰ価格.原価,0) 原価,
	isnull(M_ﾒﾆｭｰ価格.原価率,0) 原価率,
	isnull(M_ﾒﾆｭｰ価格.消費税区分,0) 消費税区分,
	isnull(M_ﾒﾆｭｰ価格.新売価,0) 新売価,
	isnull(M_ﾒﾆｭｰ価格.新原価,0) 新原価,
	isnull(M_ﾒﾆｭｰ価格.新原価率,0) 新原価率,
	isnull(M_ﾒﾆｭｰ価格.新消費税区分,0) 新消費税区分
FROM M_宅配ｼｽﾃﾑ管理

LEFT JOIN M_店舗 
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗.店舗CD

INNER JOIN M_ﾒﾆｭｰ価格
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_ﾒﾆｭｰ価格.企業CD 
	AND M_店舗.業態CD = M_ﾒﾆｭｰ価格.業態CD

LEFT JOIN M_店舗未使用ﾒﾆｭｰ
	ON 	M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗未使用ﾒﾆｭｰ.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗未使用ﾒﾆｭｰ.店舗CD
	AND M_ﾒﾆｭｰ価格.ﾒﾆｭｰCD = M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD

WHERE  M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD is Null


GO



 