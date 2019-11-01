--*************************************************************
--****** オブジェクト : View [VM_ﾒﾆｭｰ]
--****** 更新履歴     : 2011/08/10 Rev 11.8.10 新規作成 by M.Iiduka
--******              : Rev 19.9.9   No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_ﾒﾆｭｰ') and sysstat & 0xf = 2)
	drop view VM_ﾒﾆｭｰ
GO

CREATE VIEW VM_ﾒﾆｭｰ

AS

SELECT 
	 WK_ﾒﾆｭｰALL.企業CD
	,WK_ﾒﾆｭｰALL.業態CD
	,WK_ﾒﾆｭｰALL.ﾒﾆｭｰCD
	,WK_ﾒﾆｭｰALL.ﾒﾆｭｰCDX
	,WK_ﾒﾆｭｰALL.ﾒﾆｭｰ名称
	,WK_ﾒﾆｭｰALL.ﾒﾆｭｰ部門CD
	,WK_ﾒﾆｭｰALL.売価
	,WK_ﾒﾆｭｰALL.発注ﾘｰﾄﾞﾀｲﾑ
	,WK_ﾒﾆｭｰALL.原価,原価率
	,WK_ﾒﾆｭｰALL.ABC区分
	,WK_ﾒﾆｭｰALL.消費税区分
	,WK_ﾒﾆｭｰALL.消費税率区分
	,WK_ﾒﾆｭｰALL.終了日
	,WK_ﾒﾆｭｰALL.予約日
	,WK_ﾒﾆｭｰALL.新予約日
	,WK_ﾒﾆｭｰALL.新ﾒﾆｭｰ名称
	,WK_ﾒﾆｭｰALL.新ﾒﾆｭｰ部門CD
	,WK_ﾒﾆｭｰALL.新売価
	,WK_ﾒﾆｭｰALL.新発注ﾘｰﾄﾞﾀｲﾑ
	,WK_ﾒﾆｭｰALL.新原価,新原価率
	,WK_ﾒﾆｭｰALL.新ABC区分
	,WK_ﾒﾆｭｰALL.新消費税区分
	,WK_ﾒﾆｭｰALL.新消費税率区分
	,WK_ﾒﾆｭｰALL.ﾕｰｻﾞID
	,WK_ﾒﾆｭｰALL.更新日付
FROM (
	SELECT 'DUMMY'+更新日付 AS 判断日付
			,企業CD
			,業態CD
			,ﾒﾆｭｰCD
			,ﾒﾆｭｰCDX
			,ﾒﾆｭｰ名称
			,ﾒﾆｭｰ部門CD
			,売価
			,発注ﾘｰﾄﾞﾀｲﾑ
			,原価,原価率
			,ABC区分
			,消費税区分
			,消費税率区分
			,終了日
			,予約日
			,新予約日
			,新ﾒﾆｭｰ名称
			,新ﾒﾆｭｰ部門CD
			,新売価
			,新発注ﾘｰﾄﾞﾀｲﾑ
			,新原価,新原価率
			,新ABC区分
			,新消費税区分
			,新消費税率区分
			,ﾕｰｻﾞID
			,更新日付
	FROM M_ﾒﾆｭｰ 
	UNION
	SELECT 作成日時+更新日付 AS 判断日付
			,企業CD
			,業態CD
			,ﾒﾆｭｰCD
			,ﾒﾆｭｰCDX
			,ﾒﾆｭｰ名称
			,ﾒﾆｭｰ部門CD
			,売価
			,発注ﾘｰﾄﾞﾀｲﾑ
			,原価,原価率
			,ABC区分
			,消費税区分
			,消費税率区分
			,終了日
			,予約日
			,新予約日
			,新ﾒﾆｭｰ名称
			,新ﾒﾆｭｰ部門CD
			,新売価
			,新発注ﾘｰﾄﾞﾀｲﾑ
			,新原価,新原価率
			,新ABC区分
			,新消費税区分
			,新消費税率区分
			,ﾕｰｻﾞID
			,更新日付
	FROM BK_ﾒﾆｭｰ) WK_ﾒﾆｭｰALL
	INNER JOIN
	(SELECT MAX(判断日付) AS 判断日付,企業CD,業態CD,ﾒﾆｭｰCD FROM
		(SELECT 'DUMMY'+更新日付 AS 判断日付,企業CD,業態CD,ﾒﾆｭｰCD FROM M_ﾒﾆｭｰ 
 		 UNION 
 		 SELECT 作成日時+更新日付 AS 判断日付,企業CD,業態CD,ﾒﾆｭｰCD FROM BK_ﾒﾆｭｰ) WK_ﾒﾆｭｰ 
	GROUP BY 企業CD,業態CD,ﾒﾆｭｰCD) WK_対象ﾒﾆｭｰKEY
	ON WK_ﾒﾆｭｰALL.判断日付 = WK_対象ﾒﾆｭｰKEY.判断日付
	AND WK_ﾒﾆｭｰALL.企業CD = WK_対象ﾒﾆｭｰKEY.企業CD
	AND WK_ﾒﾆｭｰALL.業態CD = WK_対象ﾒﾆｭｰKEY.業態CD
	AND WK_ﾒﾆｭｰALL.ﾒﾆｭｰCD = WK_対象ﾒﾆｭｰKEY.ﾒﾆｭｰCD

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
