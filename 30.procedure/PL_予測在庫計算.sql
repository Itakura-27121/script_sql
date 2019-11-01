
DROP PROCEDURE PL_予測在庫計算
GO

CREATE PROCEDURE PL_予測在庫計算
				 @aplngKigyoCd		NUMERIC(8,0) 	--選択企業CD
				,@aplngTenpoCd		NUMERIC(4,0)	--選択店舗CD
				,@apintSiireCd		NUMERIC(8,0)	--仕入先CD
				,@apstrHattyuDay	VARCHAR(10)		--発注日
				,@apstrNouhinDay	VARCHAR(10)		--納品日	
				,@apstrJikaiNouhinDay	VARCHAR(10)	--次回納品日	

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PL_予測在庫計算
//  版数		: 001
//  機能概要	: 在庫の予測
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2002/02/20 Rev 1.0.0 by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

DECLARE @apstrHaneiDay VARCHAR(10)	/*反映日*/

IF @apstrJikaiNouhinDay = '' OR @apstrJikaiNouhinDay IS NULL 
	BEGIN
		SET @apstrHaneiDay = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,14,@apstrHattyuDay),120),'-','/'),1,10)
		SET @apstrJikaiNouhinDay = @apstrHaneiDay
	END
ELSE
	SET @apstrHaneiDay = ''

SELECT 
	@aplngKigyoCd AS 企業CD,
	@aplngTenpoCd AS 店舗CD,
	VM_企業店舗食材.企業食材CD,	
	@apstrNouhinDay AS 納品日,
	(CASE WHEN WK_在庫.在庫 IS NULL THEN 0 ELSE WK_在庫.在庫 END) AS 実在庫数,
	(CASE WHEN WK_発注日迄使用予測.使用数量 IS NULL THEN 0 ELSE WK_発注日迄使用予測.使用数量 END) AS 発注日予定使用数,
	(CASE WHEN WK_発注日迄入荷予定.仕入数量 IS NULL THEN 0 ELSE WK_発注日迄入荷予定.仕入数量 END) AS 発注日予定入荷数,0,
	(CASE WHEN WK_納品日迄使用予測.使用数量 IS NULL THEN 0 ELSE WK_納品日迄使用予測.使用数量 END) AS 納品日予定使用数,
	(CASE WHEN WK_納品日迄入荷予定.仕入数量 IS NULL THEN 0 ELSE WK_納品日迄入荷予定.仕入数量 END) AS 納品日予定入荷数,0,
	(CASE WHEN WK_次回納品日迄使用予測.使用数量 IS NULL THEN 0 ELSE WK_次回納品日迄使用予測.使用数量 END) AS 次回納品日予定使用数,
	(CASE WHEN WK_次回納品日迄入荷予定.仕入数量 IS NULL THEN 0 ELSE WK_次回納品日迄入荷予定.仕入数量 END) AS 次回納品日予定入荷数,0,
	0,
	(CASE WHEN WK_次回納品日迄使用予測.反映日付 IS NULL THEN CASE WHEN WK_納品日迄使用予測.反映日付 IS NULL THEN
		CASE WHEN WK_発注日迄使用予測.反映日付 IS NULL THEN CASE WHEN 
		CASE WHEN MAX_棚卸.年月日 IS NULL THEN '' ELSE MAX_棚卸.年月日 END > CASE WHEN MAX_売上管理.売上日 IS NULL THEN '' ELSE MAX_売上管理.売上日 END 
		THEN MAX_棚卸.年月日 ELSE MAX_売上管理.売上日 END 
		ELSE WK_発注日迄使用予測.反映日付 END 
		ELSE WK_納品日迄使用予測.反映日付 END ELSE WK_次回納品日迄使用予測.反映日付 END) AS 反映日付,
	M_食材在庫情報.自動計算区分,
	M_食材在庫情報.発注方法,
	M_食材在庫情報.発注点,
	M_食材在庫情報.定量数,
	M_食材在庫情報.適正在庫数,
	M_食材在庫情報.安全在庫数,
	@apstrJikaiNouhinDay AS 次回納品日,
	@apstrHaneiDay AS 反映期限

FROM VM_企業店舗食材 
INNER JOIN M_食材在庫情報 
	ON VM_企業店舗食材.企業CD = M_食材在庫情報.企業CD 
	AND VM_企業店舗食材.企業食材CD = M_食材在庫情報.企業食材CD 
	AND VM_企業店舗食材.店舗CD = M_食材在庫情報.店舗CD 
LEFT JOIN 
	(SELECT 企業CD,店舗CD,売上日 FROM G_売上出庫管理F) MAX_売上管理 
	ON M_食材在庫情報.企業CD = MAX_売上管理.企業CD 
	AND M_食材在庫情報.店舗CD = MAX_売上管理.店舗CD 
LEFT JOIN 
	(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) MAX_棚卸 
	ON M_食材在庫情報.企業CD = MAX_棚卸.企業CD 
	AND M_食材在庫情報.店舗CD = MAX_棚卸.店舗CD 
	AND M_食材在庫情報.企業食材CD = MAX_棚卸.企業食材CD
