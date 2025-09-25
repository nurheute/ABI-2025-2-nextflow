nextflow.enable.dsl=2
process downloadFile {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true
    output:
    path "mysequences.fasta"
    """
    wget https://tinyurl.com/cqbatch1 -O mysequences.fasta
    """
}


process countSeqs {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "numseqs.txt"
    
    """
    grep ">" ${inputfile} | wc -l > numseqs.txt
    """
}

process getFirstSeq {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "firstSeq.fasta"
    """
    head -n 2 ${inputfile} > firstSeq.fasta
    """
}

process splitSeqs {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "split_*.fasta"
    """
    split -d -l 2 --additional -suffix.fasta ${inputfile} split_
    """
}

process countBases{
    publishDir "${projectDir}/output", mode: "copy", overwrite: true
    input:
    path inputfile
    output:
    path "${inputfile.getSimpleName()}_basecount.txt"
    """
    tail -n 1 | ${inputfile} | wc -m >> calc.txt
    cat calc.txt | bc > ${inputfile.getSimpleName()}_basecount.txt
    """
}

process countRepeats{
    publishDir "${projectDir}/output", mode: 'copy', overwrite: true
    input:
    path inputfile
    output:
    path "repeatcount.txt"
    """
    grep -o GCCGCG ${inputfile} | wc -l > repeatcount.txt
    """
}

workflow {
    downloadChannel = downloadFile()
    countSeqs(downloadChannel)
    getFirstSeq(downloadChannel) 
    c_split = splitSeqs(downloadChannel)
    c_split.view()
    c_split_flat = c_split.flatten()
    c_split_flat.view()
    countBases(c_split_flat)
    c_repeats = countRepeats(c_split_flat) 
}

