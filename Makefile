.PHONY: build clean

# 用法：
#   make build                 编译整个工程
#   make build chapters/导数/期中题目汇总.tex
#                              按相对路径编译指定的章节文件
#   make build 入题思路.tex    仍可按文件名编译（文件名必须唯一）
REQUESTED_TEX := $(word 2,$(MAKECMDGOALS))

build:
	@if [ -z "$(REQUESTED_TEX)" ]; then \
		xelatex -interaction=nonstopmode -halt-on-error elegantbook-cn.tex; \
	else \
		requested='$(REQUESTED_TEX)'; \
		case "$$requested" in \
			*/*) \
				requested="$${requested#./}"; \
				case "$$requested" in \
					chapters/*.tex) ;; \
					*) echo "错误：请传入 chapters 下的 .tex 文件路径"; exit 1 ;; \
				esac; \
				if [ ! -f "$$requested" ]; then \
					echo "错误：文件不存在：$$requested"; \
					exit 1; \
				fi; \
				matches="$$requested"; \
				;; \
			*) \
				matches="$$(find chapters -type f -name "$$requested" -print)"; \
				count="$$(printf '%s\n' "$$matches" | sed '/^$$/d' | wc -l | tr -d ' ')"; \
				if [ "$$count" -eq 0 ]; then \
					echo "错误：chapters 中没有找到 $$requested"; \
					exit 1; \
				elif [ "$$count" -gt 1 ]; then \
					echo "错误：找到多个同名文件，请改用完整相对路径，例如："; \
					printf '  make build %s\n' $$matches; \
					exit 1; \
				fi; \
				;; \
		esac; \
		relpath="$${matches#chapters/}"; \
		relpath="$${relpath%.tex}"; \
		stem="$${relpath##*/}"; \
		outdir="tmp/$$relpath"; \
		mkdir -p "$$outdir"; \
		wrapper="$$outdir/_standalone.tex"; \
		printf '%s\n' \
			'\documentclass[lang=cn,newtx,10pt,scheme=chinese]{elegantbook}' \
			'\definecolor{customcolor}{RGB}{32,178,170}' \
			'\usepackage{cprotect}' \
			'\begin{document}' \
			"\input{$$matches}" \
			'\end{document}' > "$$wrapper"; \
		xelatex -interaction=nonstopmode -halt-on-error \
			-output-directory="$$outdir" -jobname="$$stem" "$$wrapper"; \
		echo "PDF 已生成：$$outdir/$$stem.pdf"; \
	fi

# “make build 文件路径.tex”中的第二个参数会被 make 当作目标，
# 此规则将它标记为空操作，实际编译由 build 完成。
%.tex:
	@:

clean:
	$(RM) *.aux *.bbl *.bcf *.blg *.dvi *.fdb_latexmk *.fls *.lof *.log
	$(RM) *.lot *.nav *.out *.run.xml *.snm *.synctex.gz *.toc *.vrb *.xdv
	$(RM) *-blx.bib