LEFT JOIN 
	(SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD
		   ,S_入出荷予定伝票MF.企業食材CD,SUM(仕入数量) AS 仕入数量 
	FROM S_入出荷予定伝票HF 
	INNER JOIN S_入出荷予定伝票MF 
		ON S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票MF.企業CD 
		AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号 
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON S_入出荷予定伝票HF.企業CD = WK_棚卸.企業CD 
		AND S_入出荷予定伝票HF.店舗CD = WK_棚卸.店舗CD 
		AND S_入出荷予定伝票MF.企業食材CD = WK_棚卸.企業食材CD
	WHERE 検品ﾌﾗｸﾞ = 0  AND 仕入日 <= @apstrHattyuDay
		AND 仕入日>(CASE WHEN 年月日 IS NULL THEN '' ELSE 年月日 END)
	GROUP BY S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票MF.企業食材CD) WK_発注日迄入荷予定 
	ON VM_企業店舗食材.企業CD = WK_発注日迄入荷予定.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_発注日迄入荷予定.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_発注日迄入荷予定.企業食材CD 
LEFT JOIN 
	(SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD
		   ,S_入出荷予定伝票MF.企業食材CD,SUM(仕入数量) AS 仕入数量 
	FROM S_入出荷予定伝票HF 
	INNER JOIN S_入出荷予定伝票MF 
		ON S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票MF.企業CD 
		AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号 
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON S_入出荷予定伝票HF.企業CD = WK_棚卸.企業CD 
		AND S_入出荷予定伝票HF.店舗CD = WK_棚卸.店舗CD 
		AND S_入出荷予定伝票MF.企業食材CD = WK_棚卸.企業食材CD
	WHERE 検品ﾌﾗｸﾞ = 0  AND 仕入日 > @apstrHattyuDay AND 仕入日 < @apstrNouhinDay
		AND 仕入日>(CASE WHEN 年月日 IS NULL THEN '' ELSE 年月日 END)
	GROUP BY S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票MF.企業食材CD) WK_納品日迄入荷予定 
	ON VM_企業店舗食材.企業CD = WK_納品日迄入荷予定.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_納品日迄入荷予定.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_納品日迄入荷予定.企業食材CD 
LEFT JOIN 
	(SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD
		   ,S_入出荷予定伝票MF.企業食材CD,SUM(仕入数量) AS 仕入数量 
	FROM S_入出荷予定伝票HF 
	INNER JOIN S_入出荷予定伝票MF 
		ON S_入出荷予定伝票HF.企業CD = S_入出荷予定伝票MF.企業CD 
		AND S_入出荷予定伝票HF.企業伝票番号 = S_入出荷予定伝票MF.企業伝票番号 
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON S_入出荷予定伝票HF.企業CD = WK_棚卸.企業CD 
		AND S_入出荷予定伝票HF.店舗CD = WK_棚卸.店舗CD 
		AND S_入出荷予定伝票MF.企業食材CD = WK_棚卸.企業食材CD
	WHERE 検品ﾌﾗｸﾞ = 0  AND 仕入日 >= @apstrNouhinDay AND 仕入日 < @apstrJikaiNouhinDay
		AND 仕入日>(CASE WHEN 年月日 IS NULL THEN '' ELSE 年月日 END)
	GROUP BY S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票MF.企業食材CD) WK_次回納品日迄入荷予定 
	ON VM_企業店舗食材.企業CD = WK_次回納品日迄入荷予定.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_次回納品日迄入荷予定.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_次回納品日迄入荷予定.企業食材CD 
LEFT JOIN 
	(SELECT 企業CD,店舗CD,企業食材CD,SUM(現在庫数) AS 在庫 FROM G_在庫F
	 GROUP BY 企業CD,店舗CD,企業食材CD,年月) WK_在庫
	ON VM_企業店舗食材.企業CD = WK_在庫.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_在庫.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_在庫.企業食材CD
LEFT JOIN
	(SELECT H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
		    H_売上予定日別食材使用F.企業食材CD,SUM(予測数量) AS 使用数量,
			MAX(H_売上予定日別食材使用F.売上予定日) AS 反映日付
	FROM H_売上予定日別食材使用F 
	LEFT JOIN A_日別売上F
		ON H_売上予定日別食材使用F.企業CD = A_日別売上F.企業CD
		AND H_売上予定日別食材使用F.店舗CD = A_日別売上F.店舗CD
		AND H_売上予定日別食材使用F.売上予定日 = A_日別売上F.売上日
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON H_売上予定日別食材使用F.企業CD = WK_棚卸.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_棚卸.店舗CD 
		AND H_売上予定日別食材使用F.企業食材CD = WK_棚卸.企業食材CD
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,売上日 FROM G_売上出庫管理F) WK_売上管理 
		ON H_売上予定日別食材使用F.企業CD = WK_売上管理.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_売上管理.店舗CD 
	WHERE 売上予定日 <= @apstrHattyuDay
		AND 売上予定日 > (CASE WHEN WK_棚卸.年月日 IS NULL THEN '' ELSE WK_棚卸.年月日 END)
		AND 売上予定日 > (CASE WHEN WK_売上管理.売上日 IS NULL THEN '' ELSE WK_売上管理.売上日 END)
	GROUP BY H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
	                H_売上予定日別食材使用F.企業食材CD) WK_発注日迄使用予測
	ON VM_企業店舗食材.企業CD = WK_発注日迄使用予測.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_発注日迄使用予測.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_発注日迄使用予測.企業食材CD
