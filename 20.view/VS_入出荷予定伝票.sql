--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_入出荷予定伝票]
--****** 更新履歴 　　: 2001/01/22 新規作成 Nakamoto.
--******			  : 2001/04/20 単位名称が出てこない不具合修正　by 山村
--******			  : 2001/04/25 出荷確定ﾌﾗｸﾞ追加　by 山村
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_入出荷予定伝票') and sysstat & 0xf = 2)
	drop view VS_入出荷予定伝票
GO

CREATE VIEW VS_入出荷予定伝票

AS

SELECT 
	S_入出荷予定_WF.企業CD,
	S_入出荷予定_WF.企業伝票番号,
	S_入出荷予定_WF.行番号,
	S_入出荷予定_WF.出荷確定ﾌﾗｸﾞ,
	S_入出荷予定_WF.店舗CD, 
	S_入出荷予定_WF.仕入先CD, 
	S_入出荷予定_WF.仕入先略称, 
	S_入出荷予定_WF.部門CD, 
	S_入出荷予定_WF.部門名称, 
	S_入出荷予定_WF.仕入日, 
	S_入出荷予定_WF.企業食材CD,
	VM_企業店舗食材.企業食材名称,
	CASE
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新規格
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.規格
	END
	 AS 規格,		
	CASE
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新発注入数
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.発注入数
	END
	 AS 発注入数,		
	S_入出荷予定_WF.発注数量, 
	CASE
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新発注単位
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.発注単位
	END
	 AS 発注単位,
	A_M_単位.単位名称 AS 発注単位名称,		
	S_入出荷予定_WF.出荷数量, 
	CASE
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新単価単位 
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.単価単位
	END
	 AS 単価単位,		
	B_M_単位.単位名称 AS 単価単位名称,		
	S_入出荷予定_WF.仕入単価, 
	S_入出荷予定_WF.仕入金額,
	S_入出荷予定_WF.店舗仕入単価, 
	S_入出荷予定_WF.店舗仕入金額
FROM
((SELECT
	S_入出荷予定伝票HF.企業CD,
	S_入出荷予定伝票MF.企業伝票番号,
	S_入出荷予定伝票MF.行番号,
	S_入出荷予定伝票HF.出荷確定ﾌﾗｸﾞ, 
	S_入出荷予定伝票HF.店舗CD, 
	S_入出荷予定伝票HF.仕入先CD, 
	M_企業仕入先.仕入先略称, 
	S_入出荷予定伝票HF.部門CD, 
	M_部門.部門名称, 
	S_入出荷予定伝票HF.仕入日, 
	S_入出荷予定伝票MF.企業食材CD, 
	S_入出荷予定伝票MF.発注数量, 
	S_入出荷予定伝票MF.出荷数量, 
	S_入出荷予定伝票MF.仕入単価, 
	S_入出荷予定伝票MF.仕入金額,
	S_入出荷予定伝票MF.店舗仕入単価, 
	S_入出荷予定伝票MF.店舗仕入金額
FROM 
	(((S_入出荷予定伝票MF INNER JOIN 
		((S_入出荷予定伝票HF LEFT JOIN M_企業仕入先 ON 
			(S_入出荷予定伝票HF.企業CD = M_企業仕入先.企業CD) AND
			(S_入出荷予定伝票HF.仕入先CD = M_企業仕入先.仕入先CD)) 
		LEFT JOIN M_部門 ON 
			(S_入出荷予定伝票HF.企業CD = M_部門.企業CD) AND 
			(S_入出荷予定伝票HF.店舗CD = M_部門.店舗CD) AND 
			(S_入出荷予定伝票HF.部門CD = M_部門.部門CD)) 
	ON 
		(S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD) AND 
		(S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号))))) AS S_入出荷予定_WF
	INNER JOIN VM_企業店舗食材 ON
		 S_入出荷予定_WF.企業CD = VM_企業店舗食材.企業CD AND
		 S_入出荷予定_WF.店舗CD = VM_企業店舗食材.店舗CD AND
		 S_入出荷予定_WF.企業食材CD = VM_企業店舗食材.企業食材CD) 
	LEFT JOIN M_単位 AS A_M_単位 ON 
		((CASE WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 
			THEN VM_企業店舗食材.新発注単位
			WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 
			THEN VM_企業店舗食材.発注単位 END) = A_M_単位.単位CD) 
	LEFT JOIN M_単位 AS B_M_単位 ON 
		((CASE WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 
			THEN VM_企業店舗食材.新単価単位 
			WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) < VM_企業店舗食材.新仕入先開始日 
			THEN VM_企業店舗食材.単価単位 END) = B_M_単位.単位CD)

GO



