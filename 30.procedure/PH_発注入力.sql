SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


DROP PROCEDURE PH_発注入力
GO

CREATE             PROCEDURE PH_発注入力
		@KigyoCd	numeric(8,0),		--企業CD
		@TenpoCd	numeric(4,0),		--店舗CD
		@BumonCd	numeric(4,0),		--部門CD
		@Hacchubi	 varchar(10),		--発注日
		@Nouhinbi	 varchar(10),		--納品日
		@SyokuzaiCd	varchar(13) 		--企業食材CD

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PH_発注入力
//  版数		: 001
//  機能概要		: 発注入力データの取得
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/05/07 Ver 001 by 志藤
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


SELECT
M_企業食材.企業食材CD,
H_発注_ID.発注日,H_発注_ID.納品日,H_発注_ID.ID,H_発注_ID.発注数量,H_発注_ID.更新日付,
H_発注_発注済量.発注済量,
H_発注_前週実績.前週実績,
H_発注_前回実績.前回発注日,
H_発注_前回実績.前回実績,
H_ﾒﾆｭｰ予測訂正F_ﾒﾆｭｰ分.ﾒﾆｭｰ分

FROM ((((M_企業食材 
LEFT JOIN 
	(SELECT 発注数量,ID,更新日付,企業食材CD,企業CD,発注日,納品日 
	FROM H_発注F 
	WHERE 
	企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd 
	AND 部門CD = @BumonCd 
	AND 納品日 = @Nouhinbi
	AND 企業食材CD = @SyokuzaiCd 
	AND 発注締フラグ = 0) AS H_発注_ID 
	ON H_発注_ID.企業食材CD = M_企業食材.企業食材CD 
	AND H_発注_ID.企業CD = M_企業食材.企業CD) 
LEFT JOIN 
	(SELECT sum(発注数量) AS 発注済量, 企業食材CD,企業CD 
	FROM H_発注F 
	WHERE 企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd 
	AND 部門CD = @BumonCd 
	AND 納品日 = @Nouhinbi
	AND 企業食材CD = @SyokuzaiCd 
	AND 発注締フラグ = 1
	GROUP BY 企業CD,店舗CD,部門CD,納品日,企業食材CD) AS H_発注_発注済量
	ON H_発注_発注済量.企業食材CD = M_企業食材.企業食材CD 
	AND H_発注_発注済量.企業CD = M_企業食材.企業CD) 
LEFT JOIN 
	(SELECT sum(発注数量) AS 前週実績, 企業食材CD,企業CD 
	FROM H_発注F 
	WHERE 企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd 
	AND 部門CD = @BumonCd 
	AND 発注日 = dateadd(day,-7,@Hacchubi)
	AND 納品日 = dateadd(day,-7,@Nouhinbi)
	AND 企業食材CD = @SyokuzaiCd 
	GROUP BY 企業CD,店舗CD,部門CD,発注日,納品日,企業食材CD) AS H_発注_前週実績 
	ON H_発注_前週実績.企業食材CD = M_企業食材.企業食材CD 
	AND H_発注_前週実績.企業CD = M_企業食材.企業CD) 
LEFT JOIN 
	(SELECT 発注日 AS 前回発注日,sum(発注数量) AS 前回実績, 企業食材CD,企業CD 
	FROM H_発注F WHERE 企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd 
	AND 部門CD = @BumonCd 
	AND 発注日 = 
		(select max(発注日) 
		from H_発注F 
		where 企業CD = @KigyoCd 
		and 店舗CD = @TenpoCd 
		and 部門CD = @BumonCd 
		and 発注日 < @Hacchubi
		and 企業食材CD = @SyokuzaiCd) 
	AND 企業食材CD = @SyokuzaiCd 
	GROUP BY 企業CD,店舗CD,部門CD,発注日,企業食材CD) AS H_発注_前回実績 
	ON H_発注_前回実績.企業食材CD = M_企業食材.企業食材CD 
	AND H_発注_前回実績.企業CD = M_企業食材.企業CD) 
LEFT JOIN 
	(SELECT 訂正数量 AS ﾒﾆｭｰ分, 企業食材CD,企業CD 
	FROM H_ﾒﾆｭｰ予測訂正F 
	WHERE 企業CD = @KigyoCd 
	AND 店舗CD = @TenpoCd 
	AND 納品日 = @Nouhinbi
	AND 企業食材CD = @SyokuzaiCd) AS H_ﾒﾆｭｰ予測訂正F_ﾒﾆｭｰ分 
	ON H_ﾒﾆｭｰ予測訂正F_ﾒﾆｭｰ分.企業食材CD = M_企業食材.企業食材CD 
	AND H_ﾒﾆｭｰ予測訂正F_ﾒﾆｭｰ分.企業CD = M_企業食材.企業CD 
WHERE M_企業食材.企業CD = @KigyoCd 
AND M_企業食材.企業食材CD = @SyokuzaiCd


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