LEFT JOIN
	(SELECT H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
		    H_売上予定日別食材使用F.企業食材CD,SUM(予測数量) AS 使用数量,
			MAX(H_売上予定日別食材使用F.売上予定日) AS 反映日付
	FROM H_売上予定日別食材使用F 
	LEFT JOIN A_日別売上F
		ON H_売上予定日別食材使用F.企業CD = A_日別売上F.企業CD
		AND H_売上予定日別食材使用F.店舗CD = A_日別売上F.店舗CD
		AND H_売上予定日別食材使用F.売上予定日 = A_日別売上F.売上日
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON H_売上予定日別食材使用F.企業CD = WK_棚卸.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_棚卸.店舗CD 
		AND H_売上予定日別食材使用F.企業食材CD = WK_棚卸.企業食材CD
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,売上日 FROM G_売上出庫管理F) WK_売上管理 
		ON H_売上予定日別食材使用F.企業CD = WK_売上管理.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_売上管理.店舗CD 
	WHERE 売上予定日 > @apstrHattyuDay AND 売上予定日 < @apstrNouhinDay
		AND 売上予定日 > (CASE WHEN WK_棚卸.年月日 IS NULL THEN '' ELSE WK_棚卸.年月日 END)
		AND 売上予定日 > (CASE WHEN WK_売上管理.売上日 IS NULL THEN '' ELSE WK_売上管理.売上日 END)
	GROUP BY H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
	                H_売上予定日別食材使用F.企業食材CD) WK_納品日迄使用予測
	ON VM_企業店舗食材.企業CD = WK_納品日迄使用予測.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_納品日迄使用予測.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_納品日迄使用予測.企業食材CD
LEFT JOIN
	(SELECT H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
		    H_売上予定日別食材使用F.企業食材CD,SUM(予測数量) AS 使用数量,
			MAX(H_売上予定日別食材使用F.売上予定日) AS 反映日付
	FROM H_売上予定日別食材使用F 
	LEFT JOIN A_日別売上F
		ON H_売上予定日別食材使用F.企業CD = A_日別売上F.企業CD
		AND H_売上予定日別食材使用F.店舗CD = A_日別売上F.店舗CD
		AND H_売上予定日別食材使用F.売上予定日 = A_日別売上F.売上日
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,企業食材CD,MAX(年月日) AS 年月日 FROM G_棚卸F GROUP BY 企業CD,店舗CD,企業食材CD) WK_棚卸 
		ON H_売上予定日別食材使用F.企業CD = WK_棚卸.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_棚卸.店舗CD 
		AND H_売上予定日別食材使用F.企業食材CD = WK_棚卸.企業食材CD
	LEFT JOIN 
		(SELECT 企業CD,店舗CD,売上日 FROM G_売上出庫管理F) WK_売上管理 
		ON H_売上予定日別食材使用F.企業CD = WK_売上管理.企業CD 
		AND H_売上予定日別食材使用F.店舗CD = WK_売上管理.店舗CD 
	WHERE 売上予定日 >= @apstrNouhinDay AND 売上予定日 < @apstrJikaiNouhinDay
		AND 売上予定日 > (CASE WHEN WK_棚卸.年月日 IS NULL THEN '' ELSE WK_棚卸.年月日 END)
		AND 売上予定日 > (CASE WHEN WK_売上管理.売上日 IS NULL THEN '' ELSE WK_売上管理.売上日 END)
	GROUP BY H_売上予定日別食材使用F.企業CD,H_売上予定日別食材使用F.店舗CD,
	                H_売上予定日別食材使用F.企業食材CD) WK_次回納品日迄使用予測
	ON VM_企業店舗食材.企業CD = WK_次回納品日迄使用予測.企業CD 
	AND VM_企業店舗食材.店舗CD = WK_次回納品日迄使用予測.店舗CD 
	AND VM_企業店舗食材.企業食材CD = WK_次回納品日迄使用予測.企業食材CD

WHERE VM_企業店舗食材.企業CD = @aplngKigyoCd 
AND VM_企業店舗食材.店舗CD = @aplngTenpoCd AND 自動計算区分 <> 1 
AND CASE WHEN 新仕入先開始日 <= @apstrHattyuDay THEN VM_企業店舗食材.新仕入先CD ELSE VM_企業店舗食材.仕入先CD END = @apintSiireCd

ORDER BY VM_企業店舗食材.企業食材CD

