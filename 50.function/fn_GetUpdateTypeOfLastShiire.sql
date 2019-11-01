if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetUpdateTypeOfLastShiire]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetUpdateTypeOfLastShiire
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetUpdateTypeOfLastShiire(
     @intDenpyoKubun        int
    ,@mnyAmount             money
    ,@varDate               varchar(10)
    ,@varDate_Prev          varchar(10)
    ,@intTsukiKbn           int
    ,@intTsukiKbn_Prev      int
    ,@varTouLastShiireDate  varchar(10)
    ,@varYokuLastShiireDate varchar(10)
)
RETURNS int
AS
/************************************************************************
 *  オブジェクト: [fn_GetUpdateTypeOfLastShiire]
 *  機能概要    : 最終仕入更新区分取得関数（PS_プロシージャ用）
 *  引数        : @intDenpyoKubun        : 伝票区分
 *              : @mnyAmount             : 仕入数量
 *              : @varDate               : 精算仕入日
 *              : @varDate_Prev          : 精算仕入日(更新前)（※新規伝票時は空文字）
 *              : @intTsukiKbn           : 月区分 (0:当月,1:翌月)
 *              : @intTsukiKbn_Prev      : 月区分(更新前) (0:当月,1:翌月)
 *              : @varTouLastShiireDate  : 当月末最終仕入日
 *              : @varYokuLastShiireDate : 翌月末最終仕入日
 *  戻り値      : 最終仕入更新区分
 *              :   0:最終仕入更新なし
 *              :   1:今回データで最終仕入を更新
 *              :   2:既存仕入伝票データで最終仕入を更新
 *  備考        : 以下の３つのプロシージャのG_在庫Fの更新前判定で使用する
 *              : ・PS_仕入伝票更新2014
 *              : ・PS_自動検品
 *              : ・PS_検品在庫処理
 *  更新履歴    : Rev 15.10.28 No.15_062 棚卸評価単価の計上仕様改善 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @intUpdateTypeOfLastShiire	int
	
	IF @intDenpyoKubun = 0
	BEGIN
		IF @mnyAmount > 0
		BEGIN	/* 伝票区分＝０、仕入数量＞０ */
			IF @varDate_Prev = ''
			BEGIN
				IF @intTsukiKbn = 0
				BEGIN
					/* 新規伝票・当月 */
					IF @varDate < @varTouLastShiireDate
						SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
					ELSE
						SET @intUpdateTypeOfLastShiire = 1	/* 今回データで最終仕入を更新 */
				END
				ELSE
				BEGIN
					/* 新規伝票・翌月 */
					IF @varDate < @varYokuLastShiireDate
						SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
					ELSE
						SET @intUpdateTypeOfLastShiire = 1	/* 今回データで最終仕入を更新 */
				END
			END
			ELSE
			BEGIN
				IF @intTsukiKbn_Prev = 0
				BEGIN
					IF @intTsukiKbn = 0
					BEGIN
						/* 当月→当月 */
						IF @varDate < @varTouLastShiireDate
						BEGIN
							IF @varDate_Prev < @varTouLastShiireDate
								SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
							ELSE
								SET @intUpdateTypeOfLastShiire = 2	/* 既存仕入伝票データで最終仕入を更新 */
						END
						ELSE
							SET @intUpdateTypeOfLastShiire = 1		/* 今回データで最終仕入を更新 */
					END
					ELSE
					BEGIN
						/* 当月→翌月 */
						IF @varDate_Prev < @varTouLastShiireDate
						BEGIN
							IF @varDate < @varYokuLastShiireDate
								SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
							ELSE
								SET @intUpdateTypeOfLastShiire = 1	/* 今回データで最終仕入を更新 */
						END
						ELSE
							SET @intUpdateTypeOfLastShiire = 2		/* 既存仕入伝票データで最終仕入を更新 */
					END
				END
				ELSE
				BEGIN
					IF @intTsukiKbn = 0
					BEGIN
						/* 翌月→当月 */
						IF @varDate_Prev < @varYokuLastShiireDate
						BEGIN
							IF @varDate < @varTouLastShiireDate
								SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
							ELSE
								SET @intUpdateTypeOfLastShiire = 1	/* 今回データで最終仕入を更新 */
						END
						ELSE
							SET @intUpdateTypeOfLastShiire = 2		/* 既存仕入伝票データで最終仕入を更新 */
					END
					ELSE
					BEGIN
						/* 翌月→翌月 */
						IF @varDate < @varYokuLastShiireDate
						BEGIN
							IF @varDate_Prev < @varYokuLastShiireDate
								SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
							ELSE
								SET @intUpdateTypeOfLastShiire = 2	/* 既存仕入伝票データで最終仕入を更新 */
						END
						ELSE
							SET @intUpdateTypeOfLastShiire = 1		/* 今回データで最終仕入を更新 */
					END
				END
			END
		END	/* 伝票区分＝０、仕入数量＞０ ココマデ */
		ELSE
		BEGIN	/* 伝票区分＝０、仕入数量≦０ */
			IF @varDate_Prev = ''
				SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
			ELSE
			BEGIN
				IF @intTsukiKbn_Prev = 0
				BEGIN
					/* 当月→？月 */
					IF @varDate_Prev < @varTouLastShiireDate
						SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
					ELSE
						SET @intUpdateTypeOfLastShiire = 2	/* 既存仕入伝票データで最終仕入を更新 */
				END
				ELSE
				BEGIN
					/* 翌月→？月 */
					IF @varDate_Prev < @varYokuLastShiireDate
						SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
					ELSE
						SET @intUpdateTypeOfLastShiire = 2	/* 既存仕入伝票データで最終仕入を更新 */
				END
			END
		END
	END
	ELSE
		SET @intUpdateTypeOfLastShiire = 0	/* 最終仕入更新なし */
	
	RETURN @intUpdateTypeOfLastShiire
	
END
